// A child's own phone shares a summary by QR code or text; the parent's
// phone reads it. Nothing goes online and no name is in the code.
import 'dart:convert';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:flutter_application_1/app_scope.dart';
import 'package:flutter_application_1/practice.dart';
import 'package:flutter_application_1/portal/account.dart';
import 'package:flutter_application_1/portal/checkins.dart';
import 'package:flutter_application_1/portal/parent.dart';
import 'package:flutter_application_1/portal/plan.dart';
import 'package:flutter_application_1/portal/share.dart';
import 'package:flutter_application_1/portal/ui.dart';

final maker = QuestionMaker(Random(2));

Progress practiced() => Progress()
  ..sessions.add([
    Answered(maker.make(Skill.discount), Outcome.firstTry),
    Answered(maker.make(Skill.discount), Outcome.notYet),
    Answered(maker.make(Skill.increase), Outcome.withHint),
  ]);

Widget app(Widget page, {Progress? progress}) => MaterialApp(
    builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(disableAnimations: true), child: child!),
    home: AppScope(progress: progress ?? Progress(), child: PortalScope(child: page)));

Future<void> phone(WidgetTester tester) async {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    portalEnglish.value = true;
    account.value = null;
    activeKid.value = 0;
    myPlan.value = null;
    lastCheckin.value = null;
  });

  test('the code round-trips and holds no name or password', () {
    account.value = Account.create(username: 'anazinha', password: 'segredo1', role: Role.student, grade: 8);
    lastCheckin.value = [TopicResult(Topic.fractions)..asked = 2..answered = 2..right = 1];
    myPlan.value = buildPlan(
        topic: PlanTopic.percentages, goal: PlanGoal.school, minutesPerDay: 15, daysPerWeek: 3);
    final code = shareCode(ShareSummary.fromPhone(practiced(), now: DateTime(2026, 12, 19)));

    expect(code.startsWith('AUG1.'), isTrue);
    final inside = utf8.decode(base64Url.decode(base64Url.normalize(code.substring(5))));
    expect(inside, isNot(contains('anazinha')));
    expect(inside, isNot(contains('segredo')));

    final back = readShareCode(code)!;
    expect(back.grade, 8);
    expect(back.made, '2026-12-19');
    expect(back.rounds, 1);
    expect(back.questions, 3);
    expect(back.firstTry, 1);
    expect(back.skills[Skill.discount], [1, 0, 1]);
    expect(back.weakest, Skill.discount);
    expect(back.checkin.single.right, 1);
    expect(back.plan!.topic, PlanTopic.percentages);
    expect(code.length, lessThan(600)); // small enough for an easy QR
  });

  test('anything that is not our code is refused', () {
    expect(readShareCode('hello'), isNull);
    expect(readShareCode('AUG1.not-base64!!'), isNull);
    expect(readShareCode('AUG1.${base64Url.encode(utf8.encode('{"g":"x"}'))}'), isNull);
  });

  testWidgets('a student sees the QR and the same code as text', (tester) async {
    await phone(tester);
    account.value = Account.create(username: 'ana', password: 'segredo1', role: Role.student);
    await tester.pumpWidget(app(const ShareWithParent(), progress: practiced()));
    await tester.pumpAndSettle();
    expect(find.byType(QrImageView), findsOneWidget);
    final text = tester.widget<SelectableText>(find.byKey(const Key('share-text'))).data!;
    expect(readShareCode(text)!.questions, 3);
  });

  testWidgets('a parent pastes the code and sees the child’s own-phone work', (tester) async {
    await phone(tester);
    account.value = Account.create(username: 'ana', password: 'segredo1', role: Role.student);
    final code = shareCode(ShareSummary.fromPhone(practiced(), now: DateTime(2026, 12, 19)));

    account.value = Account.create(
        username: 'mae', password: 'segredo1', role: Role.parent, kids: [Kid('Ana', 7), Kid('Leo', 9)]);
    await tester.pumpWidget(app(const ParentOverview()));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('parent-shared')), findsNothing);

    await tester.ensureVisible(find.byKey(const Key('parent-update')));
    await tester.tap(find.byKey(const Key('parent-update')));
    await tester.pumpAndSettle();

    // A wrong code is explained, not accepted.
    await tester.enterText(find.byType(TextField), 'hello');
    await tester.tap(find.byKey(const Key('update-use')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('update-problem')), findsOneWidget);

    await tester.enterText(find.byType(TextField), code);
    await tester.tap(find.byKey(const Key('update-use')));
    await tester.pumpAndSettle();

    expect(account.value!.kids[0].shared, isNotNull);
    expect(account.value!.kids[1].shared, isNull);
    expect(find.byKey(const Key('parent-shared')), findsOneWidget);
    expect(find.text('as of 2026-12-19'), findsOneWidget);
    expect(find.text('1 of 3'), findsOneWidget);

    // Saved with the account, so it is there after a restart.
    final back = Account.fromJson(account.value!.toJson());
    expect(ShareSummary.fromJson(back.kids[0].shared!).rounds, 1);
  });
}
