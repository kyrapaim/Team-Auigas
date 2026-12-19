import 'dart:io';
import 'dart:math';

import 'package:flutter_application_1/assistant.dart';
import 'package:flutter_application_1/main.dart';
import 'package:flutter_application_1/portal/plan.dart';
import 'package:flutter_application_1/portal/store.dart';
import 'package:flutter_application_1/practice.dart';
import 'package:flutter_application_1/safety_data.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('delete my data asks first, then clears phone and memory', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await loadPortalState();
    final progress = await tester.runAsync(loadPracticeProgress) as Progress;
    final q = QuestionMaker(Random(2)).make(Skill.discount);
    progress.sessions.add([Answered(q, Outcome.firstTry)]);
    progress.changed();
    myPlan.value = buildPlan(
        topic: PlanTopic.water, goal: PlanGoal.own, minutesPerDay: 15, daysPerWeek: 3);

    final app = SafetyApp(requireAccount: false, 
      assistant: SafetyAssistant(
          SafetyData.fromJsonString(File('assets/ssp_perus.json').readAsStringSync())),
      progress: progress,
    );
    await tester.pumpWidget(app);
    final button = find.byKey(const Key('home-delete-data'));
    await tester.scrollUntilVisible(button, 100);

    // Cancel keeps everything.
    await tester.tap(button);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('delete-cancel')));
    await tester.pumpAndSettle();
    expect(progress.sessions, hasLength(1));
    expect(myPlan.value, isNotNull);

    // Confirm deletes from memory and from the phone.
    await tester.tap(button);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('delete-confirm')));
    await tester.pumpAndSettle();
    expect(progress.sessions, isEmpty);
    expect(myPlan.value, isNull);
    expect(find.textContaining('Seus dados foram apagados'), findsOneWidget);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getKeys().where((k) => k.startsWith('practice.') || k.startsWith('portal.')),
        isEmpty);
    Progress.onChanged = null;
  });
}
