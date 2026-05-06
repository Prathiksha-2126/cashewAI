import '../models/weather_model.dart';
import '../models/water_model.dart';

class AIAdvisorService {
  static Map<String, dynamic> getComprehensiveAdvice({
    required WeatherData weather,
    required FarmProfile farm,
    required List<WaterLog> recentWaterLogs,
    required String language,
  }) {
    final temp = weather.temperature;
    final humidity = weather.humidity;
    final rainfall = weather.rainfall;
    final month = DateTime.now().month;
    
    List<String> recommendations = [];
    List<String> warnings = [];
    List<String> actions = [];
    int farmingScore = 100;

    // Temperature analysis
    if (temp < 24) {
      recommendations.add(_getLocalized('Temperature below optimal. Consider protective measures for young trees.', 
        'तापमान कम है। नए पेड़ों की सुरक्षा करें।', 
        'तापमान कम आसा. नव्यां झाडांची रक्षण करात.', language));
      farmingScore -= 10;
    } else if (temp > 32) {
      recommendations.add(_getLocalized('High temperature. Increase irrigation frequency.',
        'उच्च तापमान। सिंचाई बढ़ाएं।',
        'चड तापमान. सिंचण वाडयात.', language));
      actions.add(_getLocalized('Water twice daily', 'दिन में दो बार पानी दें', 'दोन वेळा उदक दियात', language));
      farmingScore -= 5;
    }

    // Humidity analysis
    if (humidity > 85) {
      warnings.add(_getLocalized('High humidity - fungal infection risk!',
        'अधिक आर्द्रता - फंगल संक्रमण का खतरा!',
        'चड आर्दता - फंगस धोको!', language));
      actions.add(_getLocalized('Apply fungicide preventively', 'रोकथामी फफूंदनाशक लगाएं', 'फंगीसाईड मारात', language));
      farmingScore -= 15;
    } else if (humidity < 60) {
      recommendations.add(_getLocalized('Low humidity. Good for cashew, but monitor soil moisture.',
        'कम आर्द्रता। काजू के लिए अच्छा, लेकिन मिट्टी की निगरानी करें।',
        'कमी आर्दता. काजूक बरी, पूण माती पळयात.', language));
    }

    // Rainfall analysis
    bool isFloweringSeason = month >= 12 || month <= 2;
    if (rainfall > 10 && isFloweringSeason) {
      warnings.add(_getLocalized('Heavy rain during flowering! Risk of flower drop.',
        'फूल के समय भारी बारिश! फूल गिरने का खतरा।',
        'फुलाक वेळार चड पावस! फूल पडपाचो धोको.', language));
      actions.add(_getLocalized('Drain excess water immediately', 'अतिरिक्त पानी तुरंत निकालें', 'चड उदक काडून टाकात', language));
      farmingScore -= 20;
    }

    // Water analysis
    if (recentWaterLogs.isNotEmpty) {
      final lastLog = recentWaterLogs.first;
      final required = _calculateRequiredWater(lastLog.areaSqft, lastLog.treeAge, lastLog.soilMoisture, lastLog.rainfall ?? 0);
      
      if (lastLog.liters < required * 0.7) {
        warnings.add(_getLocalized('Insufficient water in last irrigation.',
          'पिछली सिंचाई में कम पानी।',
          'निमाण्या सिंचनांत कमी उदक.', language));
        actions.add(_getLocalized('Add ${(required - lastLog.liters).toStringAsFixed(0)}L more',
          'और ${(required - lastLog.liters).toStringAsFixed(0)}L पानी जोड़ें',
          'आनी ${(required - lastLog.liters).toStringAsFixed(0)}L उदक वाडयात', language));
        farmingScore -= 10;
      } else if (lastLog.liters > required * 1.5) {
        warnings.add(_getLocalized('Overwatering detected.',
          'अधिक पानी का पता चला।',
          'चड उदकाचो सोद लागलो.', language));
        farmingScore -= 5;
      }
    }

    // Tree age specific recommendations
    if (farm.averageTreeAge < 3) {
      recommendations.add(_getLocalized('Young trees detected. Extra care needed.',
        'नए पेड़ मिले। अतिरिक्त देखभाल चाहिए।',
        'नव्यां झाडां मेळला. वाड देखरेख जाय.', language));
      actions.add(_getLocalized('Use 5-10L water per tree daily', 'प्रति पेड़ 5-10L पानी रोज दें', 'प्रति झाड दीसाक 5-10L उदक', language));
    }

    return {
      'farmingScore': farmingScore.clamp(0, 100),
      'recommendations': recommendations,
      'warnings': warnings,
      'actions': actions,
      'status': farmingScore > 80 ? 'GOOD' : farmingScore > 50 ? 'MODERATE' : 'RISKY',
    };
  }

  static double _calculateRequiredWater(double area, int age, String moisture, double rainfall) {
    double base = area * 0.4;
    if (rainfall > 10) base = 0;
    else if (rainfall > 5) base *= 0.3;
    if (moisture == 'high') base *= 0.5;
    if (age < 3) base *= 0.7;
    return base;
  }

  static String _getLocalized(String en, String hi, String kok, String lang) {
    switch (lang) {
      case 'hi':
        return hi;
      case 'kok':
        return kok;
      default:
        return en;
    }
  }

  static String generateSmartNotification(WeatherData weather, String lang) {
    final temp = weather.temperature;
    final humidity = weather.humidity;
    final rainfall = weather.rainfall;

    if (rainfall > 10) {
      return _getLocalized(
        '🌧️ Heavy rain alert! Skip watering today. Check drainage.',
        '🌧️ भारी बारिश की चेतावनी! आज पानी न दें। निकासी जांचें।',
        '🌧️ चड पावसाची सावधानी! आयज उदक नाकात. निकास तपासात.', lang);
    }
    if (temp > 35) {
      return _getLocalized(
        '☀️ Heatwave! Increase water by 20%. Water early morning.',
        '☀️ लू चल रही है! पानी 20% बढ़ाएं। सुबह पानी दें।',
        '☀️ चड उणेचो ताप! उदक 20% वाडयात. सकाळी उदक दियात.', lang);
    }
    if (humidity > 85) {
      return _getLocalized(
        '💧 High humidity! Fungal risk. Apply neem spray.',
        '💧 अधिक आर्द्रता! फंगल खतरा। नीम स्प्रे लगाएं।',
        '💧 चड आर्दता! फंगस धोको. नीम स्प्रे मारात.', lang);
    }

    return _getLocalized(
      '✅ Conditions are optimal. Continue current practices.',
      '✅ परिस्थितियाँ आदर्श हैं। वर्तमान अभ्यास जारी रखें।',
      '✅ परिस्थिती योग्य आसा. हालचाल चालू दवरात.', lang);
  }
}
