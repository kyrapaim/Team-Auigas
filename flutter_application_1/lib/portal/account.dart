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
import 'checkins.dart';
import 'parent.dart';
import 'signup.dart';
import 'store.dart';
import 'student.dart';
import '../practice.dart';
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
          border: Border.all(color: const Color(0xFF16130F), width: 3),
          boxShadow: const [BoxShadow(color: Color(0xFF16130F), offset: Offset(3, 3))],
        ),
        child: ClipOval(
          child: Image.asset(avatarFile(gender), fit: BoxFit.contain, excludeFromSemantics: true),
        ),
      );
}

/// The signed-up user's avatar, or null before there is an account (the
/// page keeps its own eagle). No gender picked means Augustos, as on the
/// sign-up screen.
Widget? myAvatar(double size) {
  final a = account.value;
  return a == null ? null : Avatar(a.gender ?? Gender.nonBinary, size);
}

const maxKids = 5;

/// A child a parent follows. Only a nickname and a grade, never a full name.
/// On a shared phone each child also keeps their own practice and study plan
/// (see followLearner in store.dart). All of it stays on this phone.
class Kid {
  Kid(this.name, this.grade,
      {this.results, this.practice, this.plan, this.shared, this.legacy = false});
  String name;

  /// Saved by a version without per-child practice. The phone's practice
  /// and plan from then are given to the active child once (store.dart).
  bool legacy;
  int grade;

  /// The child's last diagnostic, or null if not taken yet.
  List<TopicResult>? results;

  /// The child's ENEM practice (Progress.toJson), or null if none yet.
  Map<String, dynamic>? practice;

  /// The child's study plan (planToJson), or null if none yet.
  Map<String, dynamic>? plan;

  /// The last summary scanned from the child's own phone (share.dart).
  Map<String, dynamic>? shared;

  /// The child's practice rounds, rebuilt from [practice].
  Progress get progress {
    try {
      return practice == null ? Progress() : Progress.fromJson(practice!);
    } catch (_) {
      return Progress();
    }
  }

  Map<String, Object?> toJson() => {
        'name': name,
        'grade': grade,
        'results': results == null ? null : [for (final r in results!) checkinToJson(r)],
        'practice': practice,
        'plan': plan,
        'shared': shared,
      };

  static Kid fromJson(Map<String, dynamic> j) => Kid(
        j['name'] as String,
        j['grade'] as int,
        results: j['results'] == null
            ? null
            : [for (final r in j['results'] as List) checkinFromJson(r as Map<String, dynamic>)],
        practice: (j['practice'] as Map?)?.cast<String, dynamic>(),
        plan: (j['plan'] as Map?)?.cast<String, dynamic>(),
        shared: (j['shared'] as Map?)?.cast<String, dynamic>(),
        legacy: !j.containsKey('practice'),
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

/// True once the password was entered; saved, so it lasts until "Sign out".
final ValueNotifier<bool> signedIn = ValueNotifier<bool>(false);

/// True from the moment the account is created until the sign-up's last step is
/// closed, so the sign-in does not replace it.
final ValueNotifier<bool> welcoming = ValueNotifier<bool>(false);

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
        listenable: Listenable.merge([account, signedIn, welcoming]),
        builder: (context, _) {
          final a = account.value;
          if (a == null || welcoming.value) return const SignUpScreen();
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
