import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppProvider extends ChangeNotifier {
  String _currentLanguage = 'en';
  bool _isDarkMode = false;
  bool _isFirstLaunch = true;
  String _userName = '';
  String _farmLocation = '';
  
  String get currentLanguage => _currentLanguage;
  bool get isDarkMode => _isDarkMode;
  bool get isFirstLaunch => _isFirstLaunch;
  String get userName => _userName;
  String get farmLocation => _farmLocation;
  
  AppProvider() {
    _loadPreferences();
  }

  Future<void> _loadPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    _currentLanguage = prefs.getString('language') ?? 'en';
    _isDarkMode = prefs.getBool('darkMode') ?? false;
    _isFirstLaunch = prefs.getBool('firstLaunch') ?? true;
    _userName = prefs.getString('userName') ?? '';
    _farmLocation = prefs.getString('farmLocation') ?? '';
    notifyListeners();
  }

  Future<void> setLanguage(String lang) async {
    _currentLanguage = lang;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('language', lang);
    notifyListeners();
  }

  Future<void> setDarkMode(bool value) async {
    _isDarkMode = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('darkMode', value);
    notifyListeners();
  }

  Future<void> completeFirstLaunch() async {
    _isFirstLaunch = false;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('firstLaunch', false);
    notifyListeners();
  }

  Future<void> setUserName(String name) async {
    _userName = name;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('userName', name);
    notifyListeners();
  }

  Future<void> setFarmLocation(String location) async {
    _farmLocation = location;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('farmLocation', location);
    notifyListeners();
  }

  String getLocalizedString(String en, String hi, String kok) {
    switch (_currentLanguage) {
      case 'hi':
        return hi;
      case 'kok':
        return kok;
      default:
        return en;
    }
  }

  String getLocalizedText(Map<String, String> translations) {
    return translations[_currentLanguage] ?? translations['en'] ?? '';
  }
}
