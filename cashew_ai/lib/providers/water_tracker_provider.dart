import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/water_model.dart';

class WaterTrackerProvider extends ChangeNotifier {
  List<WaterLog> _logs = [];
  FarmProfile? _farmProfile;
  WaterRecommendation? _lastRecommendation;
  LiveWeatherSnapshot? _lastWeather;
  DateTime? _lastLiveFetch;

  List<WaterLog> get logs => _logs;
  FarmProfile? get farmProfile => _farmProfile;
  WaterRecommendation? get lastRecommendation => _lastRecommendation;
  LiveWeatherSnapshot? get lastWeather => _lastWeather;
  DateTime? get lastLiveFetch => _lastLiveFetch;

  static const String _kProfileKey = 'water_tracker_profile_v1';
  static const String _kLogsKey = 'water_tracker_logs_v1';

  static const Map<String, List<double>> _goaTalukaCoords = {
    'Ponda': [15.4037, 74.0147],
    'Panaji': [15.4989, 73.8278],
    'Mapusa': [15.5937, 73.8093],
    'Margao': [15.2832, 73.9862],
    'Bicholim': [15.5967, 73.9536],
    'Quepem': [15.2127, 74.0769],
    'Canacona': [15.0131, 74.0668],
    'Verna': [15.3787, 73.9539],
    'Pernem': [15.7241, 73.7958],
    'Sanguem': [15.2280, 74.1493],
  };

  WaterTrackerProvider() {
    _loadFromPrefs();
  }

  Future<void> _loadFromPrefs() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final profileRaw = prefs.getString(_kProfileKey);
      if (profileRaw != null && profileRaw.isNotEmpty) {
        final j = json.decode(profileRaw) as Map<String, dynamic>;
        _farmProfile = FarmProfile.fromJson(j);
      }

      final logsRaw = prefs.getString(_kLogsKey);
      if (logsRaw != null && logsRaw.isNotEmpty) {
        final arr = json.decode(logsRaw) as List<dynamic>;
        _logs = arr
            .map((e) => WaterLog.fromJson(e as Map<String, dynamic>))
            .toList();
        _logs.sort((a, b) => b.date.compareTo(a.date));
      }

