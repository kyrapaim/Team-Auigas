// "Ouvir" / "Listen": reads a question and its answers aloud with the
// phone's own voice, for anyone who finds reading hard. Hidden when the app
// has no voice service (as in most tests).
import 'package:material_ui/material_ui.dart';

import '../app_scope.dart';
import 'ui.dart';

/// The text to read for a question and its choices: "Question. Option A: …".
String readOptions(BuildContext context, String question, List<String> options) => [
      question,
      for (var i = 0; i < options.length; i++)
        context.tr('Opção ${String.fromCharCode(65 + i)}: ${options[i]}',
            'Option ${String.fromCharCode(65 + i)}: ${options[i]}'),
    ].join('. ');

class ReadAloud extends StatelessWidget {
  const ReadAloud(this.text, {super.key, this.label});

  /// What is read, in the app's current language.
  final String text;

  /// Shown on the button; "Ouvir" / "Listen" by default.
  final String? label;

  @override
  Widget build(BuildContext context) {
    final voice = AppScope.of(context).voice;
    if (voice == null) return const SizedBox.shrink();
    final p = context.pal;
    final name = label ?? context.tr('Ouvir', 'Listen');
    return Align(
      alignment: Alignment.centerLeft,
      child: Tap(
        label: name,
        onTap: () => voice.speak(text, english: context.en),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
          decoration: BoxDecoration(
            color: p.card,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: p.ink, width: 2.5),
            boxShadow: [BoxShadow(color: p.ink, offset: const Offset(2, 2))],
          ),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Icon(Icons.volume_up_rounded, size: 17, color: p.text),
            const SizedBox(width: 5),
            Flexible(child: Text(name, style: ts(12, 15, xb, p.text))),
          ]),
        ),
      ),
    );
  }
}
