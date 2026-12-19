// Sign-up in comic style, one question per screen: character, who is using
// the app, grade or children, then nickname and password.
import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import 'account.dart';
import 'ai_plan.dart' show gradeChip, gradeLabel, lessonGrades;
import 'checkins.dart';
import 'comic.dart';
import 'ui.dart';

const _backpack =
    '<svg viewBox="0 0 60 60"><g stroke="#16130f" stroke-width="4" stroke-linejoin="round"><path d="M21 14q0-9 9-9t9 9" fill="none"/><rect x="10" y="12" width="40" height="43" rx="13" fill="#ee4b2b"/><rect x="17" y="32" width="26" height="17" rx="5" fill="#ffd23f"/><path d="M19 23h22M30 32v6" fill="none"/></g></svg>';
const _home =
    '<svg viewBox="0 0 60 60"><g stroke="#16130f" stroke-width="4" stroke-linejoin="round"><rect x="11" y="26" width="38" height="29" fill="#3bb273"/><path d="M5 29L30 7l25 22z" fill="#ffd23f"/><path d="M30 50c-13-8-9-17-4-15q3 1 4 4q1-3 4-4c5-2 9 7-4 15z" fill="#ee4b2b" stroke-width="3"/></g></svg>';

enum _Step { character, who, level, login, done }

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  var step = _Step.character;
  ComicTheme theme = portalDark.value ? ComicTheme.noite : ComicTheme.gibi;
  Role? role;
  Gender? gender;
  final user = TextEditingController();
  final pass = TextEditingController();
  final scroll = ScrollController();
  int? grade;
  int kidCount = 1;
  final kidNames = [for (var i = 0; i < maxKids; i++) TextEditingController()];
  final kidGrades = List<int>.filled(maxKids, 7);

  /// Counts up so the character hops again.
  int beat = 0;

  /// What the character says about the last tap, in Portuguese and English.
  (String, String)? reply;
  String? error;

  @override
  void dispose() {
    user.dispose();
    pass.dispose();
    scroll.dispose();
    for (final c in kidNames) {
      c.dispose();
    }
    super.dispose();
  }

  /// A choice: the character hops and answers.
  void _pick(VoidCallback change, String pt, String en) => setState(() {
        change();
        reply = (pt, en);
        error = null;
        beat++;
      });

  void _go(_Step to) {
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() {
      step = to;
      reply = null;
      error = null;
      beat++;
    });
    if (scroll.hasClients) scroll.jumpTo(0);
  }

  void _back() => _go(_Step.values[step.index - 1]);

  void _next() {
    final problem = switch (step) {
      _Step.who when role == null => context.tr('Escolha se você é estudante ou responsável.',
          'Choose whether you are a student or a parent.'),
      _Step.level when role == Role.student && grade == null =>
        context.tr('Escolha o seu ano.', 'Choose your grade.'),
      _Step.login =>
        usernameProblem(user.text.trim(), context) ?? passwordProblem(pass.text, context),
      _ => null,
    };
    if (problem != null) {
      setState(() => error = problem);
      return;
    }
    if (step == _Step.login) _create();
    _go(_Step.values[step.index + 1]);
  }

  /// Saves the account. [welcoming] keeps this screen up for the last step.
  void _create() {
    welcoming.value = true;
    account.value = Account.create(
      username: user.text.trim(),
      password: pass.text,
      role: role!,
      grade: grade ?? 7,
      gender: gender,
      kids: role == Role.parent
          ? [
              for (var i = 0; i < kidCount; i++)
                Kid(
                    kidNames[i].text.trim().isEmpty
                        ? context.tr('Criança ${i + 1}', 'Child ${i + 1}')
                        : kidNames[i].text.trim(),
                    kidGrades[i])
            ]
          : null,
    );
    activeKid.value = 0;
  }

  void _finish({bool diagnostic = false}) {
    final nav = Navigator.of(context);
    signedIn.value = true;
    welcoming.value = false;
    if (diagnostic) {
      nav.push(MaterialPageRoute(builder: (_) => const PortalScope(child: CheckinStart())));
    }
  }

  void _setTheme(ComicTheme t) {
    setState(() => theme = t);
    portalDark.value = t == ComicTheme.noite; // the rest of the app follows
  }

  String _says() {
    final r = reply;
    if (r != null) return context.tr(r.$1, r.$2);
    return switch (step) {
      _Step.character => context.tr('E aí! Quem vai com você?', 'Hey! Who’s coming with you?'),
      _Step.who => context.tr('Me conta: quem é você?', 'Tell me: who are you?'),
      _Step.level => context.tr('Assim eu acerto o nível.', 'So I get the level right.'),
      _Step.login => context.tr('Falta pouco!', 'Almost there!'),
      _Step.done => context.tr('Valeu! Bora começar?', 'Nice! Ready to start?'),
    };
  }

  @override
  Widget build(BuildContext context) {
    final c = ComicColors.of(theme);
    final first = step == _Step.character, done = step == _Step.done;
    final short = MediaQuery.sizeOf(context).height < 700;
    return PopScope(
      // Android's back button goes to the previous question.
      canPop: first,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        done ? _finish() : _back();
      },
      child: ComicScene(
        colors: c,
        child: Scaffold(
          backgroundColor: Colors.transparent,
          body: Stack(children: [
            SafeArea(
              child: LayoutBuilder(
                builder: (context, box) => SingleChildScrollView(
                  controller: scroll,
                  child: ConstrainedBox(
                    constraints: BoxConstraints(minHeight: box.maxHeight),
                    child: Center(
                      child: Container(
                        constraints: const BoxConstraints(maxWidth: 440),
                        padding: const EdgeInsets.fromLTRB(14, 12, 18, 20),
                        child: Column(mainAxisSize: MainAxisSize.min, children: [
                          _top(c),
                          const SizedBox(height: 12),
                          Container(
                            decoration: c.box(fill: c.panel, radius: 22, shadow: 7),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(18),
                              child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.stretch,
                                  children: [
                                    ComicStage(
                                      colors: c,
                                      image: avatarFile(gender ?? Gender.nonBinary),
                                      says: _says(),
                                      beat: beat,
                                      centered: first,
                                      height: first ? (short ? 210 : 280) : (short ? 140 : 180),
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.fromLTRB(16, 14, 18, 18),
                                      child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.stretch,
                                          children: [
                                            _progress(c),
                                            const SizedBox(height: 14),
                                            ..._question(c),
                                            if (error != null) ...[
                                              const SizedBox(height: 14),
                                              _errorLine(c),
                                            ],
                                            const SizedBox(height: 20),
                                            ..._buttons(c),
                                          ]),
                                    ),
                                  ]),
                            ),
                          ),
                        ]),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            if (done) const Positioned.fill(child: Confetti()),
          ]),
        ),
      ),
    );
  }

  Widget _top(ComicColors c) {
    Widget group(List<(Key, String, bool, VoidCallback)> items) => Container(
          height: 46,
          decoration: BoxDecoration(
            color: c.panel,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: c.ink, width: 3),
            boxShadow: [BoxShadow(color: c.ink, offset: const Offset(3, 3))],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(9),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              for (final (key, label, on, tap) in items)
                Tap(
                  key: key,
                  label: label,
                  selected: on,
                  onTap: tap,
                  child: ExcludeSemantics(
                    child: Container(
                      height: 40,
                      constraints: const BoxConstraints(minWidth: 32),
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                      color: on ? c.pick : Colors.transparent,
                      alignment: Alignment.center,
                      child: Text(label, style: ts(12, 16, b, c.onChoice(on))),
                    ),
                  ),
                ),
            ]),
          ),
        );
    Widget fit(Widget child) => FittedBox(fit: BoxFit.scaleDown, child: child);
    return SizedBox(
      width: double.infinity,
      // Breaks into two lines on small phones or with big text.
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 8,
        runSpacing: 10,
        children: [
          fit(OutlinedTitle(brandName.toUpperCase(), ink: c.ink)),
          fit(group([
        (const Key('portal-lang-PT'), 'PT', !context.en, () => portalEnglish.value = false),
        (const Key('portal-lang-EN'), 'EN', context.en, () => portalEnglish.value = true),
          ])),
          fit(group([
        for (final t in ComicTheme.values)
          (
            Key('signup-theme-${t.name}'),
            switch (t) {
              ComicTheme.gibi => context.tr('Gibi', 'Comic'),
              ComicTheme.grafite => context.tr('Grafite', 'Graffiti'),
              ComicTheme.noite => context.tr('Noite', 'Night'),
            },
            theme == t,
            () => _setTheme(t)
          ),
          ])),
        ],
      ),
    );
  }

  Widget _progress(ComicColors c) {
    final n = step == _Step.done ? 4 : step.index + 1;
    return Semantics(
      label: context.tr('Passo $n de 4', 'Step $n of 4'),
      child: Row(children: [
        for (var i = 0; i < 4; i++) ...[
          if (i > 0) const SizedBox(width: 6),
          Expanded(
            child: AnimatedContainer(
              duration: comicTime(context, 250),
              height: 11,
              decoration: BoxDecoration(
                color: i < n ? c.done : c.field,
                border: Border.all(color: c.ink, width: 3),
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),
        ],
      ]),
    );
  }

  Widget _errorLine(ComicColors c) => Semantics(
        liveRegion: true,
        child: Container(
          padding: const EdgeInsets.only(left: 10),
          decoration: const BoxDecoration(
              border: Border(left: BorderSide(color: Color(0xFFEE3B2B), width: 6))),
          child: Text(error!, style: ts(13, 18, b, c.text)),
        ),
      );

  List<Widget> _question(ComicColors c) {
    Widget title(String text) =>
        Semantics(header: true, child: Text(text, style: ts(25, 29, xb, c.text, spacing: -.4)));
    Widget note(String text) => Text(text, style: ts(13, 18, md, c.soft));
    const gap = SizedBox(height: 12);
    switch (step) {
      case _Step.character:
        return [
          title(context.tr('Escolha seu personagem', 'Choose your character')),
          const SizedBox(height: 4),
          note(context.tr('Opcional. Seu gênero serve só para o avatar.',
              'Optional. Your gender only sets the avatar.')),
          gap,
          Row(children: [
            for (final g in Gender.values) ...[
              if (g != Gender.values.first) const SizedBox(width: 10),
              Expanded(child: _character(c, g)),
            ],
          ]),
        ];
      case _Step.who:
        return [
          title(context.tr('Quem vai usar?', 'Who is using the app?')),
          gap,
          _who(
              c,
              Role.student,
              _backpack,
              context.tr('Sou estudante', 'I’m a student'),
              context.tr('Do 6º ano à 3ª série do Ensino Médio',
                  'From 6th grade to the last year of high school')),
          gap,
          _who(
              c,
              Role.parent,
              _home,
              context.tr('Sou mãe, pai ou responsável', 'I’m a parent or caregiver'),
              context.tr('Acompanhe uma ou mais crianças', 'Follow one or more children')),
        ];
      case _Step.level when role == Role.student:
        return [
          title(context.tr('Em que ano você está?', 'What grade are you in?')),
          gap,
          ComicChips(
            colors: c,
            options: lessonGrades,
            value: grade,
            label: (g) => gradeChip(g, context.en),
            onChanged: (g) => _pick(() => grade = g, '${gradeLabel(g, false)}. Anotado!',
                '${gradeLabel(g, true)}. Got it!'),
          ),
        ];
      case _Step.level:
        return [
          title(context.tr('Quantas crianças você acompanha?', 'How many children do you follow?')),
          gap,
          ComicChips(
            key: const Key('signup-kid-count'),
            colors: c,
            perRow: maxKids,
            options: [for (var i = 1; i <= maxKids; i++) i],
            value: kidCount,
            label: (n) => '$n',
            onChanged: (n) => _pick(() => kidCount = n, 'Anotado!', 'Got it!'),
          ),
          for (var i = 0; i < kidCount; i++) ...[
            const SizedBox(height: 16),
            Column(
              key: Key('signup-kid-$i'),
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ComicField(
                  key: Key('signup-kid-name-$i'),
                  colors: c,
                  label: context.tr('Criança ${i + 1}: apelido', 'Child ${i + 1}: nickname'),
                  hint: context.tr('Não use o nome completo', 'Not the full name'),
                  controller: kidNames[i],
                  maxLength: 20,
                ),
                const SizedBox(height: 10),
                ComicChips(
                  colors: c,
                  options: lessonGrades,
                  value: kidGrades[i],
                  label: (g) => gradeChip(g, context.en),
                  onChanged: (g) => setState(() => kidGrades[i] = g),
                ),
              ],
            ),
          ],
          const SizedBox(height: 14),
          note(context.tr(
              'Guardamos só o apelido e a série de cada criança, e só neste celular.',
              'We keep only each child’s nickname and grade, and only on this phone.')),
        ];
      case _Step.login:
        return [
          title(context.tr('Crie seu login', 'Create your login')),
          gap,
          ComicField(
            key: const Key('signup-user'),
            colors: c,
            label: context.tr('Nome de usuário', 'Username'),
            hint: context.tr('Um apelido, não seu nome', 'A nickname, not your name'),
            controller: user,
            maxLength: 20,
          ),
          gap,
          ComicField(
            key: const Key('signup-pass'),
            colors: c,
            label: context.tr('Senha', 'Password'),
            hint: context.tr('6 ou mais caracteres', '6 or more characters'),
            controller: pass,
            obscure: true,
            maxLength: 64,
            onSubmitted: (_) => _next(),
          ),
          gap,
          note(context.tr(
              'Sua conta fica só neste celular. Nada vai para a internet. Se esquecer a senha, dá para apagar os dados e começar de novo.',
              'Your account stays on this phone only. Nothing goes online. If you forget the password, you can delete the data and start over.')),
          if (role == Role.student) ...[
            const SizedBox(height: 6),
            note(context.tr('Tem menos de 12 anos? Crie a conta junto com um responsável.',
                'Under 12? Create the account together with a parent or caregiver.')),
          ],
        ];
      case _Step.done:
        return [
          title(context.tr(
              'Conta criada, ${user.text.trim()}!', 'You’re in, ${user.text.trim()}!')),
          const SizedBox(height: 6),
          Text(
              role == Role.student
                  ? context.tr(
                      'Quer descobrir por onde começar? São 6 questões, sem nota e sem cronômetro.',
                      'Want to find where to start? It’s 6 questions, with no grade and no timer.')
                  : context.tr('Agora é só acompanhar e aprender junto.',
                      'Now you can follow along and learn together.'),
              style: ts(15, 21, md, c.soft)),
        ];
    }
  }

  Widget _character(ComicColors c, Gender g) {
    final name = switch (g) {
      Gender.male => 'José',
      Gender.female => 'Maria',
      Gender.nonBinary => 'Augustos',
    };
    final kind = switch (g) {
      Gender.male => context.tr('Masculino', 'Male'),
      Gender.female => context.tr('Feminino', 'Female'),
      Gender.nonBinary => context.tr('Não binário', 'Non-binary'),
    };
    final on = gender == g;
    return ComicButton(
      key: Key('signup-gender-${g.name}'),
      colors: c,
      label: '$name, $kind',
      selected: on,
      padding: const EdgeInsets.fromLTRB(2, 7, 2, 8),
      // A second tap clears the choice, since it is optional.
      onTap: on
          ? () => setState(() {
                gender = null;
                reply = null;
                beat++;
              })
          : () => _pick(() => gender = g,
              g == Gender.female ? 'Oi! Eu sou a $name!' : 'Oi! Eu sou o $name!', 'Hi! I’m $name!'),
      child: Column(children: [
        Image.asset(avatarFile(g), height: 62, filterQuality: FilterQuality.medium),
        const SizedBox(height: 4),
        FittedBox(child: Text(name, style: ts(15, 19, xb, c.onChoice(on)))),
        FittedBox(child: Text(kind, style: ts(11, 15, md, c.onChoice(on)))),
      ]),
    );
  }

  Widget _who(ComicColors c, Role r, String icon, String title, String subtitle) {
    final on = role == r;
    return ComicButton(
      key: Key('signup-${r.name}'),
      colors: c,
      label: '$title. $subtitle',
      selected: on,
      onTap: () => r == Role.student
          ? _pick(() => role = r, 'Boa! Vamos estudar juntos.', 'Great! Let’s study together.')
          : _pick(() => role = r, 'Que bom! Vamos aprender juntos.', 'Great! Let’s learn together.'),
      child: Row(children: [
        SvgPicture.string(icon, width: 50),
        const SizedBox(width: 14),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title, style: ts(16, 20, xb, c.onChoice(on))),
            const SizedBox(height: 2),
            Text(subtitle, style: ts(12, 16, md, c.onChoice(on))),
          ]),
        ),
      ]),
    );
  }

  List<Widget> _buttons(ComicColors c) {
    Widget big(String key, String label, VoidCallback onTap, {bool main = true}) => ComicButton(
          key: Key(key),
          colors: c,
          label: label,
          fill: main ? c.go : c.field,
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 15),
          onTap: onTap,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(label.toUpperCase(), style: ts(20, 24, xb, main ? c.goText : c.text)),
          ),
        );
    if (step == _Step.done) {
      return [
        if (role == Role.student) ...[
          big('signup-diagnostic', context.tr('Fazer o diagnóstico', 'Take the check-in'),
              () => _finish(diagnostic: true)),
          const SizedBox(height: 12),
        ],
        big('signup-home', context.tr('Ir para o início', 'Go to the home screen'), _finish,
            main: role == Role.parent),
      ];
    }
    final next = switch (step) {
      _Step.character => context.tr('Bora!', 'Let’s go!'),
      _Step.login => context.tr('Criar conta', 'Create account'),
      _ => context.tr('Continuar', 'Continue'),
    };
    return [
      Row(children: [
        if (step != _Step.character) ...[
          SizedBox(
            width: 60,
            child: ComicButton(
              key: const Key('signup-back'),
              colors: c,
              label: context.tr('Voltar', 'Back'),
              padding: const EdgeInsets.symmetric(vertical: 15),
              onTap: _back,
              child: Icon(Icons.arrow_back, color: c.text),
            ),
          ),
          const SizedBox(width: 12),
        ],
        Expanded(child: big('signup-next', next, _next)),
      ]),
    ];
  }
}
