// Sign-up and sign-in. The account lives only on this phone: nothing is sent
// to a server, so no child's data leaves the device. The password is a lock
// for this phone, stored as a salted PBKDF2-HMAC-SHA256 hash, never as text.
// A forgotten password means deleting the data on this phone and starting over.
import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../app_scope.dart';
import 'ai_plan.dart';
import 'checkins.dart';
import 'parent.dart';
import 'store.dart';
import 'student.dart';
import 'ui.dart';

enum Role { student, parent }

/// Optional. Only picks the avatar, and stays on this phone like the rest.
enum Gender { male, female, nonBinary }

/// José, Maria or Augustos, the characters from the presentation.
String avatarFile(Gender g) => switch (g) {
      Gender.male => 'assets/avatars/jose.png',
      Gender.female => 'assets/avatars/maria.png',
      Gender.nonBinary => 'assets/avatars/augustos.png',
    };

/// The avatar in a yellow circle, as in the presentation.
class Avatar extends StatelessWidget {
  const Avatar(this.gender, this.size, {super.key});
  final Gender gender;
  final double size;

  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        padding: EdgeInsets.all(size * .05),
        decoration: BoxDecoration(
          color: const Color(0xFFFFD95E),
          shape: BoxShape.circle,
          border: Border.all(color: const Color(0xFF1D1D1D), width: 2),
        ),
        child: ClipOval(
          child: Image.asset(avatarFile(gender), fit: BoxFit.contain, excludeFromSemantics: true),
        ),
      );
}

/// The signed-up user's avatar, or null (the page keeps its own eagle).
Widget? myAvatar(double size) {
  final g = account.value?.gender;
  return g == null ? null : Avatar(g, size);
}

const maxKids = 5;

/// A child a parent follows. Only a nickname and a grade, never a full name.
class Kid {
  Kid(this.name, this.grade, {this.results});
  String name;
  int grade;

  /// The child's last diagnostic, or null if not taken yet.
  List<TopicResult>? results;

  Map<String, Object?> toJson() => {
        'name': name,
        'grade': grade,
        'results': results == null ? null : [for (final r in results!) checkinToJson(r)],
      };

  static Kid fromJson(Map<String, dynamic> j) => Kid(
        j['name'] as String,
        j['grade'] as int,
        results: j['results'] == null
            ? null
            : [for (final r in j['results'] as List) checkinFromJson(r as Map<String, dynamic>)],
      );
}

class Account {
  Account({
    required this.username,
    required this.salt,
    required this.hash,
    required this.role,
    this.grade = 7,
    this.gender,
    List<Kid>? kids,
  }) : kids = kids ?? [];

  /// Creates an account, hashing [password] with a new random salt.
  factory Account.create({
    required String username,
    required String password,
    required Role role,
    int grade = 7,
    Gender? gender,
    List<Kid>? kids,
  }) {
    final rnd = Random.secure();
    final salt = base64.encode([for (var i = 0; i < 16; i++) rnd.nextInt(256)]);
    return Account(
        username: username,
        salt: salt,
        hash: hashPassword(password, salt),
        role: role,
        grade: grade,
        gender: gender,
        kids: kids);
  }

  final String username, salt, hash;
  final Role role;

  /// The student's own grade (6–12). Parents use [kids] instead.
  int grade;

  /// Null when the user did not choose one.
  final Gender? gender;
  final List<Kid> kids;

  bool checks(String password) => hashPassword(password, salt) == hash;

  Map<String, Object?> toJson() => {
        'username': username,
        'salt': salt,
        'hash': hash,
        'role': role.name,
        'grade': grade,
        'gender': gender?.name,
        'kids': [for (final k in kids) k.toJson()],
      };

  static Account fromJson(Map<String, dynamic> j) => Account(
        username: j['username'] as String,
        salt: j['salt'] as String,
        hash: j['hash'] as String,
        role: Role.values.byName(j['role'] as String),
        grade: j['grade'] as int,
        gender: Gender.values.asNameMap()[j['gender']],
        kids: [for (final k in j['kids'] as List) Kid.fromJson(k as Map<String, dynamic>)],
      );
}

