// lib/services/api_service.dart
// Drop this file into cashew_ai/lib/services/api_service.dart
// This replaces the placeholder ai_advisor_service.dart logic with real API calls

import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ApiService {
  // ──────────────────────────────────────────────────────────────────
  // CHANGE THIS URL after running: python run.py in your backend folder
  //
  // If using Android EMULATOR:  http://10.0.2.2:8000
  // If using PHYSICAL DEVICE:   https://YOUR_NGROK_URL (from ngrok_url.txt)
  // ──────────────────────────────────────────────────────────────────

  
  static const String baseUrl = 'https://conrad-ruffed-maladroitly.ngrok-free.dev';

  static const Duration _timeout = Duration(seconds: 30);

  static const Map<String, String> _defaultHeaders = {
    'ngrok-skip-browser-warning': 'true',
  };

  // ─────────────────────────────────────────────────────────────────
  // 1. DISEASE DETECTION
  // Called from scan_crop_screen.dart after takePhoto() / pickFromGallery()
  // Returns: disease name, severity, confidence, treatment steps in Konkani
  // ── 1. DISEASE DETECTION (scan_crop_screen.dart calls this) ─
  static Future<DiagnosisResult> diagnoseCrop({
    File? imageFile,
    Uint8List? imageBytes,
    String? fileName,
    String language = 'konkani',
  }) async {
    try {
      final uri = Uri.parse('$baseUrl/diagnose');
      final request = http.MultipartRequest('POST', uri);
      request.headers.addAll(_defaultHeaders);
      request.fields['language'] = language;
      if (imageBytes != null) {
        final name = fileName ?? 'image.jpg';
        final lower = name.toLowerCase();
        final MediaType contentType;
        if (lower.endsWith('.png')) {
          contentType = MediaType('image', 'png');
        } else if (lower.endsWith('.webp')) {
          contentType = MediaType('image', 'webp');
        } else {
          contentType = MediaType('image', 'jpeg');
        }
        request.files.add(
          http.MultipartFile.fromBytes(
            'file',
            imageBytes,
            filename: name,
            contentType: contentType,
          ),
        );
      } else {
        if (imageFile == null) {
          return DiagnosisResult.fallback();
        }
        request.files.add(
          await http.MultipartFile.fromPath('file', imageFile.path),
        );
      }

      final streamed = await request.send().timeout(_timeout);
      final response = await http.Response.fromStream(streamed);

      if (response.statusCode == 200) {
        final data = json.decode(response.body) as Map<String, dynamic>;
        await _cache('last_diagnosis', response.body);
        return DiagnosisResult.fromJson(data);
      }
      final cached = await _getCachedDiagnosis();
      return cached ?? DiagnosisResult.fallback();
    } catch (_) {
      final cached = await _getCachedDiagnosis();
      return cached ?? DiagnosisResult.fallback();
    }
  }

  // ─────────────────────────────────────────────────────────────────
  // 2. PEST ALERT
  // Called from pest_alert_screen.dart
  // Returns: risk level, top threats, alert message, weather data
  // ─────────────────────────────────────────────────────────────────
  static Future<PestAlertResult> getPestAlert({
    String region = 'Ponda',
    double? lat,
    double? lon,
  }) async {
    try {
      final params = <String, String>{'region': region};
      if (lat != null) params['lat'] = lat.toString();
      if (lon != null) params['lon'] = lon.toString();

      final uri = Uri.parse('$baseUrl/pest-alert')
          .replace(queryParameters: params);
      final response = await http.get(uri, headers: _defaultHeaders).timeout(_timeout);

      if (response.statusCode == 200) {
        final data = json.decode(response.body) as Map<String, dynamic>;
        await _cache('last_pest_alert_$region', response.body);
        return PestAlertResult.fromJson(data);
      }
      print('getPestAlert non-200: ${response.statusCode} ${response.body}');
      final cached = await _getCachedAlert(region);
      return cached ?? PestAlertResult.fallback(region);
    } catch (e) {
      print('getPestAlert error: $e');
      final cached = await _getCachedAlert(region);
      return cached ?? PestAlertResult.fallback(region);
    }
  }

  // ─────────────────────────────────────────────────────────────────
  // 3. AI CHAT (replaces _generateMockResponse in ai_saathi_screen.dart)
  // Called when farmer sends a message
  // Returns: AI response in the detected language
  // ─────────────────────────────────────────────────────────────────
  static Future<ChatResult> sendMessage({
    required String message,
    String language = 'konkani',
    List<Map<String, String>> history = const [],
  }) async {
    try {
      final uri = Uri.parse('$baseUrl/chat');
      final response = await http
          .post(
            uri,
            headers: {
              ..._defaultHeaders,
              'Content-Type': 'application/json',
            },
            body: json.encode({
              'message': message,
              'language': language,
              'conversation_history': history,
            }),
          )
          .timeout(_timeout);

      if (response.statusCode == 200) {
        return ChatResult.fromJson(
            json.decode(response.body) as Map<String, dynamic>);
      }
      return ChatResult.fallback(language);
    } catch (_) {
      return ChatResult.fallback(language);
    }
  }

  // ─────────────────────────────────────────────────────────────────
  // Health check — use this to show connection status badge
  // ─────────────────────────────────────────────────────────────────
  static Future<bool> isReachable() async {
    try {
      final response = await http
          .get(Uri.parse('$baseUrl/health'), headers: _defaultHeaders)
          .timeout(const Duration(seconds: 5));
      return response.statusCode == 200;
    } catch (_) {
      return false;
    }
  }

  // ─────────────────────────────────────────────────────────────────
  // CACHE HELPERS
  // ─────────────────────────────────────────────────────────────────
  static Future<void> _cache(String key, String value) async {
    final p = await SharedPreferences.getInstance();
    await p.setString(key, value);
  }

  static Future<DiagnosisResult?> _getCachedDiagnosis() async {
    try {
      final p = await SharedPreferences.getInstance();
      final raw = p.getString('last_diagnosis');
      if (raw == null || raw.isEmpty) return null;
      final data = json.decode(raw) as Map<String, dynamic>;
      return DiagnosisResult.fromJson(data);
    } catch (_) {
      return null;
    }
  }

  static Future<PestAlertResult?> _getCachedAlert(String region) async {
    try {
      final p = await SharedPreferences.getInstance();
      final raw = p.getString('last_pest_alert_$region');
      if (raw == null || raw.isEmpty) return null;
      final data = json.decode(raw) as Map<String, dynamic>;
      return PestAlertResult.fromJson(data);
    } catch (_) {
      return null;
    }
  }
}

