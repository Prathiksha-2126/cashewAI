import 'package:flutter/material.dart';

class WeatherData {
  final double temperature;
  final double humidity;
  final double rainfall;
  final double windSpeed;
  final String condition;
  final DateTime timestamp;
  final String location;

  WeatherData({
    required this.temperature,
    required this.humidity,
    required this.rainfall,
    required this.windSpeed,
    required this.condition,
    required this.timestamp,
    required this.location,
  });

  factory WeatherData.fromJson(Map<String, dynamic> json) {
    return WeatherData(
      temperature: json['temperature'].toDouble(),
      humidity: json['humidity'].toDouble(),
      rainfall: json['rainfall']?.toDouble() ?? 0.0,
      windSpeed: (json['wind_speed'] ?? json['windSpeed'] ?? 0.0).toDouble(),
      condition: json['condition'] ?? 'Unknown',
      timestamp: DateTime.parse(json['timestamp']),
      location: json['location'] ?? 'Unknown',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'temperature': temperature,
      'humidity': humidity,
      'rainfall': rainfall,
      'wind_speed': windSpeed,
      'condition': condition,
      'timestamp': timestamp.toIso8601String(),
      'location': location,
    };
  }
}

class WeatherSuitability {
  final String status;
  final String message;
  final String advice;
  final Color color;
  final int score;

  WeatherSuitability({
    required this.status,
    required this.message,
    required this.advice,
    required this.color,
    required this.score,
  });
}

Color getSuitabilityColor(String status) {
  switch (status) {
    case 'GOOD':
      return Colors.green;
    case 'BAD':
      return Colors.red;
    case 'RISK':
      return Colors.orange;
    default:
      return Colors.yellow;
  }
}