/// PBKDF2-HMAC-SHA256, one 32-byte block.
String hashPassword(String password, String salt, {int rounds = 20000}) {
  final hmac = Hmac(sha256, utf8.encode(password));
  var u = hmac.convert([...base64.decode(salt), 0, 0, 0, 1]).bytes;
  final out = List<int>.of(u);
  for (var i = 1; i < rounds; i++) {
    u = hmac.convert(u).bytes;
    for (var k = 0; k < out.length; k++) {
      out[k] ^= u[k];
    }
  }
  return base64.encode(out);
}

/// The account on this phone. Call [changed] after editing it in place.
class AccountNotifier extends ValueNotifier<Account?> {
  AccountNotifier() : super(null);
  void changed() => notifyListeners();
}

final AccountNotifier account = AccountNotifier();

/// True once the password was entered in this run of the app.
final ValueNotifier<bool> signedIn = ValueNotifier<bool>(false);

/// Which child the parent portal is showing.
final ValueNotifier<int> activeKid = ValueNotifier<int>(0);

Kid? currentKid() {
  final a = account.value;
  if (a == null || a.role != Role.parent || a.kids.isEmpty) return null;
  return a.kids[activeKid.value.clamp(0, a.kids.length - 1)];
}

/// The grade the app should assume: the student's, or the active child's.
int currentGrade() => currentKid()?.grade ?? account.value?.grade ?? 7;

final _username = RegExp(r'^[A-Za-z0-9_.]{3,20}$');

String? usernameProblem(String u, BuildContext context) => _username.hasMatch(u)
    ? null
    : context.tr('O nome de usuário precisa de 3 a 20 letras, números, _ ou .',
        'The username needs 3 to 20 letters, numbers, _ or .');

String? passwordProblem(String p, BuildContext context) => p.length >= 6
    ? null
    : context.tr('A senha precisa de pelo menos 6 caracteres.',
        'The password needs at least 6 characters.');

void signOut() {
  signedIn.value = false;
  activeKid.value = 0;
}

/// Shows sign-up, sign-in or the right home screen.
class AccountGate extends StatelessWidget {
  const AccountGate({super.key});

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: Listenable.merge([account, signedIn]),
        builder: (context, _) {
          final a = account.value;
          if (a == null) return const SignUpScreen();
          if (!signedIn.value) return const SignInScreen();
          return a.role == Role.parent ? const ParentOverview() : const StudentHome();
        },
      );
}

/// A labeled text box in the portal's card style.
class PortalField extends StatelessWidget {
  const PortalField({
    super.key,
    required this.label,
    required this.controller,
    this.obscure = false,
    this.hint,
    this.maxLength = 20,
    this.onSubmitted,
  });