// =============================================================
// RESULT MODELS — used by screens to display data
// =============================================================

class DiagnosisResult {
  final bool healthy;
  final String diseaseName;
  final String severity;        // 'HIGH' | 'MEDIUM' | 'LOW' | 'NONE'
  final double confidence;      // 0-100
  final String symptomsObserved;
  final List<String> treatmentSteps;     // English
  final List<String> treatmentKonkani;   // Konkani/Marathi
  final String preventionTip;
  final int urgencyDays;
  final bool isOffline;

  const DiagnosisResult({
    required this.healthy,
    required this.diseaseName,
    required this.severity,
    required this.confidence,
    required this.symptomsObserved,
    required this.treatmentSteps,
    required this.treatmentKonkani,
    required this.preventionTip,
    required this.urgencyDays,
    this.isOffline = false,
  });

  factory DiagnosisResult.fromJson(Map<String, dynamic> j) => DiagnosisResult(
        healthy: j['healthy'] ?? false,
        diseaseName: j['disease_name'] ?? 'Unknown',
        severity: j['severity'] ?? 'UNKNOWN',
        confidence: (j['confidence'] ?? 0).toDouble(),
        symptomsObserved: j['symptoms_observed'] ?? '',
        treatmentSteps:
            List<String>.from(j['treatment_steps'] ?? []),
        treatmentKonkani:
            List<String>.from(j['treatment_konkani'] ?? []),
        preventionTip: j['prevention_tip'] ?? '',
        urgencyDays: j['urgency_days'] ?? 7,
        isOffline: (j['mode'] ?? '') == 'fallback',
      );

  factory DiagnosisResult.fallback() => const DiagnosisResult(
        healthy: false,
        diseaseName: 'Leaf Miner Infestation',
        severity: 'MEDIUM',
        confidence: 88.4,
        symptomsObserved:
            'Serpentine mines visible on cashew leaf surface.',
        treatmentSteps: [
          'Remove and burn infested leaves.',
          'Spray neem oil (5ml per litre of water).',
          'Apply fertiliser around tree roots.',
        ],
        treatmentKonkani: [
          'Rogoll panan kaadoni jaloni takoni.',
          'Neem tel (5ml/L) favarani.',
          'Jhaadasya mulank khata ghaaloni.',
        ],
        preventionTip:
            'Monitor new flushes during January–March.',
        urgencyDays: 3,
        isOffline: true,
      );

