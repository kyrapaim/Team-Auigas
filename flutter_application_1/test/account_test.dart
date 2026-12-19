import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:flutter_application_1/portal/account.dart';
import 'package:flutter_application_1/portal/checkins.dart';
import 'package:flutter_application_1/portal/lessons.dart';
import 'package:flutter_application_1/portal/plan.dart';
import 'package:flutter_application_1/portal/ui.dart';

Widget app(Widget page) => MaterialApp(
    // The sign-up scene moves forever, so tests ask for reduced motion.
    builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(disableAnimations: true), child: child!),
    home: PortalScope(child: page));

Finder box(String key) =>
    find.descendant(of: find.byKey(Key(key)), matching: find.byType(TextField));

Future<void> press(WidgetTester tester, Finder f) async {
  await tester.ensureVisible(f);
  await tester.pumpAndSettle();
  await tester.tap(f);
  await tester.pumpAndSettle();
}

Future<void> next(WidgetTester tester) => press(tester, find.byKey(const Key('signup-next')));

Future<void> phone(WidgetTester tester) async {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    portalEnglish.value = false;
    portalDark.value = false;
    welcoming.value = false;
    account.value = null;
    signedIn.value = false;
    activeKid.value = 0;
    lastCheckin.value = null;
  });

  test('passwords are stored as a salted hash, never as text', () {
    final a = Account.create(username: 'ana', password: 'segredo1', role: Role.student);
    expect(a.hash, isNot(contains('segredo1')));
    expect(a.checks('segredo1'), isTrue);
    expect(a.checks('segredo2'), isFalse);
    final b = Account.create(username: 'ana', password: 'segredo1', role: Role.student);
    expect(b.salt, isNot(a.salt));
    expect(b.hash, isNot(a.hash));
    final back = Account.fromJson(a.toJson());
    expect(back.checks('segredo1'), isTrue);
    expect(back.toJson().toString(), isNot(contains('segredo1')));
  });

  test('gender is optional and survives saving', () {
    for (final g in [null, ...Gender.values]) {
      final a = Account.create(
          username: 'ana', password: 'segredo1', role: Role.student, gender: g);
      expect(Account.fromJson(a.toJson()).gender, g);
    }
    // Accounts saved before this field existed still open.
    final old = Account.create(username: 'ana', password: 'segredo1', role: Role.student).toJson()
      ..remove('gender');
    expect(Account.fromJson(old).gender, isNull);
  });

  testWidgets('each gender shows its character at sign-up and on the home screen', (tester) async {
    await phone(tester);
    Finder avatar(Gender g) => find.byWidgetPredicate((w) => w is Avatar && w.gender == g);
    await tester.pumpWidget(app(const AccountGate()));
    for (final g in Gender.values) {
      await press(tester, find.byKey(Key('signup-gender-${g.name}')));
      final stage = tester.widget<Image>(find.byKey(const Key('stage-character')));
      expect((stage.image as AssetImage).assetName, avatarFile(g));
    }
    account.value = Account.create(
        username: 'ze', password: 'segredo1', role: Role.parent, gender: Gender.male,
        kids: [Kid('Lia', 7)]);
    signedIn.value = true;
    await tester.pumpAndSettle();
    expect(avatar(Gender.male), findsOneWidget);
  });

  test('every diagnostic answer key is right', () {
    String key(CheckinItem q) => q.options[q.answer];
    expect(diagnostic67.map(key), ['R\$ 4', '1/2', 'R\$ 40', '8', '16 cm', '6']);
    expect(diagnostic89.map(key), ['R\$ 100', '8', '5', '30 cm²', '1/2', '3']);
    expect(diagnosticEM.map(key), ['R\$ 138', 'R\$ 21', '8 m³', '3 km', '7', '3/5']);
    for (final q in [...diagnostic67, ...diagnostic89, ...diagnosticEM]) {
      expect(q.source, isNotEmpty);
    }
    expect(diagnosticFor(6), diagnostic67);
    expect(diagnosticFor(9), diagnostic89);
    expect(diagnosticFor(12), diagnosticEM);
  });

  testWidgets('student signs up with a grade, then signs in again', (tester) async {
    await phone(tester);
    await tester.pumpWidget(app(const AccountGate()));
    await next(tester); // the character is optional
    await next(tester);
    expect(find.text('Escolha se você é estudante ou responsável.'), findsOneWidget);
    await press(tester, find.byKey(const Key('signup-student')));
    await next(tester);
    await next(tester);
    expect(find.text('Escolha o seu ano.'), findsOneWidget);
    await press(tester, find.text('1ª EM'));
    await next(tester);

    await tester.enterText(box('signup-user'), 'ana_7');
    await tester.enterText(box('signup-pass'), '123');
    await next(tester);
    expect(find.text('A senha precisa de pelo menos 6 caracteres.'), findsOneWidget);
    expect(account.value, isNull);
    await tester.enterText(box('signup-pass'), 'segredo1');
    await press(tester, find.byKey(const Key('signup-back')));
    expect(find.text('Em que ano você está?'), findsOneWidget);
    await next(tester); // going back keeps what was typed
    await next(tester);
    expect(find.text('Conta criada, ana_7!'), findsOneWidget);
    await press(tester, find.byKey(const Key('signup-diagnostic')));

    expect(account.value!.username, 'ana_7');
    expect(account.value!.grade, 10);
    expect(find.text('1ª série do Ensino Médio'), findsOneWidget); // check-in opened at her grade
    await tester.tap(find.byKey(const Key('checkin-start')));
    await tester.pumpAndSettle();
    expect(find.textContaining('ENEM Matriz'), findsOneWidget);

    signOut();
    await tester.pumpWidget(const SizedBox()); // a fresh start of the app
    await tester.pumpWidget(app(const AccountGate()));
    await tester.pumpAndSettle();
    expect(find.text('Oi de novo, ana_7!'), findsOneWidget);
    final pass = find.descendant(of: find.byKey(const Key('signin-pass')), matching: find.byType(TextField));
    await tester.enterText(pass, 'errada1');
    await tester.tap(find.byKey(const Key('signin-enter')));
    await tester.pump();
    expect(find.text('Senha incorreta. Tente de novo.'), findsOneWidget);
    await tester.enterText(pass, 'segredo1');
    await tester.tap(find.byKey(const Key('signin-enter')));
    await tester.pumpAndSettle();
    expect(signedIn.value, isTrue);
    expect(find.textContaining('Oi, ana_7!'), findsOneWidget);
    expect(find.byKey(const Key('student-parent')), findsNothing);
  });

  testWidgets('parent adds two children and tracks each one', (tester) async {
    await phone(tester);
    await tester.pumpWidget(app(const AccountGate()));
    await next(tester);
    await press(tester, find.byKey(const Key('signup-parent')));
    await next(tester);
    await press(tester, find.descendant(of: find.byKey(const Key('signup-kid-count')), matching: find.text('2')));
    await tester.enterText(box('signup-kid-name-0'), 'Lia');
    await tester.enterText(box('signup-kid-name-1'), 'Davi');
    await press(tester, find.descendant(of: find.byKey(const Key('signup-kid-1')), matching: find.text('9º')));
    await next(tester);
    await tester.enterText(box('signup-user'), 'mae.lia');
    await tester.enterText(box('signup-pass'), 'segredo1');
    await next(tester);
    await press(tester, find.byKey(const Key('signup-home')));

    expect(account.value!.kids.map((k) => '${k.name}:${k.grade}'), ['Lia:7', 'Davi:9']);
    expect(find.text('Lia · 7º ano'), findsOneWidget);
    expect(find.text('Lia ainda não descobriu o ponto de partida.'), findsOneWidget);

    await tester.tap(find.descendant(of: find.byKey(const Key('parent-kids')), matching: find.text('Davi')));
    await tester.pumpAndSettle();
    expect(find.text('Davi · 9º ano'), findsOneWidget);

    // Davi takes the check-in on the parent's phone: answers all right.
    await tester.tap(find.byKey(const Key('parent-diagnostic-start')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('checkin-start')));
    await tester.pumpAndSettle();
    for (final q in diagnostic89) {
      await tester.tap(find.byKey(Key('checkin-choice-${q.answer}')));
      await tester.pump();
      await tester.tap(find.byKey(const Key('checkin-next')));
      await tester.pumpAndSettle();
    }
    expect(account.value!.kids[1].results, isNotNull);
    expect(account.value!.kids[0].results, isNull);
    expect(lastCheckin.value, isNull); // not mixed with the student's own
    final split = strengths(account.value!.kids[1].results!);
    expect(split.help, isEmpty);
    expect(split.strong.length, 5); // 6 questions, 5 areas: two are algebra (Kyra's tag review)
  });

  testWidgets('sign-up fits a small phone with big text, in every theme', (tester) async {
    await phone(tester);
    tester.view.physicalSize = const Size(320, 568);
    tester.platformDispatcher.textScaleFactorTestValue = 1.5;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    for (final english in [false, true]) {
      portalEnglish.value = english;
      for (final theme in ['gibi', 'grafite', 'noite']) {
        await tester.pumpWidget(const SizedBox());
        await tester.pumpWidget(app(const AccountGate()));
        await press(tester, find.byKey(Key('signup-theme-$theme')));
        expect(portalDark.value, theme == 'noite');
        await next(tester);
        await press(tester, find.byKey(const Key('signup-parent')));
        await next(tester);
        await next(tester);
        expect(box('signup-user'), findsOneWidget);
      }
    }
  });

  testWidgets('roadmap is drawn as a trail with one current stop', (tester) async {
    await phone(tester);
    await tester.pumpWidget(app(const MathRoadmap()));
    expect(find.byKey(const Key('math-trail')), findsOneWidget);
    expect(find.text('VOCÊ ESTÁ AQUI'), findsOneWidget);
    expect(find.byKey(const Key('trail-stop-4')), findsOneWidget);
    await tester.tap(find.byKey(const Key('trail-stop-1')));
    await tester.pumpAndSettle();
    expect(find.byType(DiscountLesson), findsOneWidget);
  });
}
