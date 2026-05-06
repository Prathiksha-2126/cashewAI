import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/weather_model.dart';
import '../services/api_service.dart';

class WeatherService {
  static Future<WeatherData> fetchWeather(String location) async {
    try {
      final region = location.split(',').first.trim();
      final uri = Uri.parse('${ApiService.baseUrl}/weather')
          .replace(queryParameters: {'region': region});
      final response = await http
          .get(uri)
          .timeout(const Duration(seconds: 10));

      if (response.statusCode != 200) {
        throw Exception('Weather API error: HTTP ${response.statusCode}');
      }
      final data = json.decode(response.body) as Map<String, dynamic>;
      return WeatherData.fromJson(data);
    } catch (e) {
      throw Exception('Failed to fetch weather: $e');
    }
  }

  static Future<List<WeatherData>> fetchForecast(String location) async {
    try {
      // Not implemented for backend weather yet.
      // Keep returning an empty forecast rather than mock values.
      return [];
    } catch (e) {
      throw Exception('Failed to fetch forecast: $e');
    }
  }

  // IMD (India Meteorological Department) API integration
  static Future<WeatherData> fetchIMDData(String location) async {
    // IMD API integration for Indian locations
    // https://api.imd.gov.in/
    
    try {
      return await fetchWeather(location);
    } catch (e) {
      throw Exception('Failed to fetch IMD data: $e');
    }
  }
}
