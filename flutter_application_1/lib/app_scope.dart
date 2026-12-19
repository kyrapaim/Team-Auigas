// What the whole app shares: the practice progress, the voice service, the
// safety assistant and (in tests) a seeded question maker. The portal reads
// it to open the ENEM practice and the safety chat.
import 'package:material_ui/material_ui.dart';

import 'assistant.dart';
import 'practice.dart';
import 'voice.dart';

class AppScope extends InheritedWidget {
  const AppScope({
    super.key,
    required this.progress,
    required super.child,
    this.assistant,
    this.voice,
    this.maker,
  });

  final Progress progress;
  final SafetyAssistant? assistant;
  final VoiceService? voice;
  final QuestionMaker? maker;

  /// Screens shown on their own (as in some tests) get an empty progress.
  static AppScope of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AppScope>() ?? _fallback;

  static final _fallback = AppScope(progress: Progress(), child: const SizedBox());

  @override
  bool updateShouldNotify(AppScope old) =>
      old.progress != progress || old.assistant != assistant || old.voice != voice;
}
