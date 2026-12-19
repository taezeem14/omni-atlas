import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';

/// Thin, resilient wrapper around offline Android Text-to-Speech.
class TtsService {
  TtsService() : _tts = FlutterTts();

  final FlutterTts _tts;
  bool _initialized = false;
  VoidCallback? _onFinished;

  Future<void> _ensureInitialized() async {
    if (_initialized) return;
    try {
      await _tts.setLanguage('en-US');
      await _tts.setSpeechRate(0.48);
      await _tts.setVolume(1.0);
      await _tts.setPitch(1.0);
      _tts.setCompletionHandler(() => _onFinished?.call());
      _tts.setCancelHandler(() => _onFinished?.call());
      _tts.setErrorHandler((_) => _onFinished?.call());
    } catch (_) {
      // Gracefully tolerate platforms without TTS engine (e.g., widget tests).
    } finally {
      _initialized = true;
    }
  }

  Future<void> speak(String text, {VoidCallback? onFinished}) async {
    await _ensureInitialized();
    _onFinished = onFinished;
    try {
      await _tts.stop();
      await _tts.speak(text);
    } catch (_) {
      onFinished?.call();
    }
  }

  Future<void> stop() async {
    try {
      await _tts.stop();
    } catch (_) {
      // Ignore stop failures on unsupported test hosts.
    } finally {
      _onFinished = null;
    }
  }

  void dispose() {
    _tts.stop();
    _onFinished = null;
  }
}
