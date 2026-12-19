// Science check-in: its own questions per grade, and it keeps math results.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:flutter_application_1/portal/checkins.dart';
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
    portalEnglish.value = false;
    lastCheckin.value = null;
  });

  test('every grade band has six science questions with a valid answer and a source', () {
    for (final g in [6, 8, 10]) {
      final items = scienceFor(g);
      expect(items.length, 6);
      for (final i in items) {
        expect(i.topic.science, isTrue);
        expect(i.answer, inInclusiveRange(0, i.options.length - 1));
        expect(i.source, isNotEmpty);
      }
      // All three BNCC science units come up in each band.
      expect(items.map((i) => i.topic).toSet(), {Topic.matter, Topic.life, Topic.earth});
    }
  });

  test('a science check-in keeps the math results, and a new one replaces the old science', () {
    final math = summarize(diagnostic67, [for (final q in diagnostic67) CheckinAnswer(choice: q.answer)]);
    final sci = summarize(science67, [for (final q in science67) CheckinAnswer(choice: q.answer)]);
    final both = mergeCheckin(math, sci);
    expect(both.length, math.length + sci.length);
    final again = mergeCheckin(both, sci);
    expect(again.length, both.length);
    final newMath = mergeCheckin(again, math);
    expect(newMath.where((r) => r.topic.science).length, sci.length);
  });

  testWidgets('pick Science, answer, see a science start and the water lesson', (tester) async {
    await phone(tester);
    await tester.pumpWidget(app(const CheckinStart()));
    await tester.tap(find.byKey(const Key('checkin-subject-1')));
    await tester.pump();
    await tester.ensureVisible(find.byKey(const Key('checkin-start')));
    await tester.tap(find.byKey(const Key('checkin-start')));
    await tester.pumpAndSettle();
    expect(find.text('PONTO DE PARTIDA · CIÊNCIAS'), findsOneWidget);
    expect(find.text(science67.first.askPt), findsOneWidget);

    for (final q in science67) {
      // One wrong answer on the cell question; the rest right.
      final pick = q.topic == Topic.life && q == science67[2] ? (q.answer + 1) % 3 : q.answer;
      await tester.tap(find.byKey(Key('checkin-choice-$pick')));
      await tester.pump();
      await tester.tap(find.byKey(const Key('checkin-next')));
      await tester.pumpAndSettle();
    }
    expect(find.text('5 de 6'), findsOneWidget);
    expect(find.text('Vida e evolução'), findsOneWidget);
    expect(find.text('Para onde vai a água? · 15 min'), findsOneWidget);
    expect(lastCheckin.value!.every((r) => r.topic.science), isTrue);
  });
}
