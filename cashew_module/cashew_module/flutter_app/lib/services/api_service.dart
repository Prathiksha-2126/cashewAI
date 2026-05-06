import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:flutter_tts/flutter_tts.dart';

class ApiService {
  // Replace with your local IP or deployed URL
  // Android Emulator: 10.0.2.2, iOS Simulator: localhost
  static const String baseUrl = 'http://10.0.2.2:8000';
  
  final FlutterTts flutterTts = FlutterTts();

  // ── Predict Disease ──────────────────────────────────────────
  Future<Map<String, dynamic>> predictDisease(File imageFile) async {
    try {
      var request = http.MultipartRequest('POST', Uri.parse('$baseUrl/predict-disease'));
      request.files.add(await http.MultipartFile.fromPath('file', imageFile.path));
      
      var response = await request.send();
      var responseData = await response.stream.bytesToString();
      
      if (response.statusCode == 200) {
        return json.decode(responseData);
      } else {
        throw Exception('Failed to predict: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  // ── Text-to-Speech ───────────────────────────────────────────
  Future<void> speak(String text, String languageCode) async {
    // languageCode: 'en-US' or 'hi-IN' (as fallback for Marathi if not native)
    await flutterTts.setLanguage(languageCode);
    await flutterTts.setPitch(1.0);
    await flutterTts.speak(text);
  }

  Future<void> stop() async {
    await flutterTts.stop();
  }
}
