// lib/services/voice_service.dart
// Voice input + TTS output for ai_saathi_screen.dart

import 'package:speech_to_text/speech_to_text.dart';
import 'package:flutter_tts/flutter_tts.dart';

class VoiceService {
  static final SpeechToText _stt = SpeechToText();
  static final FlutterTts _tts = FlutterTts();
  static bool _ready = false;
  static List<dynamic>? _voices;
  static List<dynamic>? _languages;

  static Future<bool> init() async {
    _ready = await _stt.initialize(
      onError: (e) => print('STT error: $e'),
    );
    await _tts.setSpeechRate(0.65);
    await _tts.setVolume(1.0);
    try {
      _voices = await _tts.getVoices;
    } catch (_) {
      _voices = null;
    }
    try {
      _languages = await _tts.getLanguages;
    } catch (_) {
      _languages = null;
    }
    return _ready;
  }

  // ── Listen (call when mic button tapped) ─────────────────────
  static Future<void> listen({
    required Function(String text) onResult,
    String locale = 'mr-IN', // Marathi/Konkani
  }) async {
    if (!_ready) await init();
    await _stt.listen(
      onResult: (r) { if (r.finalResult) onResult(r.recognizedWords); },
      localeId: locale,
      listenFor: const Duration(seconds: 15),
      pauseFor: const Duration(seconds: 3),
      partialResults: false,
      cancelOnError: true,
    );
  }

  static Future<void> stop() => _stt.stop();
  static bool get isListening => _stt.isListening;

  // ── Speak (call after getting AI response) ───────────────────
  static Future<void> speak(String text, {String language = 'konkani'}) async {
    if (!_ready) await init();

    // Konkani TTS is often not available as a dedicated locale.
    // For a "local Goan farmer" sound, we must avoid English voices even if
    // the text is Roman. So for Konkani we prefer an Indian voice (mr-IN) and
    // fall back to hi-IN.
    final hasDevanagari = RegExp(r'[\u0900-\u097F]').hasMatch(text);

    String desired;
    if (language == 'hindi') {
      desired = 'hi-IN';
    } else if (language == 'english') {
      desired = 'en-IN';
    } else {
      desired = hasDevanagari ? 'mr-IN' : 'mr-IN';
    }

    // Only set a language that exists on the platform.
    final langs = _languages?.map((e) => e.toString()).toSet() ?? <String>{};
    if (langs.isNotEmpty && !langs.contains(desired)) {
      if (desired == 'mr-IN' && langs.contains('hi-IN')) {
        desired = 'hi-IN';
      } else if (desired == 'hi-IN' && langs.contains('mr-IN')) {
        desired = 'mr-IN';
      } else if (desired == 'mr-IN' && langs.contains('en-IN')) {
        desired = 'en-IN';
      }
    }
    await _tts.setLanguage(desired);

    // Prefer an Indian voice variant when available.
    if (_voices != null) {
      try {
        final target = desired.toLowerCase();
        final targetLang = target.split('-').first;

        String localeOf(dynamic v) {
          if (v is Map) {
            return (v['locale'] ?? v['language'] ?? '').toString();
          }
          return '';
        }

        bool isGoodMatch(String loc) {
          final l = loc.toLowerCase();
          if (l == target) return true;
          if (l.startsWith('$targetLang-')) return true;
          if (l == targetLang) return true;
          return false;
        }

        dynamic? preferred;
        for (final v in _voices!.cast<dynamic>()) {
          final loc = localeOf(v);
          if (loc.isEmpty) continue;
          if (isGoodMatch(loc)) {
            preferred = v;
            break;
          }
        }

        preferred ??= _voices!.cast<dynamic>().firstWhere(
              (v) {
                final loc = localeOf(v);
                return loc.toLowerCase().contains(targetLang);
              },
              orElse: () => null,
            );

        if (preferred != null) {
          await _tts.setVoice(preferred);
        }
      } catch (_) {
        // ignore if we can't pick a specific voice
      }
    }

    await _tts.speak(text);
  }

  static Future<void> stopSpeaking() => _tts.stop();
}
