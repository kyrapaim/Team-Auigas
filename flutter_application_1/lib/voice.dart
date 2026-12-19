import 'package:flutter_tts/flutter_tts.dart';
import 'package:speech_to_text/speech_to_text.dart';

/// Optional voice layer: speech-to-text for questions, text-to-speech for
/// answers, both in Brazilian Portuguese. Everything is created lazily and
/// every call fails soft, so the text chat always works without a microphone.
class VoiceService {
  final SpeechToText _stt = SpeechToText();
  final FlutterTts _tts = FlutterTts();
  bool _sttReady = false;
  bool _ttsReady = false;

  /// Set once the person agrees to the microphone notice, for this run only.
  bool consented = false;

  bool get listening => _stt.isListening;

  Future<bool> _initStt() async {
    if (_sttReady) return true;
    try {
      _sttReady = await _stt.initialize();
    } catch (_) {
      _sttReady = false;
    }
    return _sttReady;
  }

  /// Starts listening. Calls [onText] with partial and final text.
  /// Returns false if speech recognition is unavailable or not allowed.
  Future<bool> listen(void Function(String text, bool isFinal) onText) async {
    if (!await _initStt()) return false;
    var localeId = 'pt_BR';
    try {
      final locales = await _stt.locales();
      final pt = locales.where((l) => l.localeId.replaceAll('-', '_') == 'pt_BR');
      if (pt.isNotEmpty) localeId = pt.first.localeId;
    } catch (_) {}
    await _stt.listen(
      listenOptions: SpeechListenOptions(
        partialResults: true,
        localeId: localeId,
        pauseFor: const Duration(seconds: 3),
      ),
      onResult: (r) => onText(r.recognizedWords, r.finalResult),
    );
    return true;
  }

  Future<void> stopListening() async {
    if (_sttReady) await _stt.stop();
  }

  String? _ttsLanguage;

  /// Reads [text] aloud in Brazilian Portuguese, or in English when the app
  /// is in English. Uses the phone's own voice.
  Future<void> speak(String text, {bool english = false}) async {
    try {
      final language = english ? 'en-US' : 'pt-BR';
      if (!_ttsReady) {
        await _tts.setSpeechRate(0.45);
        _ttsReady = true;
      }
      if (_ttsLanguage != language) {
        await _tts.setLanguage(language);
        _ttsLanguage = language;
      }
      await _tts.stop();
      await _tts.speak(text);
    } catch (_) {}
  }

  Future<void> stopSpeaking() async {
    try {
      await _tts.stop();
    } catch (_) {}
  }
}
