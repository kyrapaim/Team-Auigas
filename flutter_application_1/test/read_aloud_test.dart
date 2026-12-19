// Every question and its answers can be read aloud, in the app's language.
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:flutter_application_1/app_scope.dart';
import 'package:flutter_application_1/practice.dart';
import 'package:flutter_application_1/practice_screen.dart';
import 'package:flutter_application_1/portal/checkins.dart';
import 'package:flutter_application_1/portal/questions.dart';
import 'package:flutter_application_1/portal/student.dart';
import 'package:flutter_application_1/portal/ui.dart';
import 'package:flutter_application_1/voice.dart';

/// Records what would be spoken instead of using the phone's voice.
class FakeVoice extends VoiceService {
  final said = <(String, bool)>[];

  @override
  Future<void> speak(String text, {bool english = false}) async => said.add((text, english));

  @override
  Future<void> stopSpeaking() async {}
}

Widget app(Widget page, VoiceService voice) => MaterialApp(
    builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(disableAnimations: true), child: child!),
    home: AppScope(progress: Progress(), voice: voice, child: PortalScope(child: page)));

Future<void> phone(WidgetTester tester) async {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

Future<void> tapKey(WidgetTester tester, String key) async {
  // A read-aloud button is left-aligned in a full-width row: tap its icon.
  final f = key.startsWith('read-')
      ? find.descendant(of: find.byKey(Key(key)), matching: find.byIcon(Icons.volume_up_rounded))
      : find.byKey(Key(key));
  await tester.ensureVisible(f);
  await tester.pumpAndSettle();
  await tester.tap(f);
  await tester.pumpAndSettle();
}

void main() {
  setUp(() => portalEnglish.value = false);

  testWidgets('check-in: the question and every choice are read', (tester) async {
    await phone(tester);
    final voice = FakeVoice();
    final item = diagnosticFor(7).first;
    await tester.pumpWidget(app(const CheckinQuestion(grade: 7), voice));
    await tester.pumpAndSettle();
    await tapKey(tester, 'read-question');
    final (text, english) = voice.said.single;
    expect(english, isFalse);
    expect(text, startsWith(item.askPt));
    for (final o in item.options) {
      expect(text, contains(o));
    }
    expect(text, contains('Opção A'));
  });

  testWidgets('multiple choice: question, choices, then the answer', (tester) async {
    await phone(tester);
    final voice = FakeVoice();
    final q = discountQuestion(0);
    await tester.pumpWidget(app(
        PracticeQuestionScreen(
            questions: [q], titlePt: 'T', titleEn: 'T', subtitlePt: 'S', subtitleEn: 'S'),
        voice));
    await tester.pumpAndSettle();
    await tapKey(tester, 'read-question');
    expect(voice.said.last.$1, contains(q.options[q.answer]));

    await tapKey(tester, 'choice-${q.answer}');
    await tapKey(tester, 'question-check');
    await tapKey(tester, 'read-answer');
    expect(voice.said.last.$1, startsWith('Isso!'));
  });

  testWidgets('ENEM practice reads in English when the app is in English', (tester) async {
    await phone(tester);
    portalEnglish.value = true;
    final voice = FakeVoice();
    final q = QuestionMaker(Random(3)).make(Skill.discount);
    await tester.pumpWidget(app(PracticeSession(progress: Progress(), questions: [q], voice: voice), voice));
    await tester.pumpAndSettle();
    await tapKey(tester, 'read-question');
    final (said, english) = voice.said.single;
    expect(english, isTrue);
    expect(said, startsWith(q.en));
    for (final o in q.options) {
      expect(said, contains(q.label(o)));
    }

    await tapKey(tester, 'option-${q.answerIndex}');
    await tapKey(tester, 'check');
    await tapKey(tester, 'read-answer');
    expect(voice.said.last.$1, startsWith('Right!'));
    expect(voice.said.last.$2, isTrue);
  });

  testWidgets('no voice on the phone: no button', (tester) async {
    await phone(tester);
    await tester.pumpWidget(MaterialApp(home: PortalScope(child: const CheckinQuestion(grade: 7))));
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.volume_up_rounded), findsNothing);
  });
}
