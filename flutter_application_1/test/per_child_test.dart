// On a shared phone each child keeps their own practice, study plan and
// check-in, and the parent portal shows that child's real work.
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:flutter_application_1/practice.dart';
import 'package:flutter_application_1/portal/account.dart';
import 'package:flutter_application_1/portal/checkins.dart';
import 'package:flutter_application_1/portal/parent.dart';
import 'package:flutter_application_1/portal/plan.dart';
import 'package:flutter_application_1/portal/store.dart';
import 'package:flutter_application_1/portal/ui.dart';

final maker = QuestionMaker(Random(1));

/// One finished round: [right] first-try answers, then misses.
void playRound(Progress p, {required int right, required int wrong, Skill skill = Skill.discount}) {
  p.sessions.add([
    for (var i = 0; i < right; i++) Answered(maker.make(skill), Outcome.firstTry),
    for (var i = 0; i < wrong; i++) Answered(maker.make(skill), Outcome.notYet),
  ]);
  p.changed();
}

Account parent() => Account.create(
    username: 'mae',
    password: 'segredo1',
    role: Role.parent,
    kids: [Kid('Ana', 7), Kid('Leo', 9)]);

Widget app(Widget page) => MaterialApp(
    builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(disableAnimations: true), child: child!),
    home: PortalScope(child: page));

void main() {
  late Progress progress;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    portalEnglish.value = true;
    account.value = null;
    activeKid.value = 0;
    myPlan.value = null;
    lastCheckin.value = null;
    progress = Progress();
    followLearner(progress);
  });

  test('two children on one phone keep their own practice', () {
    account.value = parent();
    playRound(progress, right: 3, wrong: 2);
    expect(account.value!.kids[0].practice, isNotNull);

    activeKid.value = 1; // Leo's turn: he starts empty
    expect(progress.sessions, isEmpty);
    playRound(progress, right: 5, wrong: 0);
    playRound(progress, right: 4, wrong: 1);

    activeKid.value = 0; // back to Ana: only her round
    expect(progress.sessions.length, 1);
    expect(account.value!.kids[0].progress.sessions.length, 1);
    expect(account.value!.kids[1].progress.sessions.length, 2);
  });

  test('each child keeps their own study plan and check-in', () {
    account.value = parent();
    myPlan.value = buildPlan(
        topic: PlanTopic.percentages, goal: PlanGoal.school, minutesPerDay: 15, daysPerWeek: 3);
    final help = [TopicResult(Topic.fractions)..asked = 1..answered = 1];
    lastCheckin.value = help;

    activeKid.value = 1;
    expect(myPlan.value, isNull);
    expect(lastCheckin.value, isNull);

    activeKid.value = 0;
    expect(myPlan.value!.topic, PlanTopic.percentages);
    expect(lastCheckin.value!.single.topic, Topic.fractions);
  });

  test('saved and loaded again, each child still has their own work', () {
    account.value = parent();
    playRound(progress, right: 2, wrong: 1);
    final back = Account.fromJson(account.value!.toJson());
    expect(back.kids[0].progress.sessions.single.length, 3);
    expect(back.kids[1].practice, isNull);
  });

  test('a student account keeps using the phone slots', () {
    account.value = Account.create(username: 'ana', password: 'segredo1', role: Role.student);
    playRound(progress, right: 1, wrong: 0);
    expect(progress.sessions.length, 1);
  });

  test('a parent phone saved before this change gives its work to the active child', () {
    playRound(progress, right: 2, wrong: 0); // practice from before there were slots
    final old = parent().toJson();
    for (final k in old['kids'] as List) {
      (k as Map).remove('practice');
      k.remove('plan');
    }
    account.value = Account.fromJson(old);
    expect(account.value!.kids[0].progress.sessions.length, 1);
    expect(progress.sessions.length, 1);

    // Only once: a later switch back finds Ana's own slot, Leo's stays empty.
    activeKid.value = 1;
    expect(progress.sessions, isEmpty);
    activeKid.value = 0;
    expect(progress.sessions.length, 1);
  });

  test('a new parent account starts each child empty, even after old practice', () {
    playRound(progress, right: 2, wrong: 0);
    account.value = parent();
    expect(progress.sessions, isEmpty);
    expect(account.value!.kids[0].practice, isNull);
  });

  testWidgets('the parent sees the active child’s real practice, not sample data', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    account.value = parent();
    playRound(progress, right: 3, wrong: 2);
    await tester.pumpWidget(app(const ParentOverview()));
    await tester.pumpAndSettle();
    expect(find.text('Sample data'), findsNothing);
    expect(find.byKey(const Key('parent-practice')), findsOneWidget);
    expect(find.text('3 of 5'), findsOneWidget);

    // Leo hasn't practiced yet.
    await tester.tap(find.text('Leo'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('parent-no-practice')), findsOneWidget);
    expect(find.byKey(const Key('parent-learning-empty')), findsOneWidget);
  });

  testWidgets('progress by topic shows the child’s skills', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    account.value = parent();
    playRound(progress, right: 3, wrong: 2, skill: Skill.discount);
    await tester.pumpWidget(app(const ProgressByTopic()));
    await tester.pumpAndSettle();
    expect(find.text('Discount'), findsOneWidget);
    expect(find.text('3 of 5'), findsOneWidget);
    expect(find.textContaining('LIA'), findsNothing);
  });
}
