// lib/services/voice_service.dart
//
// Handles voice input (Speech-to-Text) using the device mic.
// Uses Google's speech_to_text Flutter package — no API key needed
// as it uses the device's built-in speech recognition engine.
//
// Add to pubspec.yaml:
//   speech_to_text: ^6.6.0
//   flutter_tts: ^4.0.2    (for reading AI responses back)

import 'package:speech_to_text/speech_to_text.dart';
import 'package:speech_to_text/speech_recognition_result.dart';
import 'package:flutter_tts/flutter_tts.dart';

class VoiceService {
  static final SpeechToText _speech = SpeechToText();
  static final FlutterTts _tts = FlutterTts();
  static bool _speechAvailable = false;

  // ── Initialise ─────────────────────────────────────────────────
  static Future<bool> init() async {
    _speechAvailable = await _speech.initialize(
      onError: (error) => print('Speech error: $error'),
      onStatus: (status) => print('Speech status: $status'),
    );

    // Configure TTS for Indian languages
    await _tts.setLanguage('hi-IN');    // Hindi — fallback
    await _tts.setSpeechRate(0.8);      // Slightly slower for farmers
    await _tts.setVolume(1.0);
    await _tts.setPitch(1.0);

    return _speechAvailable;
  }

  // ── Start listening ────────────────────────────────────────────
  static Future<void> startListening({
    required Function(String text) onResult,
    String localeId = 'en-IN',    // 'en-IN', 'hi-IN', 'mr-IN'
  }) async {
    if (!_speechAvailable) {
      await init();
    }

    await _speech.listen(
      onResult: (SpeechRecognitionResult result) {
        if (result.finalResult) {
          onResult(result.recognizedWords);
        }
      },
      localeId: localeId,
      listenFor: const Duration(seconds: 15),
      pauseFor: const Duration(seconds: 3),
      partialResults: true,
      cancelOnError: true,
    );
  }

  // ── Stop listening ─────────────────────────────────────────────
  static Future<void> stopListening() async {
    await _speech.stop();
  }

  static bool get isListening => _speech.isListening;
  static bool get isAvailable => _speechAvailable;

  // ── Speak AI response ──────────────────────────────────────────
  // Call this after getting a response from /chat endpoint
  static Future<void> speak(String text, {String language = 'auto'}) async {
    // Set language for TTS based on detected language
    switch (language.toLowerCase()) {
      case 'konkani':
      case 'marathi':
        await _tts.setLanguage('mr-IN');
        break;
      case 'hindi':
        await _tts.setLanguage('hi-IN');
        break;
      default:
        await _tts.setLanguage('en-IN');
    }
    await _tts.speak(text);
  }

  static Future<void> stopSpeaking() async {
    await _tts.stop();
  }

  // ── Get available locales ──────────────────────────────────────
  static Future<List<LocaleName>> getAvailableLocales() async {
    if (!_speechAvailable) await init();
    return await _speech.locales();
  }
}

// ── Usage example ─────────────────────────────────────────────────
// 
// In your ChatScreen widget:
//
// bool _isListening = false;
// String _transcribedText = '';
//
// void _toggleListening() async {
//   if (_isListening) {
//     await VoiceService.stopListening();
//     setState(() => _isListening = false);
//   } else {
//     setState(() => _isListening = true);
//     await VoiceService.startListening(
//       localeId: 'mr-IN',   // Marathi/Konkani
//       onResult: (text) {
//         setState(() => _transcribedText = text);
//         if (text.isNotEmpty) {
//           _sendMessage(text);  // send to /chat endpoint
//         }
//       },
//     );
//   }
// }
//
// // After getting AI response:
// await VoiceService.speak(response['response'], language: 'konkani');
