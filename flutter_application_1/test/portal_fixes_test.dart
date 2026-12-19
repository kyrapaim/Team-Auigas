// Regression tests for two fixes made when the app started opening on the
// student portal (2026-12-19).
import 'dart:io';
import 'dart:math';

import 'package:flutter_application_1/assistant.dart';
import 'package:flutter_application_1/main.dart';
import 'package:flutter_application_1/portal/store.dart';
import 'package:flutter_application_1/portal/ui.dart';
import 'package:flutter_application_1/practice.dart';
import 'package:flutter_application_1/safety_data.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

SafetyAssistant _assistant() => SafetyAssistant(
      SafetyData.fromJsonString(File('assets/ssp_perus.json').readAsStringSync()),
    );

/// Answers every question in the round right, then shows the result.
Future<void> _playRound(WidgetTester tester, List<Question> qs) async {
  for (final q in qs) {
    await choose(tester, q.answerIndex);
    await tester.tap(find.byKey(const Key('check')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('next')));
    await tester.pumpAndSettle();
  }
}

/// Taps choice [i] of the practice question on screen.
Future<void> choose(WidgetTester tester, int i) async {
  await tester.ensureVisible(find.byKey(Key('option-$i')));
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(Key('option-$i')));
  await tester.pump();
}

/// A wrong choice that hasn't been tried yet.
int wrongChoice(Question q, [Set<int> skip = const {}]) =>
    [for (var i = 0; i < q.options.length; i++) i].firstWhere((i) => i != q.answerIndex && !skip.contains(i));

void main() {
  setUp(() => portalEnglish.value = false);

  testWidgets('a round started from the portal is saved on the phone', (tester) async {
    await tester.binding.setSurfaceSize(const Size(400, 900));
    SharedPreferences.setMockInitialValues({});
    final progress = await tester.runAsync(loadPracticeProgress) as Progress;
    final expected = QuestionMaker(Random(7)).session();
    await tester.pumpWidget(SafetyApp(requireAccount: false, 
        assistant: _assistant(), maker: QuestionMaker(Random(7)), progress: progress));

    // Portal home -> "Praticar agora" -> Começar: the page must use the
    // app's progress, not an empty one.
    await tester.tap(find.byKey(const Key('student-build')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('start-practice')));
    await tester.pumpAndSettle();
    await _playRound(tester, expected);

    expect(find.text('Você acertou 5 de 5.'), findsOneWidget);
    expect(progress.sessions, hasLength(1)); // the shared progress got it
    final saved = (await tester.runAsync(SharedPreferences.getInstance))!;
    expect(saved.getString('practice.progress.v1'), isNotNull); // and the phone
    // Back on the start page, the progress button now shows.
    await tester.tap(find.byKey(const Key('portal-back')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('see-progress')), findsOneWidget);
    Progress.onChanged = null;
  });

  testWidgets('pinned buttons stay above messages and the keyboard', (tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    final expected = QuestionMaker(Random(3)).session();
    await tester.pumpWidget(SafetyApp(requireAccount: false, assistant: _assistant(), maker: QuestionMaker(Random(3))));
    await tester.tap(find.byKey(const Key('student-build')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('start-practice')));
    await tester.pumpAndSettle();

    // A message (snack bar) shows above the "Conferir" button, not over it.
    await tester.tap(find.byTooltip('Marcar problema'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Está confusa'));
    await tester.pump(const Duration(milliseconds: 600));
    final snack = tester.getRect(find.byType(SnackBar));
    final check = tester.getRect(find.byKey(const Key('check')));
    expect(snack.bottom, lessThanOrEqualTo(check.top));

    // With a 300-pixel keyboard open, the button moves up above it.
    tester.view.viewInsets = const FakeViewPadding(bottom: 300 * 3);
    addTearDown(tester.view.resetViewInsets);
    await tester.pumpAndSettle();
    final lifted = tester.getRect(find.byKey(const Key('check')));
    expect(check.bottom, greaterThan(844 - 300)); // would be under the keyboard
    expect(lifted.bottom, lessThanOrEqualTo(844 - 300)); // now above it

    // Practice has no typing now, so close the keyboard and answer.
    tester.view.resetViewInsets();
    await tester.pumpAndSettle();
    await choose(tester, expected.first.answerIndex);
    await tester.tap(find.byKey(const Key('check')));
    await tester.pump();
    expect(find.textContaining('Certo!'), findsOneWidget);
  });
}
