import 'dart:io';

import 'package:flutter_application_1/assistant.dart';
import 'package:flutter_application_1/main.dart';
import 'package:flutter_application_1/safety_data.dart';
import 'package:flutter_application_1/voice.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show Key, MaterialApp;

SafetyAssistant _assistant() => SafetyAssistant(
      SafetyData.fromJsonString(File('assets/ssp_perus.json').readAsStringSync()),
    );

void main() {
  test('robbery answer matches SSP figures (Jan-Oct 2026 vs 2025)', () {
    final a = _assistant().reply('Quantos roubos teve este ano?');
    expect(a, contains('835'));
    expect(a, contains('970'));
    expect(a, isNot(contains('%')));
    expect(a, contains('Fonte: SSP-SP'));
  });

  test('theft and assault figures', () {
    final t = _assistant().reply('E furtos?');
    expect(t, contains('1672'));
    expect(t, contains('2063'));
    final v = _assistant().reply('violência e agressão');
    expect(v, contains('722'));
    expect(v, contains('668'));
    expect(v, isNot(contains('%')));
  });

  test('parent safety question gives overview with limits and referrals', () {
    final a = _assistant().reply('Está seguro para meu filho ir à escola?');
    expect(a, contains('não dizem se uma rua'));
    expect(a, contains('190'));
    expect(a, contains('Fonte: SSP-SP'));
  });

  test('emergency and distress refer to real services', () {
    final e = _assistant().reply('O que eu faço em uma emergência?');
    expect(e, allOf(contains('190'), contains('192'), contains('188')));
    final d = _assistant().reply('não aguento mais');
    expect(d, contains('188'));
  });

  test('ordinary phrases do not trigger emergency or crime answers', () {
    final h = _assistant().reply('Me ajuda a entender fração');
    expect(h, isNot(contains('Se há perigo agora')));
    expect(h, isNot(contains('registrou')));
    final m = _assistant().reply('Meu filho gosta de matar aula');
    expect(m, isNot(contains('homicídio')));
    final w = _assistant().reply('O que fazer para abrir um MEI?');
    expect(w, isNot(contains('Se há perigo agora')));
  });

  test('answers show counts, a data caveat, and no percentages', () {
    final a = _assistant().reply('Como está a segurança?');
    expect(a, contains('podem ser menores que a realidade'));
    expect(a, isNot(contains('%')));
  });

  test('unknown question does not invent data', () {
    final a = _assistant().reply('qual a previsão do tempo?');
    expect(a, isNot(contains('registrou')));
    expect(a, contains('190'));
  });

  testWidgets('student home has no Perus safety card', (tester) async {
    await tester.pumpWidget(SafetyApp(requireAccount: false, assistant: _assistant()));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('student-safety')), findsNothing);
    expect(find.text('Segurança em Perus'), findsNothing);
  });

  testWidgets('chat shows emergency banner and answers a tap', (tester) async {
    await tester.pumpWidget(MaterialApp(home: ChatScreen(assistant: _assistant())));
    await tester.pumpAndSettle();
    expect(find.textContaining('190'), findsWidgets);
    await tester.tap(find.text('Quantos roubos teve este ano?'));
    await tester.pump();
    expect(find.textContaining('835'), findsOneWidget);
  });

  testWidgets('voice controls appear and the mic fails soft', (tester) async {
    await tester.pumpWidget(
      MaterialApp(home: ChatScreen(assistant: _assistant(), voice: VoiceService())),
    );
    await tester.pumpAndSettle();
    expect(find.byTooltip('Falar'), findsOneWidget);
    await tester.tap(find.byTooltip('Falar'));
    await tester.pumpAndSettle();
    expect(find.textContaining('serviço de voz'), findsOneWidget);
    await tester.tap(find.text('Continuar'));
    await tester.runAsync(() async {
      await Future<void>.delayed(const Duration(milliseconds: 500));
    });
    await tester.pump();
    // No microphone in tests: the app shows a message, does not crash.
    expect(find.textContaining('microfone'), findsWidgets);
  });
}
