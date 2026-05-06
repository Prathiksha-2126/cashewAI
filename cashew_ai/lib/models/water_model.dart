class WaterRecommendation {
  final double requiredLiters;
  final double givenLiters;
  final String message;
  final String feedback;
  final bool isEnough;
  final double additionalNeeded;

  // New actionable recommendation fields (used by Water Tracker UI)
  final double? litersPerTreeMin;
  final double? litersPerTreeMax;
  final String? bestTimeWindow;
  final bool? shouldSkipIrrigation;
  final String? reason;
  final double? next24hRainMm;
  final List<DailyRainForecast>? next7DaysRain;

  WaterRecommendation({
    required this.requiredLiters,
    required this.givenLiters,
    required this.message,
    required this.feedback,
    required this.isEnough,
    required this.additionalNeeded,
    this.litersPerTreeMin,
    this.litersPerTreeMax,
    this.bestTimeWindow,
    this.shouldSkipIrrigation,
    this.reason,
    this.next24hRainMm,
    this.next7DaysRain,
  });
}

class DailyRainForecast {
  final DateTime date;
  final double precipitationMm;
  final int? precipitationProbability;

  DailyRainForecast({
    required this.date,
    required this.precipitationMm,
    this.precipitationProbability,
  });

  factory DailyRainForecast.fromJson(Map<String, dynamic> json) {
    return DailyRainForecast(
      date: DateTime.parse(json['date'] as String),
      precipitationMm: (json['precipitationMm'] ?? 0).toDouble(),
      precipitationProbability: json['precipitationProbability'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'date': date.toIso8601String(),
      'precipitationMm': precipitationMm,
      'precipitationProbability': precipitationProbability,
    };
  }
}

class LiveWeatherSnapshot {
  final double temperature;
  final int humidity;
  final double windSpeed;
  final double rainfall;

  LiveWeatherSnapshot({
    required this.temperature,
    required this.humidity,
    required this.windSpeed,
    required this.rainfall,
  });
}

enum WaterLogType { liters, dripHours, skipped }

class WaterLog {
  final String id;
  final DateTime date;
  final double liters;
  final double areaSqft;
  final int treeAge;
  final String soilMoisture;
  final double? rainfall;
  final WaterLogType type;
  final double? dripHours;

  WaterLog({
    required this.id,
    required this.date,
    required this.liters,
    required this.areaSqft,
    required this.treeAge,
    required this.soilMoisture,
    this.rainfall,
    this.type = WaterLogType.liters,
    this.dripHours,
  });

  factory WaterLog.fromJson(Map<String, dynamic> json) {
    final typeRaw = (json['type'] as String?) ?? 'liters';
    final parsedType = WaterLogType.values.firstWhere(
      (e) => e.name == typeRaw,
      orElse: () => WaterLogType.liters,
    );
    return WaterLog(
      id: json['id'],
      date: DateTime.parse(json['date']),
      liters: json['liters'].toDouble(),
      areaSqft: json['areaSqft'].toDouble(),
      treeAge: json['treeAge'],
      soilMoisture: json['soilMoisture'],
      rainfall: json['rainfall']?.toDouble(),
      type: parsedType,
      dripHours: json['dripHours']?.toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'date': date.toIso8601String(),
      'liters': liters,
      'areaSqft': areaSqft,
      'treeAge': treeAge,
      'soilMoisture': soilMoisture,
      'rainfall': rainfall,
      'type': type.name,
      'dripHours': dripHours,
    };
  }
}

class FarmProfile {
  final double areaSqft;
  final int treeCount;
  final int averageTreeAge;
  final String soilType;
  final String location;
  final bool mulching;

  FarmProfile({
    required this.areaSqft,
    required this.treeCount,
    required this.averageTreeAge,
    required this.soilType,
    required this.location,
    required this.mulching,
  });

  factory FarmProfile.fromJson(Map<String, dynamic> json) {
    return FarmProfile(
      areaSqft: (json['areaSqft'] ?? 0).toDouble(),
      treeCount: (json['treeCount'] ?? 0) as int,
      averageTreeAge: (json['averageTreeAge'] ?? 0) as int,
      soilType: (json['soilType'] ?? 'loamy') as String,
      location: (json['location'] ?? 'Ponda') as String,
      mulching: (json['mulching'] ?? false) as bool,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'areaSqft': areaSqft,
      'treeCount': treeCount,
      'averageTreeAge': averageTreeAge,
      'soilType': soilType,
      'location': location,
      'mulching': mulching,
    };
  }
}
