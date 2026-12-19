import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:flutter_application_1/portal/ai_plan.dart';
import 'package:flutter_application_1/portal/checkins.dart';
import 'package:flutter_application_1/portal/plan.dart';
import 'package:flutter_application_1/portal/store.dart';
import 'package:flutter_application_1/portal/student_ai.dart';
import 'package:flutter_application_1/portal/ui.dart';

Widget app(Widget page) => MaterialApp(home: PortalScope(child: page));

Future<void> phone(WidgetTester tester) async {
  tester.view.physicalSize = const Size(390, 1400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

/// A check-in where fractions had 2 wrong, geometry 1 wrong, percentages all right.
List<TopicResult> checkin() {
  TopicResult r(Topic t, int answered, int right) => TopicResult(t)
    ..asked = answered
    ..answered = answered
    ..right = right;
  return [
    r(Topic.percentages, 2, 2),
    r(Topic.geometry, 2, 1),
    r(Topic.fractions, 2, 0),
  ];
}

void main() {
  setUp(() {
    lessonServer = 'http://server';
    lastCheckin.value = null;
  });
  tearDown(() {
    lessonServer = '';
    lastCheckin.value = null;
  });

  testWidgets('student picks a topic and the AI lesson is written for a student', (tester) async {
    await phone(tester);
    lastCheckin.value = checkin();
    await tester.pumpWidget(app(const StudentAiLesson()));
    // Weakest area comes first and is starred.
    expect(find.text('Frações ★'), findsOneWidget);
    await tester.tap(find.text('15 min'));
    await tester.tap(find.byKey(const Key('student-ai-generate')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    final lesson = tester.widget<AiLesson>(find.byType(AiLesson));
    expect(lesson.audience, 'student');
    expect(lesson.topic.pt, 'Frações');
    expect(lesson.minutes, 15);
  });

  test('weak-topic plan starts with the worst area and marks AI lessons', () {
    final gaps = helpTopics(checkin());
    expect(gaps, [Topic.fractions, Topic.geometry]);
    final plan = buildPlan(
        topic: PlanTopic.gaps, goal: PlanGoal.school, minutesPerDay: 15, daysPerWeek: 3, gaps: gaps);
    final steps = [for (final s in plan.sessions) ...s.steps];
    expect(steps.map((s) => s.titlePt), ['Frações e proporção', 'Geometria e medidas']);
    expect(steps.every((s) => s.byAi), isTrue);
    expect(steps.first.ai!.pt, 'Frações');

    lessonServer = '';
    expect(steps.any((s) => s.byAi), isFalse); // no server: shown as "em breve"
  });

  test('weak-topic plan survives a restart', () {
    final plan = buildPlan(
        topic: PlanTopic.gaps,
        goal: PlanGoal.enem,
        minutesPerDay: 20,
        daysPerWeek: 2,
        gaps: [Topic.algebra, Topic.offers]);
    final back = planFromJson(planToJson(plan));
    expect(back.gaps, [Topic.algebra, Topic.offers]);
    expect([for (final s in back.sessions) ...s.steps].map((s) => s.titleEn),
        [for (final s in plan.sessions) ...s.steps].map((s) => s.titleEn));
  });

  testWidgets('plan maker offers the weak-topic plan and a day opens the AI lesson', (tester) async {
    await phone(tester);
    lastCheckin.value = checkin();
    await tester.pumpWidget(app(const PlanMaker()));
    expect(find.byKey(const Key('plan-gaps-note')), findsOneWidget);
    expect(find.textContaining('Frações e proporção, Geometria e medidas'), findsOneWidget);
    expect(find.textContaining('escritas pela IA quando você abre o dia'), findsOneWidget);
    await tester.tap(find.byKey(const Key('plan-build')));
    await tester.pumpAndSettle();
    expect(find.textContaining('Frações e proporção · 15 min · IA'), findsOneWidget);
    await tester.ensureVisible(find.byKey(const Key('plan-step-Fractions and ratios')));
    await tester.tap(find.byKey(const Key('plan-step-Fractions and ratios')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    final lesson = tester.widget<AiLesson>(find.byType(AiLesson));
    expect(lesson.audience, 'student');
    expect(lesson.topic.pt, 'Frações');
  });

  testWidgets('without a server the plan note says no AI', (tester) async {
    await phone(tester);
    lessonServer = '';
    await tester.pumpWidget(app(const PlanMaker()));
    expect(find.textContaining('feito com as aulas deste app, sem IA'), findsOneWidget);
  });

  testWidgets('topic not ready: the other weak area is offered first', (tester) async {
    await phone(tester);
    lastCheckin.value = checkin();
    await tester.pumpWidget(app(AiLesson(
        minutes: 15,
        grade: 9,
        topic: const LessonTopic('Frações', 'Fractions'),
        audience: 'student',
        load: (_) async => throw AiPlanError('topic_not_covered', ''))));
    await tester.pumpAndSettle();
    expect(find.text('Ainda não temos aula de Frações.'), findsOneWidget);
    final first = tester.getTopLeft(find.byKey(const Key('ai-other-Área e perímetro'))).dy;
    final other = tester.getTopLeft(find.byKey(const Key('ai-other-Porcentagens'))).dy;
    expect(first < other, isTrue);
    expect(find.text('Seu ponto de partida mostrou que vale treinar'), findsOneWidget);
    expect(find.text('Fazer a aula sem internet'), findsOneWidget);
  });
}
