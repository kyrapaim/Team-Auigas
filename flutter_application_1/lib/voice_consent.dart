import 'package:material_ui/material_ui.dart';

import 'voice.dart';

/// Shows the microphone privacy notice once per run. Returns true if the
/// person agreed (now or earlier).
Future<bool> confirmVoice(BuildContext context, VoiceService voice) async {
  if (voice.consented) return true;
  final agreed = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('Usar o microfone?'),
      content: const Text(
        'Para entender sua voz, o navegador ou o celular pode enviar o '
        'áudio para o serviço de voz dele (por exemplo, o Google). Este '
        'app não guarda o áudio. Se preferir, digite. '
        'Crianças: peçam ajuda a um adulto.',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('Prefiro digitar'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, true),
          child: const Text('Continuar'),
        ),
      ],
    ),
  );
  if (agreed == true) voice.consented = true;
  return agreed == true;
}
