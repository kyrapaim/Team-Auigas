import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:flutter_application_1/portal/account.dart';
import 'package:flutter_application_1/portal/checkins.dart';
import 'package:flutter_application_1/portal/lessons.dart';
import 'package:flutter_application_1/portal/plan.dart';
import 'package:flutter_application_1/portal/ui.dart';

Widget app(Widget page) => MaterialApp(home: PortalScope(child: page));

Future<void> phone(WidgetTester tester) async {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    portalEnglish.value = false;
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
      final card = find.byKey(Key('signup-gender-${g.name}'));
      await tester.ensureVisible(card);
      await tester.tap(card);
      await tester.pumpAndSettle();
      expect(avatar(g), findsNWidgets(2)); // the card and the welcome banner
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
    await tester.tap(find.byKey(const Key('signup-next')));
    await tester.pump();
    expect(find.text('Escolha se você é estudante ou responsável.'), findsOneWidget);

    await tester.tap(find.byKey(const Key('signup-student')));
    await tester.enterText(find.descendant(of: find.byKey(const Key('signup-user')), matching: find.byType(TextField)), 'ana_7');
    await tester.enterText(find.descendant(of: find.byKey(const Key('signup-pass')), matching: find.byType(TextField)), '123');
    await tester.tap(find.byKey(const Key('signup-next')));
    await tester.pump();
    expect(find.text('A senha precisa de pelo menos 6 caracteres.'), findsOneWidget);

    await tester.enterText(find.descendant(of: find.byKey(const Key('signup-pass')), matching: find.byType(TextField)), 'segredo1');
    await tester.tap(find.byKey(const Key('signup-next')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('portal-back'))); // back to step 1
    await tester.pumpAndSettle();
    expect(find.text('Crie sua conta'), findsOneWidget);
    await tester.tap(find.byKey(const Key('signup-next')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('1ª EM'));
    await tester.pump();
    await tester.tap(find.byKey(const Key('signup-create-diagnostic')));
    await tester.pumpAndSettle();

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
    await tester.tap(find.byKey(const Key('signup-parent')));
    await tester.enterText(find.descendant(of: find.byKey(const Key('signup-user')), matching: find.byType(TextField)), 'mae.lia');
    await tester.enterText(find.descendant(of: find.byKey(const Key('signup-pass')), matching: find.byType(TextField)), 'segredo1');
    await tester.tap(find.byKey(const Key('signup-next')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('2'));
    await tester.pump();
    await tester.enterText(find.descendant(of: find.byKey(const Key('signup-kid-name-0')), matching: find.byType(TextField)), 'Lia');
    await tester.enterText(find.descendant(of: find.byKey(const Key('signup-kid-name-1')), matching: find.byType(TextField)), 'Davi');
    await tester.tap(find.descendant(of: find.byKey(const Key('signup-kid-1')), matching: find.text('9º')));
    await tester.pump();
    await tester.ensureVisible(find.byKey(const Key('signup-create')));
    await tester.tap(find.byKey(const Key('signup-create')));
    await tester.pumpAndSettle();

    expect(account.value!.kids.map((k) => '${k.name}:${k.grade}'), ['Lia:7', 'Davi:9']);
    expect(find.text('Lia · 7º ano'), findsOneWidget);
    expect(find.text('Lia ainda não fez o diagnóstico.'), findsOneWidget);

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
    expect(split.strong.length, 6); // one area per question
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
