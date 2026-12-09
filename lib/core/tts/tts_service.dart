import 'package:flutter_tts/flutter_tts.dart';

import '../utils/logger.dart';

/// Phát âm tiếng Anh bằng giọng đọc có sẵn trên máy (miễn phí, chạy offline).
class TtsService {
  TtsService([FlutterTts? tts]) : _tts = tts ?? FlutterTts();

  final FlutterTts _tts;
  Future<void>? _init;

  Future<void> _ensureInitialized() => _init ??= _configure();

  Future<void> _configure() async {
    await _tts.setLanguage('en-US');
    await _tts.setSpeechRate(0.45);
    await _tts.setPitch(1);
    await _tts.awaitSpeakCompletion(true);
  }

  Future<void> speak(String text, {bool slow = false}) async {
    if (text.trim().isEmpty) return;
    try {
      await _ensureInitialized();
      await _tts.stop();
      await _tts.setSpeechRate(slow ? 0.3 : 0.45);
      await _tts.speak(text);
    } catch (e) {
      // Máy không có engine TTS: bỏ qua, không làm hỏng luồng học.
      AppLogger.d('TTS failed: $e', tag: 'TTS');
    }
  }

  Future<void> stop() => _tts.stop();
}