  final String label;
  final String? hint;
  final TextEditingController controller;
  final bool obscure;
  final int maxLength;
  final ValueChanged<String>? onSubmitted;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: cardBox(p, 11),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label, style: ts(10, 13, md, p.muted)),
        const SizedBox(height: 2),
        TextField(
          controller: controller,
          obscureText: obscure,
          autocorrect: false,
          enableSuggestions: !obscure,
          inputFormatters: [LengthLimitingTextInputFormatter(maxLength)],
          style: ts(13, 17, b, p.text),
          cursorColor: p.accent,
          onSubmitted: onSubmitted,
          decoration: InputDecoration(
            isDense: true,
            border: InputBorder.none,
            contentPadding: EdgeInsets.zero,
            hintText: hint,
            hintStyle: ts(12, 16, md, p.muted),
          ),
        ),
      ]),
    );
  }
}

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  Role? role;
  Gender? gender;
  int step = 0; // 0: who and login, 1: grade or children
  final user = TextEditingController();
  final pass = TextEditingController();
  int grade = 7;
  int kidCount = 1;
  final kidNames = [for (var i = 0; i < maxKids; i++) TextEditingController()];
  final kidGrades = List<int>.filled(maxKids, 7);

  @override
  void dispose() {
    user.dispose();
    pass.dispose();
    for (final c in kidNames) {
      c.dispose();
    }
    super.dispose();
  }

  void _next() {
    if (role == null) {
      portalNote(context, 'Escolha se você é estudante ou responsável.',
          'Choose whether you are a student or a parent.');
      return;
    }
    final problem =
        usernameProblem(user.text.trim(), context) ?? passwordProblem(pass.text, context);
    if (problem != null) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(problem)));
      return;
    }
    setState(() => step = 1);
  }

  void _create({bool diagnostic = false}) {
    final nav = Navigator.of(context);
    final kids = role == Role.parent
        ? [
            for (var i = 0; i < kidCount; i++)
              Kid(
                  kidNames[i].text.trim().isEmpty
                      ? context.tr('Criança ${i + 1}', 'Child ${i + 1}')
                      : kidNames[i].text.trim(),
                  kidGrades[i])
          ]
        : null;
    account.value = Account.create(
        username: user.text.trim(), password: pass.text, role: role!, grade: grade, gender: gender, kids: kids);
    activeKid.value = 0;
    signedIn.value = true;
    if (diagnostic) nav.push(MaterialPageRoute(builder: (_) => const PortalScope(child: CheckinStart())));
  }

  @override
  Widget build(BuildContext context) => step == 0
      ? _first(context)
      : PopScope(
          // The back arrow (and Android back) returns to step 1.
          canPop: false,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop) setState(() => step = 0);
          },
          child: _second(context),
        );

  Widget _first(BuildContext context) {
    final p = context.pal;
    return PortalPage(
      home: true,
      gap: 13,
      actions: [
        PButton(context.tr('Continuar', 'Continue'),
            key: const Key('signup-next'), icon: Ic.arrow, onTap: _next),
      ],
      children: [
        PageIntro(
          eyebrow: context.tr('BEM-VINDO', 'WELCOME'),
          title: context.tr('Crie sua conta', 'Create your account'),
          subtitle: context.tr('Leva 1 minuto. Fica só neste celular.',
              'It takes 1 minute. It stays on this phone only.'),
          eagle: Ic.eagleHome,
          eagleSize: 92,
          avatar: gender == null ? null : Avatar(gender!, 92),
        ),
        Gap(6, [
          SectionTitle(context.tr('Quem vai usar?', 'Who is using the app?')),
          RadioCard(
            key: const Key('signup-student'),
            title: context.tr('Sou estudante', 'I’m a student'),
            subtitle: context.tr('Do 6º ano à 3ª série do Ensino Médio',
                'From 6th grade to the last year of high school'),
            selected: role == Role.student,
            onTap: () => setState(() => role = Role.student),
          ),
          RadioCard(
            key: const Key('signup-parent'),
            title: context.tr('Sou mãe, pai ou responsável', 'I’m a parent or caregiver'),
            subtitle: context.tr('Acompanhe uma ou mais crianças',
                'Follow one or more children'),
            selected: role == Role.parent,
            onTap: () => setState(() => role = Role.parent),
          ),
        ]),
        Gap(6, [
          SectionTitle(context.tr('Qual é o seu gênero?', 'What is your gender?')),
          Text(
              context.tr('Opcional. Serve só para escolher o seu avatar.',
                  'Optional. It only picks your avatar.'),
              style: ts(11, 15, md, p.muted)),
          Row(children: [
            for (final g in Gender.values) ...[
              if (g != Gender.values.first) const SizedBox(width: 8),
              Expanded(
                child: _GenderCard(
                  key: Key('signup-gender-${g.name}'),
                  gender: g,
                  selected: gender == g,
                  // A second tap clears the choice, since it is optional.
                  onTap: () => setState(() => gender = gender == g ? null : g),
                ),
              ),
            ],
          ]),
        ]),
        PortalField(
          key: const Key('signup-user'),
          label: context.tr('Nome de usuário', 'Username'),
          hint: context.tr('Um apelido, não seu nome completo', 'A nickname, not your full name'),
          controller: user,
        ),
        PortalField(
          key: const Key('signup-pass'),
          label: context.tr('Senha (6 ou mais caracteres)', 'Password (6 or more characters)'),
          controller: pass,
          obscure: true,
          maxLength: 64,
          onSubmitted: (_) => _next(),
        ),
        Note(
            context.tr(
                'Sua conta fica só neste celular. Nada vai para a internet. Se esquecer a senha, dá para apagar os dados e começar de novo.',
                'Your account stays on this phone only. Nothing goes online. If you forget the password, you can delete the data and start over.'),
            icon: Ic.lock,
            small: true),
        if (role == Role.student)
          Text(
              context.tr('Tem menos de 12 anos? Crie a conta junto com um responsável.',
                  'Under 12? Create the account together with a parent or caregiver.'),
              style: ts(11, 15, md, p.muted)),
      ],
    );
  }

  Widget _second(BuildContext context) {
    final p = context.pal;
    if (role == Role.student) {
      return PortalPage(
        gap: 13,
        actions: [
          PButton(context.tr('Criar conta e fazer o diagnóstico', 'Create account and take the check-in'),
              key: const Key('signup-create-diagnostic'),
              icon: Ic.arrow,
              onTap: () => _create(diagnostic: true)),
          PButton(context.tr('Criar conta e ir para o início', 'Create account and go home'),
              key: const Key('signup-create'),
              icon: Ic.bookMint,
              primary: false,
              onTap: _create),
        ],
        children: [
          PageIntro(
            eyebrow: context.tr('PASSO 2 DE 2', 'STEP 2 OF 2'),
            title: context.tr('Em que ano você está?', 'What grade are you in?'),
            subtitle: context.tr('Assim o diagnóstico e as aulas combinam com a sua série.',
                'So the check-in and lessons match your grade.'),
          ),
          ChipRow<int>(
            gap: 6,
            options: lessonGrades,
            value: grade,
            label: (g) => gradeChip(g, context.en),
            onChanged: (g) => setState(() => grade = g),
          ),
          Text(gradeLabel(grade, context.en), style: ts(13, 17, b, p.text)),
          Note(
              context.tr('O diagnóstico tem 6 questões, sem nota e sem cronômetro. Mostra onde você está forte e onde precisa de ajuda.',
                  'The check-in has 6 questions, no grade and no timer. It shows where you are strong and where you need help.'),
              icon: Ic.clockNote),
        ],
      );
    }
    return PortalPage(
      gap: 13,
      actions: [
        PButton(context.tr('Criar conta', 'Create account'),
            key: const Key('signup-create'), icon: Ic.arrow, onTap: _create),
      ],
      children: [
        PageIntro(
          eyebrow: context.tr('PASSO 2 DE 2', 'STEP 2 OF 2'),
          title: context.tr('Quantas crianças você acompanha?', 'How many children do you follow?'),
          subtitle: context.tr('Você vê o progresso de cada uma separado.',
              'You see each child’s progress separately.'),
        ),
        ChipRow<int>(
          gap: 6,
          options: [for (var i = 1; i <= maxKids; i++) i],
          value: kidCount,
          label: (n) => '$n',
          onChanged: (n) => setState(() => kidCount = n),
        ),
        for (var i = 0; i < kidCount; i++)
          Container(
            key: Key('signup-kid-$i'),
            padding: const EdgeInsets.all(10),
            decoration: cardBox(p, 13),
            child: Gap(8, [
              Text(context.tr('Criança ${i + 1}', 'Child ${i + 1}'), style: ts(12, 16, xb, p.accentText)),
              PortalField(
                key: Key('signup-kid-name-$i'),
                label: context.tr('Apelido', 'Nickname'),
                hint: context.tr('Ex.: Lia. Não use o nome completo.', 'E.g. Lia. Not the full name.'),
                controller: kidNames[i],
              ),
              ChipRow<int>(
                gap: 5,
                options: lessonGrades,
                value: kidGrades[i],
                label: (g) => gradeChip(g, context.en),
                onChanged: (g) => setState(() => kidGrades[i] = g),
              ),
            ]),
          ),
        Note(
            context.tr('Guardamos só o apelido e a série de cada criança, e só neste celular.',
                'We keep only each child’s nickname and grade, and only on this phone.'),
            icon: Ic.lock,
            small: true),
      ],
    );
  }
}

