import 'package:flutter/services.dart' show rootBundle;
import 'package:material_ui/material_ui.dart';

import 'app_scope.dart';
import 'assistant.dart';
import 'practice.dart';
import 'portal/account.dart';
import 'portal/store.dart';
import 'portal/student.dart';
import 'portal/ui.dart';
import 'practice_screen.dart';
import 'safety_data.dart';
import 'voice.dart';
import 'voice_consent.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await loadPortalState(); // study plan and portal data saved on this device
  final progress = await loadPracticeProgress(); // ENEM practice, this device only
  followLearner(progress); // on a parent's phone, each child keeps their own work
  final data = SafetyData.fromJsonString(
    await rootBundle.loadString('assets/ssp_perus.json'),
  );
  runApp(SafetyApp(
      assistant: SafetyAssistant(data), voice: VoiceService(), progress: progress));
}

class SafetyApp extends StatelessWidget {
  SafetyApp(
      {super.key,
      required this.assistant,
      this.voice,
      this.maker,
      this.requireAccount = true,
      Progress? progress})
      : progress = progress ?? Progress();

  final SafetyAssistant assistant;

  /// Null disables voice (used in tests).
  final VoiceService? voice;

  /// Seeded in tests so questions are predictable.
  final QuestionMaker? maker;

  /// Opens on sign-up or sign-in first. Tests that skip it pass false.
  final bool requireAccount;

  /// Practice progress, loaded from this device at startup.
  final Progress progress;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Augustos',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
        useMaterial3: true,
      ),
      // Above the navigator, so every page can reach progress and voice.
      builder: (context, child) => AppScope(
        progress: progress,
        assistant: assistant,
        voice: voice,
        maker: maker,
        child: ValueListenableBuilder<bool>(
          valueListenable: portalEnglish,
          builder: (context, en, _) => Captions(english: en, child: child!),
        ),
      ),
      // Sign-up on first open, sign-in after; then the student or parent home.
      home: PortalScope(child: requireAccount ? const AccountGate() : const StudentHome()),
    );
  }
}

class _Message {
  _Message(this.text, {required this.fromUser});
  final String text;
  final bool fromUser;
}

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key, required this.assistant, this.voice});

  final SafetyAssistant assistant;
  final VoiceService? voice;

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  static const _suggestions = [
    'Como está a segurança em Perus?',
    'Quantos roubos teve este ano?',
    'O que eu faço em uma emergência?',
  ];

  final _controller = TextEditingController();
  final _scroll = ScrollController();
  final _messages = <_Message>[
    _Message(
      'Oi! Eu mostro dados oficiais de segurança de Perus (SSP-SP), em '
      'linguagem simples. Não substituo a polícia, o SAMU nem a escola. '
      'Pergunte ou toque em uma sugestão.',
      fromUser: false,
    ),
  ];

  bool _listening = false;

  Future<void> _toggleMic() async {
    final voice = widget.voice;
    if (voice == null) return;
    if (_listening) {
      await voice.stopListening();
      setState(() => _listening = false);
      return;
    }
    if (!await confirmVoice(context, voice) || !mounted) return;
    await voice.stopSpeaking();
    final ok = await voice.listen((text, isFinal) {
      if (!mounted) return;
      _controller.text = text;
      if (isFinal) {
        setState(() => _listening = false);
        _send(text);
      }
    });
    if (!mounted) return;
    if (ok) {
      setState(() => _listening = true);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Não consegui usar o microfone. Você pode digitar a pergunta.',
          ),
        ),
      );
    }
  }

  void _send(String text) {
    final question = text.trim();
    if (question.isEmpty) return;
    setState(() {
      _messages.add(_Message(question, fromUser: true));
      _messages.add(
        _Message(widget.assistant.reply(question), fromUser: false),
      );
    });
    _controller.clear();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) {
        _scroll.animateTo(
          _scroll.position.maxScrollExtent,
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return FavelaBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(title: const Text('Segurança em Perus')),
        body: Column(
          children: [
            Container(
              width: double.infinity,
              color: scheme.errorContainer,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              child: Text(
                SafetyAssistant.emergencyLine,
                style: TextStyle(color: scheme.onErrorContainer),
              ),
            ),
            Expanded(
              child: ListView.builder(
                controller: _scroll,
                padding: const EdgeInsets.all(12),
                itemCount: _messages.length,
                itemBuilder: (context, i) {
                  final m = _messages[i];
                  return Align(
                    alignment:
                        m.fromUser ? Alignment.centerRight : Alignment.centerLeft,
                    child: Container(
                      constraints: const BoxConstraints(maxWidth: 520),
                      margin: const EdgeInsets.symmetric(vertical: 4),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: m.fromUser
                            ? scheme.primaryContainer
                            : scheme.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SelectableText(m.text),
                          if (!m.fromUser && widget.voice != null)
                            TextButton.icon(
                              onPressed: () => widget.voice!.speak(m.text),
                              icon: const Icon(Icons.volume_up),
                              label: const Text('Ouvir'),
                            ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Wrap(
                spacing: 8,
                children: [
                  for (final s in _suggestions)
                    ActionChip(
                        backgroundColor: scheme.surface,
                        label: Text(s),
                        onPressed: () => _send(s)),
                ],
              ),
            ),
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(8),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _controller,
                        onSubmitted: _send,
                        decoration: const InputDecoration(
                          hintText: 'Escreva sua pergunta',
                          border: OutlineInputBorder(),
                          filled: true,
                        ),
                      ),
                    ),
                    if (widget.voice != null) ...[
                      const SizedBox(width: 8),
                      IconButton.filledTonal(
                        tooltip: _listening ? 'Parar' : 'Falar',
                        icon: Icon(_listening ? Icons.stop : Icons.mic),
                        onPressed: _toggleMic,
                      ),
                    ],
                    const SizedBox(width: 8),
                    IconButton.filled(
                      tooltip: 'Enviar',
                      icon: const Icon(Icons.send),
                      onPressed: () => _send(_controller.text),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