      notifyListeners();
    } catch (_) {
      notifyListeners();
    }
  }

  Future<void> _saveProfile() async {
    final profile = _farmProfile;
    if (profile == null) return;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kProfileKey, json.encode(profile.toJson()));
  }

  Future<void> _saveLogs() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = json.encode(_logs.map((e) => e.toJson()).toList());
    await prefs.setString(_kLogsKey, raw);
  }

  void setFarmProfile(FarmProfile profile) {
    _farmProfile = profile;
    _saveProfile();
    notifyListeners();
  }

  Future<void> setFarmProfileAsync(FarmProfile profile) async {
    _farmProfile = profile;
    await _saveProfile();
    notifyListeners();
  }

  List<WaterLog> get last7Logs {
    final byDay = <String, WaterLog>{};
    for (final l in _logs) {
      final k = '${l.date.year}-${l.date.month}-${l.date.day}';
      byDay.putIfAbsent(k, () => l);
      if (byDay.length >= 7) break;
    }
    final list = byDay.values.toList();
    list.sort((a, b) => b.date.compareTo(a.date));
    return list;
  }

  int get wateringStreakDays {
    final wateredDays = <String>{};
    for (final l in _logs) {
      if (l.type == WaterLogType.skipped) continue;
      if (l.liters <= 0 && (l.dripHours ?? 0) <= 0) continue;
      final k = '${l.date.year}-${l.date.month}-${l.date.day}';
      wateredDays.add(k);
    }
    int streak = 0;
    DateTime d = DateTime.now();
    for (;;) {
      final k = '${d.year}-${d.month}-${d.day}';
      if (!wateredDays.contains(k)) break;
      streak += 1;
      d = d.subtract(const Duration(days: 1));
    }
    return streak;
  }

  WaterRecommendation calculateWaterNeed({
    required double areaSqft,
    required int treeAge,
    required String soilMoisture,
    required double rainfall,
    required double waterGiven,
  }) {
    // Base water calculation (0.4 liters per sq ft for mature trees)
    double baseWater = areaSqft * 0.4;
    
    // Adjust for rainfall
    if (rainfall > 10) {
      baseWater = 0;
    } else if (rainfall > 5) {
      baseWater *= 0.3;
    }
    
    // Adjust for soil moisture
    if (soilMoisture == 'high') {
      baseWater *= 0.5;
    }
    
    // Adjust for tree age
    if (treeAge < 3) {
      baseWater *= 0.7;
    } else if (treeAge < 5) {
      baseWater *= 0.85;
    }
    
    double requiredWater = baseWater;
    bool isEnough = waterGiven >= requiredWater;
    double additionalNeeded = requiredWater > waterGiven ? requiredWater - waterGiven : 0;
    
    String message;
    String feedback;
    
    if (waterGiven > requiredWater * 1.5) {
      message = '⚠️ Overwatering detected';
      feedback = 'Risk of root rot. Reduce irrigation.';
    } else if (isEnough) {
      message = '✅ Enough water';
      feedback = 'Optimal watering for cashew growth.';
    } else {
      message = '💧 Add ${additionalNeeded.toStringAsFixed(0)}L more';
      feedback = 'Water needed for optimal growth.';
    }
    
    // Adjust messages based on soil moisture
    if (soilMoisture == 'high' && waterGiven > 0) {
      message = '🌱 Soil already moist';
      feedback = 'Avoid overwatering - soil has enough moisture.';
    }

    _lastRecommendation = WaterRecommendation(
      requiredLiters: requiredWater,
      givenLiters: waterGiven,
      message: message,
      feedback: feedback,
      isEnough: isEnough,
      additionalNeeded: additionalNeeded,
    );
    
    notifyListeners();
    return _lastRecommendation!;
  }

  void addWaterLog(WaterLog log) {
    _logs.insert(0, log);
    _saveLogs();
    notifyListeners();
  }

  Future<void> addWaterLogAsync(WaterLog log) async {
    _logs.insert(0, log);
    await _saveLogs();
    notifyListeners();
  }

  Future<void> quickLogLitersPerTree(double litersPerTree) async {
    final p = _farmProfile;
    if (p == null) return;
    final total = litersPerTree * p.treeCount;
    await addWaterLogAsync(
      WaterLog(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        date: DateTime.now(),
        liters: total,
        areaSqft: p.areaSqft,
        treeAge: p.averageTreeAge,
        soilMoisture: 'medium',
        rainfall: null,
        type: WaterLogType.liters,
      ),
    );
  }

  Future<void> quickLogDripHours(double hours) async {
    final p = _farmProfile;
    if (p == null) return;
    await addWaterLogAsync(
      WaterLog(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        date: DateTime.now(),
        liters: 0,
        areaSqft: p.areaSqft,
        treeAge: p.averageTreeAge,
        soilMoisture: 'medium',
        rainfall: null,
        type: WaterLogType.dripHours,
        dripHours: hours,
      ),
    );
  }

  Future<void> quickLogSkipToday() async {
    final p = _farmProfile;
    if (p == null) return;
    await addWaterLogAsync(
      WaterLog(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        date: DateTime.now(),
        liters: 0,
        areaSqft: p.areaSqft,
        treeAge: p.averageTreeAge,
        soilMoisture: 'medium',
        rainfall: null,
        type: WaterLogType.skipped,
      ),
    );
  }

  Future<WaterRecommendation?> refreshLiveRecommendation({bool force = false}) async {
    final profile = _farmProfile;
    if (profile == null) return null;

    if (!force && _lastLiveFetch != null) {
      final age = DateTime.now().difference(_lastLiveFetch!);
      if (age < const Duration(minutes: 10) && _lastRecommendation != null) {
        return _lastRecommendation;
      }
    }

    final coords = _goaTalukaCoords[profile.location] ?? _goaTalukaCoords['Ponda']!;
    final lat = coords[0];
    final lon = coords[1];
    try {
      final uri = Uri.parse('https://api.open-meteo.com/v1/forecast').replace(
        queryParameters: {
          'latitude': lat.toString(),
          'longitude': lon.toString(),
          'current': 'temperature_2m,relative_humidity_2m,precipitation,wind_speed_10m',
          'daily': 'precipitation_sum,precipitation_probability_max',
          'forecast_days': '7',
          'timezone': 'Asia/Kolkata',
        },
      );

      final resp = await http.get(uri).timeout(const Duration(seconds: 20));
      final data = json.decode(resp.body) as Map<String, dynamic>;
      final current = (data['current'] as Map<String, dynamic>?) ?? {};
      final daily = (data['daily'] as Map<String, dynamic>?) ?? {};
      final times = (daily['time'] as List?) ?? [];
      final sums = (daily['precipitation_sum'] as List?) ?? [];
      final probs = (daily['precipitation_probability_max'] as List?) ?? [];

      final humidityRaw = current['relative_humidity_2m'];
      final int humidity;
      if (humidityRaw is int) {
        humidity = humidityRaw;
      } else if (humidityRaw is double) {
        humidity = humidityRaw.round();
      } else {
        humidity = 0;
      }

      final weather = LiveWeatherSnapshot(
        temperature: (current['temperature_2m'] ?? 0).toDouble(),
        humidity: humidity,
        rainfall: (current['precipitation'] ?? 0).toDouble(),
        windSpeed: (current['wind_speed_10m'] ?? 0).toDouble(),
      );
      _lastWeather = weather;

      final forecast = <DailyRainForecast>[];
      for (int i = 0; i < times.length && i < 7; i++) {
        forecast.add(
          DailyRainForecast(
            date: DateTime.parse(times[i] as String),
            precipitationMm: (i < sums.length ? (sums[i] ?? 0) : 0).toDouble(),
            precipitationProbability: i < probs.length ? probs[i] as int? : null,
          ),
        );
      }

      final next24hRain = forecast.isNotEmpty ? forecast.first.precipitationMm : 0.0;
      final shouldSkip = next24hRain >= 5.0 || weather.rainfall >= 2.0;
      final bestTime = weather.temperature >= 33 ? '6–9 AM' : '6–10 AM';

      final base = _baseLitersPerTree(profile.averageTreeAge);
      final soilFactor = _soilFactor(profile.soilType);
      final mulchFactor = profile.mulching ? 0.85 : 1.0;
      final heatFactor = weather.temperature >= 35 ? 1.20 : weather.temperature >= 32 ? 1.10 : 1.0;
      final humidityFactor = weather.humidity >= 85 ? 0.90 : 1.0;
      final rainFactor = next24hRain >= 10 ? 0.0 : next24hRain >= 5 ? 0.4 : 1.0;

      double litersPerTree = base * soilFactor * mulchFactor * heatFactor * humidityFactor * rainFactor;
      litersPerTree = litersPerTree.isFinite ? litersPerTree : base;
      if (shouldSkip) litersPerTree = 0;

      final min = (litersPerTree * 0.85);
      final max = (litersPerTree * 1.15);
      final totalRequired = litersPerTree * profile.treeCount;

      String reason;
      if (shouldSkip) {
        reason = 'Rain expected (${next24hRain.toStringAsFixed(1)}mm) — skipping irrigation reduces overwatering + fungal risk.';
      } else {
        final parts = <String>[];
        parts.add('Temp ${weather.temperature.toStringAsFixed(1)}°C');
        parts.add('Humidity ${weather.humidity}%');
        parts.add('Rain next 24h ${next24hRain.toStringAsFixed(1)}mm');
        reason = parts.join(' • ');
      }

      final waterGivenToday = getTotalWaterForDate(DateTime.now());
      final enough = waterGivenToday >= totalRequired;
      final double additional =
          totalRequired > waterGivenToday ? (totalRequired - waterGivenToday) : 0.0;

      final message = shouldSkip
          ? '🌧️ Skip irrigation today'
          : enough
              ? '✅ Watering covered for today'
              : '💧 Water today: ${min.toStringAsFixed(0)}–${max.toStringAsFixed(0)} L/tree';
      final feedback = shouldSkip
          ? 'Next 24h rain is high. Check drainage and avoid waterlogging.'
          : enough
              ? 'Good job. Next check in evening or refresh tomorrow.'
              : 'Best time: $bestTime. Total for orchard ≈ ${totalRequired.toStringAsFixed(0)}L.';

      _lastRecommendation = WaterRecommendation(
        requiredLiters: totalRequired,
        givenLiters: waterGivenToday,
        message: message,
        feedback: feedback,
        isEnough: enough,
        additionalNeeded: additional,
        litersPerTreeMin: min,
        litersPerTreeMax: max,
        bestTimeWindow: bestTime,
        shouldSkipIrrigation: shouldSkip,
        reason: reason,
        next24hRainMm: next24hRain,
        next7DaysRain: forecast,
      );

      _lastLiveFetch = DateTime.now();
      notifyListeners();
      return _lastRecommendation;
    } catch (_) {
      notifyListeners();
      return _lastRecommendation;
    }
  }

  double _baseLitersPerTree(int ageYears) {
    if (ageYears <= 1) return 6;
    if (ageYears <= 3) return 10;
    if (ageYears <= 7) return 18;
    return 25;
  }

  double _soilFactor(String soilType) {
    final s = soilType.toLowerCase();
    if (s.contains('sandy')) return 1.15;
    if (s.contains('clay')) return 0.90;
    return 1.0;
  }

  List<WaterLog> getLogsForDate(DateTime date) {
    return _logs.where((log) => 
      log.date.year == date.year && 
      log.date.month == date.month && 
      log.date.day == date.day
    ).toList();
  }

  double getTotalWaterForDate(DateTime date) {
    return getLogsForDate(date).fold(0, (sum, log) => sum + log.liters);
  }

  String getLocalizedMessage(String message, String lang) {
    switch (lang) {
      case 'hi':
        return _getHindiMessage(message);
      case 'kok':
        return _getKonkaniMessage(message);
      default:
        return message;
    }
  }

  String _getHindiMessage(String msg) {
    if (msg.contains('Overwatering')) return 'अधिक पानी - जड़ सड़ने का खतरा';
    if (msg.contains('Enough')) return 'पर्याप्त पानी ✅';
    if (msg.contains('Add')) return 'और पानी जोड़ें 💧';
    if (msg.contains('moist')) return 'मिट्टी नम है - पानी कम दें';
    return msg;
  }

  String _getKonkaniMessage(String msg) {
    if (msg.contains('Overwatering')) return 'चड उदक - मुळा कुजपाचो धोको';
    if (msg.contains('Enough')) return 'पुराय उदक ✅';
    if (msg.contains('Add')) return 'उदक वाडयात 💧';
    if (msg.contains('moist')) return 'माती तयार - उदक कमी दियात';
    return msg;
  }
}
