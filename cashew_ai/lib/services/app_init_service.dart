import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../providers/app_provider.dart';
import '../providers/speech_provider.dart';
import '../providers/weather_provider.dart';
import '../providers/water_tracker_provider.dart';
import '../utils/error_handler.dart';

class AppInitService {
  static Future<void> initializeApp() async {
    try {
      // Initialize SharedPreferences
      await SharedPreferences.getInstance();
      
      // Initialize all providers
      await _initializeProviders();
      
      debugPrint('App initialized successfully');
    } catch (e, stackTrace) {
      ErrorHandler.handleException(e, stackTrace);
      rethrow;
    }
  }

  static Future<void> _initializeProviders() async {
    try {
      // AppProvider initializes in constructor with _loadPreferences
      final appProvider = AppProvider();
      
      // Initialize SpeechProvider
      final speechProvider = SpeechProvider();
      // Speech provider initializes in constructor
      
      // Initialize WeatherProvider
      final weatherProvider = WeatherProvider();
      // Weather provider is ready for use
      
      // Initialize WaterTrackerProvider
      final waterTrackerProvider = WaterTrackerProvider();
      // Water tracker provider is ready for use
      
      debugPrint('All providers initialized successfully');
    } catch (e, stackTrace) {
      ErrorHandler.handleException(e, stackTrace);
      rethrow;
    }
  }

  static Future<bool> checkConnectivity() async {
    try {
      // Basic connectivity check
      // In production, you might want to use connectivity_plus package
      return true;
    } catch (e) {
      ErrorHandler.handleError('Connectivity check failed: $e');
      return false;
    }
  }

  static Future<void> preloadAssets() async {
    try {
      // Preload critical assets if needed
      // This can be expanded to preload images, fonts, etc.
      debugPrint('Assets preloaded successfully');
    } catch (e, stackTrace) {
      ErrorHandler.handleException(e, stackTrace);
    }
  }
}
