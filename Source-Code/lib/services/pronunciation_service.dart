import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_tts/flutter_tts.dart';

/// Singleton service that provides English audio pronunciation via TTS
/// on Android and Web, degrading gracefully in tests or unsupported hosts.
class PronunciationService extends ChangeNotifier {
  PronunciationService._();

  static final PronunciationService instance = PronunciationService._();

  FlutterTts? _tts;
  bool _initialized = false;
  bool _isSpeaking = false;
  String? _lastSpokenText;

  bool get isSpeaking => _isSpeaking;
  String? get lastSpokenText => _lastSpokenText;

  Future<void> _ensureInitialized() async {
    if (_initialized) return;
    _initialized = true;
    try {
      final tts = FlutterTts();
      await tts.setLanguage('en-US');
      await tts.setPitch(1.0);
      await tts.setSpeechRate(0.46);
      tts.setStartHandler(() {
        _isSpeaking = true;
        notifyListeners();
      });
      tts.setCompletionHandler(() {
        _isSpeaking = false;
        notifyListeners();
      });
      tts.setCancelHandler(() {
        _isSpeaking = false;
        notifyListeners();
      });
      tts.setErrorHandler((_) {
        _isSpeaking = false;
        notifyListeners();
      });
      _tts = tts;
    } on MissingPluginException {
      _tts = null;
    } on PlatformException {
      _tts = null;
    } catch (_) {
      _tts = null;
    }
  }

  /// Speaks [text] aloud at normal or slow learning speed.
  Future<void> speak(String text, {bool slow = false}) async {
    final cleaned = text.trim();
    if (cleaned.isEmpty) return;

    _lastSpokenText = cleaned;
    _isSpeaking = true;
    notifyListeners();

    await _ensureInitialized();
    final tts = _tts;
    if (tts == null) {
      // Test / unsupported environment fallback: briefly reflect active state.
      await Future<void>.delayed(const Duration(milliseconds: 220));
      _isSpeaking = false;
      notifyListeners();
      return;
    }

    try {
      await tts.stop();
      await tts.setSpeechRate(slow ? 0.34 : 0.46);
      await tts.speak(cleaned);
    } on MissingPluginException {
      _isSpeaking = false;
      notifyListeners();
    } on PlatformException {
      _isSpeaking = false;
      notifyListeners();
    } catch (_) {
      _isSpeaking = false;
      notifyListeners();
    }
  }

  /// Replays the given [text] (or the last spoken word if omitted).
  Future<void> replay([String? text]) async {
    final target = (text != null && text.trim().isNotEmpty) ? text : _lastSpokenText;
    if (target == null || target.trim().isEmpty) return;
    await speak(target, slow: true);
  }

  /// Stops any currently playing pronunciation audio.
  Future<void> stop() async {
    _isSpeaking = false;
    notifyListeners();
    try {
      await _tts?.stop();
    } catch (_) {
      // Ignore cleanup errors on unsupported platforms.
    }
  }
}
