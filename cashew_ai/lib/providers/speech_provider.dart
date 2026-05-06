import 'package:flutter/material.dart';
import 'package:speech_to_text/speech_to_text.dart';
import 'package:flutter_tts/flutter_tts.dart';

class SpeechProvider extends ChangeNotifier {
  final SpeechToText _speech = SpeechToText();
  final FlutterTts _tts = FlutterTts();
  
  bool _isListening = false;
  bool _isSpeaking = false;
  String _lastWords = '';
  String _currentLanguage = 'en';
  
  bool get isListening => _isListening;
  bool get isSpeaking => _isSpeaking;
  String get lastWords => _lastWords;
  String get currentLanguage => _currentLanguage;

  SpeechProvider() {
    _initSpeech();
    _initTts();
  }

  void _initSpeech() async {
    await _speech.initialize(
      onStatus: (status) {
        if (status == 'notListening') {
          _isListening = false;
          notifyListeners();
        }
      },
      onError: (error) {
        _isListening = false;
        notifyListeners();
      },
    );
  }

  void _initTts() async {
    await _tts.setVolume(1.0);
    await _tts.setSpeechRate(0.5);
    await _tts.setPitch(1.0);
    
    _tts.setCompletionHandler(() {
      _isSpeaking = false;
      notifyListeners();
    });
  }

  void setLanguage(String lang) {
    _currentLanguage = lang;
    notifyListeners();
  }

  Future<void> startListening() async {
    if (!_isListening && await _speech.initialize()) {
      _isListening = true;
      notifyListeners();
      
      await _speech.listen(
        onResult: (result) {
          _lastWords = result.recognizedWords;
          notifyListeners();
        },
        localeId: _getLocaleId(_currentLanguage),
      );
    }
  }

  void stopListening() async {
    await _speech.stop();
    _isListening = false;
    notifyListeners();
  }

  Future<void> speak(String text) async {
    _isSpeaking = true;
    notifyListeners();
    
    await _tts.setLanguage(_getTtsLanguage(_currentLanguage));
    await _tts.speak(text);
  }

  Future<void> speakWelcome() async {
    final welcomeText = _currentLanguage == 'kok' 
      ? 'Tumka saglyan yovkar majho. Cashew AI Pro swagat asa.'
      : 'Welcome to Cashew AI Pro.';
    await speak(welcomeText);
  }

  Future<void> speakWaterStatus(String status) async {
    String message;
    switch (_currentLanguage) {
      case 'hi':
        message = 'पानी की स्थिति: $status';
        break;
      case 'kok':
        message = 'पाणीची स्थिती: $status';
        break;
      default:
        message = 'Water status: $status';
    }
    await speak(message);
  }

  Future<void> speakWeatherAlert(String alert) async {
    String prefix;
    switch (_currentLanguage) {
      case 'hi':
        prefix = 'हवामान अलर्ट';
        break;
      case 'kok':
        prefix = 'हवामान सावधान';
        break;
      default:
        prefix = 'Weather Alert';
    }
    await speak('$prefix: $alert');
  }

  String _getLocaleId(String lang) {
    switch (lang) {
      case 'hi':
        return 'hi_IN';
      case 'kok':
        return 'hi_IN'; // Using Hindi as closest for Konkani
      default:
        return 'en_US';
    }
  }

  String _getTtsLanguage(String lang) {
    switch (lang) {
      case 'hi':
        return 'hi-IN';
      case 'kok':
        return 'hi-IN'; // Using Hindi TTS for Konkani (closest match)
      default:
        return 'en-US';
    }
  }

  void processVoiceCommand(String command) {
    command = command.toLowerCase();
    
    // English commands
    if (command.contains('water') || command.contains('check water')) {
      // Navigate to water tracker
    } else if (command.contains('weather') || command.contains('climate')) {
      // Navigate to weather
    } else if (command.contains('disease') || command.contains('problem')) {
      // Navigate to disease scan
    }
    
    // Hindi commands
    else if (command.contains('पानी') || command.contains('pani')) {
      // Water related
    } else if (command.contains('मौसम') || command.contains('mausam')) {
      // Weather related
    }
    
    // Konkani commands
    else if (command.contains('पाणी') || command.contains('udak')) {
      // Water related
    } else if (command.contains('हवामान') || command.contains('tapman')) {
      // Weather related
    }
  }

  @override
  void dispose() {
    _speech.stop();
    _tts.stop();
    super.dispose();
  }
}
