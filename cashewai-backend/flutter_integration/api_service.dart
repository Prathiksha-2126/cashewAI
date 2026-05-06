// lib/services/api_service.dart
// 
// Drop this file into your Flutter project at lib/services/api_service.dart
// This handles all communication between the Flutter app and CashewAI backend.
//
// Add to pubspec.yaml:
//   http: ^1.2.0
//   shared_preferences: ^2.2.2

import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class ApiService {
  // ── Change this to your backend URL ───────────────────────────────
  // Local dev:    http://10.0.2.2:8000   (Android emulator → localhost)
  // Local dev:    http://YOUR_IP:8000    (physical device on same WiFi)
  // ngrok:        https://xxxx.ngrok.io
  // Cloud Run:    https://cashewai-xxxxx.run.app
  static const String baseUrl = 'http://10.0.2.2:8000';

  static const Duration _timeout = Duration(seconds: 30);

  // ── Disease Detection ────────────────────────────────────────────
  static Future<Map<String, dynamic>> diagnoseCrop({
    required File imageFile,
    String language = 'english',
  }) async {
    try {
      final uri = Uri.parse('$baseUrl/diagnose');
      final request = http.MultipartRequest('POST', uri);

      request.fields['language'] = language;
      request.files.add(
        await http.MultipartFile.fromPath('file', imageFile.path),
      );

      final streamedResponse = await request.send().timeout(_timeout);
      final response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 200) {
        final result = json.decode(response.body) as Map<String, dynamic>;
        // Cache the last result for offline use
        await _cacheResponse('last_diagnosis', response.body);
        return result;
      } else {
        return await _getCachedOrFallback('last_diagnosis', _fallbackDiagnosis);
      }
    } catch (e) {
      // Network error — return cached or fallback
      return await _getCachedOrFallback('last_diagnosis', _fallbackDiagnosis);
    }
  }

  // ── Pest Alert ───────────────────────────────────────────────────
  static Future<Map<String, dynamic>> getPestAlert({
    String? region,
    double? lat,
    double? lon,
  }) async {
    try {
      final params = <String, String>{};
      if (region != null) params['region'] = region;
      if (lat != null) params['lat'] = lat.toString();
      if (lon != null) params['lon'] = lon.toString();

      final uri = Uri.parse('$baseUrl/pest-alert').replace(queryParameters: params);
      final response = await http.get(uri).timeout(_timeout);

      if (response.statusCode == 200) {
        final result = json.decode(response.body) as Map<String, dynamic>;
        await _cacheResponse('last_pest_alert', response.body);
        return result;
      } else {
        return await _getCachedOrFallback('last_pest_alert', _fallbackPestAlert);
      }
    } catch (e) {
      return await _getCachedOrFallback('last_pest_alert', _fallbackPestAlert);
    }
  }

  // ── AI Chat ──────────────────────────────────────────────────────
  static Future<Map<String, dynamic>> sendChatMessage({
    required String message,
    String language = 'auto',
    List<Map<String, String>> conversationHistory = const [],
  }) async {
    try {
      final uri = Uri.parse('$baseUrl/chat');
      final response = await http
          .post(
            uri,
            headers: {'Content-Type': 'application/json'},
            body: json.encode({
              'message': message,
              'language': language,
              'conversation_history': conversationHistory,
            }),
          )
          .timeout(_timeout);

      if (response.statusCode == 200) {
        return json.decode(response.body) as Map<String, dynamic>;
      } else {
        return _fallbackChatResponse(message);
      }
    } catch (e) {
      return _fallbackChatResponse(message);
    }
  }

  // ── Health Check ─────────────────────────────────────────────────
  static Future<bool> isBackendReachable() async {
    try {
      final uri = Uri.parse('$baseUrl/health');
      final response = await http.get(uri).timeout(const Duration(seconds: 5));
      return response.statusCode == 200;
    } catch (_) {
      return false;
    }
  }

  // ── Cache helpers ────────────────────────────────────────────────
  static Future<void> _cacheResponse(String key, String value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(key, value);
    await prefs.setString('${key}_time', DateTime.now().toIso8601String());
  }

  static Future<Map<String, dynamic>> _getCachedOrFallback(
    String key,
    Map<String, dynamic> fallback,
  ) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final cached = prefs.getString(key);
      if (cached != null) {
        final result = json.decode(cached) as Map<String, dynamic>;
        result['mode'] = 'cached';
        return result;
      }
    } catch (_) {}
    return {...fallback, 'mode': 'offline_fallback'};
  }

  // ── Fallback data (shown when offline) ───────────────────────────
  static final Map<String, dynamic> _fallbackDiagnosis = {
    'healthy': false,
    'disease_name': 'Leaf Miner Infestation',
    'severity': 'MEDIUM',
    'confidence': 88.4,
    'symptoms_observed': 'Serpentine mines visible on leaf surface.',
    'treatment_steps': [
      'Remove and burn infested leaves.',
      'Spray neem oil (5ml/L of water).',
      'Apply fertiliser around tree roots.',
    ],
    'treatment_konkani': [
      'Rogoll panan kaadoni jaloni takoni.',
      'Neem tel (5ml/L) favarani.',
      'Jhaadasya mulank khata ghaaloni.',
    ],
    'urgency_days': 3,
    'powered_by': 'Offline fallback',
  };

  static final Map<String, dynamic> _fallbackPestAlert = {
    'region': 'Ponda',
    'overall_risk': 'HIGH',
    'weather': {'temperature': 31.5, 'humidity': 84, 'rainfall': 0.0},
    'active_risks': [
      {
        'pest': 'Powdery Mildew',
        'risk_level': 'HIGH',
        'recommended_action': 'Apply wettable sulphur spray immediately.',
      },
    ],
    'alert_message':
        'HIGH RISK in Ponda — Humidity 84%, Temp 31°C. Apply sulphur spray today.',
    'powered_by': 'Offline fallback',
  };

  static Map<String, dynamic> _fallbackChatResponse(String message) => {
        'response':
            'Maaf kara, connection naa. Punha try kara. (Sorry, no connection. Please try again.)',
        'language_detected': 'auto',
        'follow_up_suggestions': ['How to use fertiliser?', 'Harvest time?'],
        'mode': 'offline_fallback',
      };
}