class _GenderCard extends StatelessWidget {
  const _GenderCard(
      {super.key, required this.gender, required this.selected, required this.onTap});
  final Gender gender;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final label = switch (gender) {
      Gender.male => context.tr('Masculino', 'Male'),
      Gender.female => context.tr('Feminino', 'Female'),
      Gender.nonBinary => context.tr('Não binário', 'Non-binary'),
    };
    return Tap(
      label: label,
      selected: selected,
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 9),
        decoration: cardBox(p, 12, selected: selected),
        child: Column(children: [
          Avatar(gender, 64),
          const SizedBox(height: 6),
          Text(label, textAlign: TextAlign.center, style: ts(12, 16, b, p.text)),
        ]),
      ),
    );
  }
}

class SignInScreen extends StatefulWidget {
  const SignInScreen({super.key});

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  final pass = TextEditingController();

  @override
  void dispose() {
    pass.dispose();
    super.dispose();
  }

  void _enter() {
    if (account.value?.checks(pass.text) ?? false) {
      signedIn.value = true;
    } else {
      portalNote(context, 'Senha incorreta. Tente de novo.', 'Wrong password. Try again.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final a = account.value!;
    return PortalPage(
      home: true,
      gap: 13,
      actions: [
        PButton(context.tr('Entrar', 'Sign in'),
            key: const Key('signin-enter'), icon: Ic.arrow, onTap: _enter),
        PButton(context.tr('Esqueci a senha', 'I forgot the password'),
            key: const Key('signin-forgot'),
            icon: Ic.info,
            primary: false,
            onTap: () => confirmDeleteMyData(context, AppScope.of(context).progress)),
      ],
      children: [
        PageIntro(
          eyebrow: context.tr('ENTRAR', 'SIGN IN'),
          title: context.tr('Oi de novo, ${a.username}!', 'Welcome back, ${a.username}!'),
          subtitle: context.tr('Digite sua senha para continuar.', 'Enter your password to continue.'),
          eagle: Ic.eagleHome,
          eagleSize: 92,
          avatar: myAvatar(92),
        ),
        PortalField(
          key: const Key('signin-pass'),
          label: context.tr('Senha', 'Password'),
          controller: pass,
          obscure: true,
          maxLength: 64,
          onSubmitted: (_) => _enter(),
        ),
        Note(
            context.tr('Esqueceu a senha? A conta fica só neste celular, então o jeito é apagar os dados daqui e criar outra.',
                'Forgot it? The account lives only on this phone, so the way out is to delete the data here and create a new one.'),
            icon: Ic.infoNote,
            small: true),
      ],
    );
  }
}

/// A small underlined "sign out" link for the home screens.
class SignOutLink extends StatelessWidget {
  const SignOutLink({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final a = account.value;
    if (a == null) return const SizedBox.shrink();
    return Align(
      alignment: Alignment.centerLeft,
      child: Tap(
        key: const Key('home-sign-out'),
        label: context.tr('Sair da conta', 'Sign out'),
        onTap: signOut,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Icon(Icons.logout, size: 18, color: p.muted),
            const SizedBox(width: 6),
            Text(context.tr('Sair da conta (${a.username})', 'Sign out (${a.username})'),
                style: ts(12, 16, b, p.muted)
                    .copyWith(decoration: TextDecoration.underline, decorationColor: p.muted)),
          ]),
        ),
      ),
    );
  }
}
