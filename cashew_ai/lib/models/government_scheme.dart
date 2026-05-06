class GovernmentScheme {
  final String id;
  final String name;
  final String nameHi;
  final String nameKok;
  final String description;
  final String descriptionHi;
  final String descriptionKok;
  final String eligibility;
  final String benefitAmount;
  final String applicationUrl;
  final String iconAsset;
  final bool isActive;

  GovernmentScheme({
    required this.id,
    required this.name,
    required this.nameHi,
    required this.nameKok,
    required this.description,
    required this.descriptionHi,
    required this.descriptionKok,
    required this.eligibility,
    required this.benefitAmount,
    required this.applicationUrl,
    required this.iconAsset,
    this.isActive = true,
  });
}

List<GovernmentScheme> getGovernmentSchemes() {
  return [
    GovernmentScheme(
      id: 'pm_kisan',
      name: 'PM-KISAN',
      nameHi: 'पीएम-किसान',
      nameKok: 'पीएम-किसान',
      description: 'Direct income support of ₹6000/year to farmer families',
      descriptionHi: 'किसान परिवारों को ₹6000/वर्ष की सीधी आय सहायता',
      descriptionKok: 'शेतकार कुटुंबांक ₹6000/वर्स सरळ आदार',
      eligibility: 'Small & marginal farmers with cultivable land',
      benefitAmount: '₹6,000/year (₹2,000 every 4 months)',
      applicationUrl: 'https://pmkisan.gov.in',
      iconAsset: 'assets/icons/pm_kisan.png',
    ),
    GovernmentScheme(
      id: 'soil_health',
      name: 'Soil Health Card',
      nameHi: 'सॉयल हेल्थ कार्ड',
      nameKok: 'माती आरोग्य कार्ड',
      description: 'Free soil testing and nutrient recommendations',
      descriptionHi: 'मिट्टी परीक्षण और पोषक तत्वों की सिफारिश',
      descriptionKok: 'माती तपासणी आनी पोषक तत्व सल्लो',
      eligibility: 'All registered farmers',
      benefitAmount: 'Free soil testing + recommendations',
      applicationUrl: 'https://soilhealth.dac.gov.in',
      iconAsset: 'assets/icons/soil_health.png',
    ),
    GovernmentScheme(
      id: 'pmfby',
      name: 'PM Fasal Bima Yojana',
      nameHi: 'प्रधानमंत्री फसल बीमा योजना',
      nameKok: 'पीएम फसल बीमा योजना',
      description: 'Crop insurance against natural calamities',
      descriptionHi: 'प्राकृतिक आपदाओं के खिलाफ फसल बीमा',
      descriptionKok: 'नैसर्गिक आपदां विरुद्ध पीक विमा',
      eligibility: 'Farmers growing notified crops',
      benefitAmount: 'Up to full sum insured',
      applicationUrl: 'https://pmfby.gov.in',
      iconAsset: 'assets/icons/pmfby.png',
    ),
    GovernmentScheme(
      id: 'agmarknet',
      name: 'Agmarknet',
      nameHi: 'एगमार्कनेट',
      nameKok: 'एगमार्कनेट',
      description: 'Daily market prices for agricultural commodities',
      descriptionHi: 'कृषि वस्तुओं के दैनिक बाजार भाव',
      descriptionKok: 'शेती वस्तुंचे रोज बाजार भाव',
      eligibility: 'All farmers and traders',
      benefitAmount: 'Real-time price information',
      applicationUrl: 'https://agmarknet.gov.in',
      iconAsset: 'assets/icons/agmarknet.png',
    ),
    GovernmentScheme(
      id: 'mgnrega',
      name: 'MGNREGA',
      nameHi: 'मनरेगा',
      nameKok: 'मनरेगा',
      description: '100 days guaranteed wage employment in rural areas',
      descriptionHi: 'ग्रामीण क्षेत्रों में 100 दिन की गारंटीशुदा मजदूरी',
      descriptionKok: 'ग्रामीण वाठारांत 100 दीसाची कामगारी',
      eligibility: 'Rural households',
      benefitAmount: 'Daily wage as per state rates',
      applicationUrl: 'https://nrega.nic.in',
      iconAsset: 'assets/icons/mgnrega.png',
    ),
    GovernmentScheme(
      id: 'kcc',
      name: 'Kisan Credit Card',
      nameHi: 'किसान क्रेडिट कार्ड',
      nameKok: 'शेतकार क्रेडिट कार्ड',
      description: 'Easy credit access for farmers at low interest',
      descriptionHi: 'कम ब्याज पर किसानों के लिए आसान ऋण',
      descriptionKok: 'कमी व्याजार शेतकारांखातीर सोपो क्रेडिट',
      eligibility: 'Farmers, tenant farmers, sharecroppers',
      benefitAmount: 'Up to ₹3 lakh at 4% interest',
      applicationUrl: 'https://www.nabard.org',
      iconAsset: 'assets/icons/kcc.png',
    ),
  ];
}
