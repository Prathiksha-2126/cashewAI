import 'package:flutter/material.dart';
import '../models/weather_model.dart';
import '../widgets/weather_service.dart';

class WeatherProvider extends ChangeNotifier {
  WeatherData? _currentWeather;
  WeatherSuitability? _suitability;
  bool _isLoading = false;
  String? _error;

  WeatherData? get currentWeather => _currentWeather;
  WeatherSuitability? get suitability => _suitability;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> fetchWeather(String location) async {
    _isLoading = true;
    notifyListeners();

    try {
      _currentWeather = await WeatherService.fetchWeather(location);
      _suitability = _calculateSuitability(_currentWeather!);
      _error = null;
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  WeatherSuitability _calculateSuitability(WeatherData weather) {
    final temp = weather.temperature;
    final humidity = weather.humidity;
    final rainfall = weather.rainfall;
    final month = DateTime.now().month;

    // Rule-based logic for cashew farming
    bool isFloweringSeason = month >= 12 || month <= 2;
    
    // GOOD conditions
    if (temp >= 24 && temp <= 32 && humidity < 80 && rainfall < 5) {
      return WeatherSuitability(
        status: 'GOOD',
        message: 'Ideal conditions for cashew growth',
        advice: 'Continue normal farming practices',
        color: Colors.green,
        score: 90,
      );
    }
    
    // BAD - Flowering risk
    if (rainfall > 10 && isFloweringSeason) {
      return WeatherSuitability(
        status: 'BAD',
        message: 'Heavy rain during flowering season',
        advice: 'Risk of flower drop. Consider protective measures.',
        color: Colors.red,
        score: 30,
      );
    }
    
    // RISK - Fungal infection
    if (humidity > 85) {
      return WeatherSuitability(
        status: 'RISK',
        message: 'High humidity - fungal risk detected',
        advice: 'Apply fungicide preventively. Ensure good drainage.',
        color: Colors.orange,
        score: 50,
      );
    }
    
    // Temperature stress
    if (temp < 15 || temp > 38) {
      return WeatherSuitability(
        status: 'RISK',
        message: 'Temperature stress detected',
        advice: temp < 15 
          ? 'Protect young trees from cold. Mulch around base.'
          : 'Increase irrigation. Provide shade for young plants.',
        color: Colors.orange,
        score: 45,
      );
    }
    
    // MODERATE
    return WeatherSuitability(
      status: 'MODERATE',
      message: 'Conditions are acceptable',
      advice: 'Monitor closely. Adjust irrigation as needed.',
      color: Colors.yellow.shade700,
      score: 65,
    );
  }

  String getLocalizedMessage(String lang) {
    if (_suitability == null) return '';
    
    switch (lang) {
      case 'hi':
        return _getHindiMessage(_suitability!.status);
      case 'kok':
        return _getKonkaniMessage(_suitability!.status);
      default:
        return _suitability!.message;
    }
  }

  String _getHindiMessage(String status) {
    switch (status) {
      case 'GOOD':
        return 'काजू की खेती के लिए आदर्श परिस्थितियाँ';
      case 'BAD':
        return 'फूल गिरने का खतरा - भारी बारिश';
      case 'RISK':
        return 'फंगल संक्रमण का खतरा - अधिक आर्द्रता';
      default:
        return 'साधारण परिस्थितियाँ - नजर रखें';
    }
  }

  String _getKonkaniMessage(String status) {
    switch (status) {
      case 'GOOD':
        return 'काजू खेतीखातीर योग्य हवामान';
      case 'BAD':
        return 'फुल पडपाचो धोको - चड पावस';
      case 'RISK':
        return 'फंगस धोको - चड आर्दता';
      default:
        return 'मध्यम परिस्थिती - लक्ष दियात';
    }
  }
}
