import 'dart:math';

class AIAdvisorService {
  static List<String> getWeatherAdvice(String weatherCondition, double temperature) {
    final List<String> advice = [];
    
    if (weatherCondition.toLowerCase().contains('clear') || weatherCondition.toLowerCase().contains('sunny')) {
      advice.add('Perfect weather for cashew farming!');
      advice.add('Consider irrigation if temperature exceeds 35°C');
      advice.add('Good time for pesticide application');
    } else if (weatherCondition.toLowerCase().contains('cloudy')) {
      advice.add('Optimal conditions for cashew growth');
      advice.add('Monitor for fungal infections');
      advice.add('Reduce irrigation frequency');
    } else if (weatherCondition.toLowerCase().contains('rain')) {
      advice.add('Skip irrigation today');
      advice.add('Monitor for waterlogging');
      advice.add('Good for natural pest control');
    } else {
      advice.add('Monitor weather conditions closely');
      advice.add('Adjust farming practices accordingly');
    }
    
    return advice;
  }
  
  static String getWaterRecommendation(double waterUsed, double recommended) {
    if (waterUsed < recommended * 0.8) {
      return 'Water usage is below optimal. Consider increasing irrigation.';
    } else if (waterUsed > recommended * 1.2) {
      return 'Water usage exceeds recommendations. Risk of overwatering.';
    } else {
      return 'Water usage is optimal for current conditions.';
    }
  }
  
  static List<String> getPestAlerts() {
    final Random random = Random();
    final List<String> possibleAlerts = [
      'Tea Mosquito Bug activity detected in neighboring farms',
      'Stem Borer risk high due to current humidity',
      'Leaf minor conditions favorable for infestation',
      'Cashew nut borer monitoring recommended',
      'Aphid population within normal range',
      'Fungal infection risk low due to dry conditions'
    ];
    
    return [possibleAlerts[random.nextInt(possibleAlerts.length)]];
  }
  
  static Map<String, dynamic> getMarketInsights() {
    return {
      'trend': 'stable',
      'recommendation': 'Hold current stock for better prices',
      'price_prediction': 'Expected to rise by 5-8% next month',
      'market_sentiment': 'Positive due to festive season demand'
    };
  }
  
  static String getFarmingTip() {
    final List<String> tips = [
      'Apply organic mulch to retain soil moisture',
      'Prune cashew trees during dry season for better yield',
      'Monitor soil pH regularly - optimal range is 5.5-6.5',
      'Use drip irrigation for water efficiency',
      'Intercrop with legumes for soil nitrogen improvement',
      'Apply neem oil as organic pest control',
      'Monitor for signs of nutrient deficiency',
      'Maintain proper drainage to prevent root rot'
    ];
    
    return tips[DateTime.now().day % tips.length];
  }
}