  bool get isHighSeverity => severity == 'HIGH';
  bool get isMediumSeverity => severity == 'MEDIUM';
}

class PestAlertResult {
  final String region;
  final String overallRisk;   // 'HIGH' | 'MEDIUM' | 'LOW' | 'SAFE'
  final double temperature;
  final double humidity;
  final double rainfall;
  final List<PestRisk> activeRisks;
  final String alertMessage;
  final int affectedMicrozones;
  final bool isOffline;

  const PestAlertResult({
    required this.region,
    required this.overallRisk,
    required this.temperature,
    required this.humidity,
    required this.rainfall,
    required this.activeRisks,
    required this.alertMessage,
    required this.affectedMicrozones,
    this.isOffline = false,
  });

  factory PestAlertResult.fromJson(Map<String, dynamic> j) {
    final w = j['weather'] as Map<String, dynamic>? ?? {};
    final risks = (j['active_risks'] as List? ?? [])
        .map((r) => PestRisk.fromJson(r as Map<String, dynamic>))
        .toList();
    return PestAlertResult(
      region: j['region'] ?? 'Ponda',
      overallRisk: j['overall_risk'] ?? 'SAFE',
      temperature: (w['temperature'] ?? 30).toDouble(),
      humidity: (w['humidity'] ?? 70).toDouble(),
      rainfall: (w['rainfall'] ?? 0).toDouble(),
      activeRisks: risks,
      alertMessage: j['alert_message'] ?? '',
      affectedMicrozones: j['affected_microzones'] ?? 0,
      isOffline: (j['mode'] ?? '') == 'fallback',
    );
  }

  factory PestAlertResult.fallback(String region) => PestAlertResult(
        region: region,
        overallRisk: 'HIGH',
        temperature: 31.5,
        humidity: 84,
        rainfall: 0,
        activeRisks: [
          const PestRisk(
            pest: 'Powdery Mildew',
            riskLevel: 'HIGH',
            action: 'Apply wettable sulphur spray immediately.',
            actionKonkani: 'Wettable sulphur (0.2%) favarani.',
          ),
        ],
        alertMessage:
            'HIGH RISK in $region — Humidity 84%, Temp 31°C. Apply sulphur spray today.',
        affectedMicrozones: 14,
        isOffline: true,
      );

  bool get isHighRisk => overallRisk == 'HIGH';
  bool get isSafe => overallRisk == 'SAFE';
}

class PestRisk {
  final String pest;
  final String riskLevel;
  final String action;
  final String actionKonkani;

  const PestRisk({
    required this.pest,
    required this.riskLevel,
    required this.action,
    required this.actionKonkani,
  });

  factory PestRisk.fromJson(Map<String, dynamic> j) => PestRisk(
        pest: j['pest'] ?? '',
        riskLevel: j['risk_level'] ?? 'LOW',
        action: j['recommended_action'] ?? '',
        actionKonkani: j['recommended_action_konkani'] ?? '',
      );
}

class ChatResult {
  final String response;
  final String languageDetected;
  final List<String> suggestions;
  final bool isOffline;

  const ChatResult({
    required this.response,
    required this.languageDetected,
    required this.suggestions,
    this.isOffline = false,
  });

  factory ChatResult.fromJson(Map<String, dynamic> j) => ChatResult(
        response: j['response'] ?? '',
        languageDetected: j['language_detected'] ?? 'auto',
        suggestions:
            List<String>.from(j['follow_up_suggestions'] ?? []),
        isOffline: (j['mode'] ?? '') == 'offline_fallback',
      );

  factory ChatResult.fallback(String language) {
    if (language == 'konkani') {
      return const ChatResult(
        response:
            'Maaf kara, connection naa. Punha try kara. (Sorry, no connection. Please try again.)',
        languageDetected: 'konkani',
        suggestions: [
          'Harvest time?',
          'Best fertilizer',
          'Prevent powdery mildew'
        ],
        isOffline: true,
      );
    }
    return const ChatResult(
      response:
          'Sorry, could not connect. Please check your internet and try again.',
      languageDetected: 'english',
      suggestions: [
        'Harvest time?',
        'Best fertilizer',
        'Prevent powdery mildew'
      ],
      isOffline: true,
    );
  }
}
