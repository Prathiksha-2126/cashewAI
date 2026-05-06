import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';
import '../providers/water_tracker_provider.dart';
import '../models/water_model.dart';
import 'package:uuid/uuid.dart';

class WaterTrackerScreen extends StatefulWidget {
  const WaterTrackerScreen({super.key});

  @override
  State<WaterTrackerScreen> createState() => _WaterTrackerScreenState();
}

class _WaterTrackerScreenState extends State<WaterTrackerScreen> {
  final _litersController = TextEditingController();
  final _areaController = TextEditingController();
  int _treeAge = 5;
  String _soilMoisture = 'medium';
  double _rainfall = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final p = Provider.of<WaterTrackerProvider>(context, listen: false);
      p.refreshLiveRecommendation();
    });
  }

  @override
  Widget build(BuildContext context) {
    final appProvider = Provider.of<AppProvider>(context);
    final waterProvider = Provider.of<WaterTrackerProvider>(context);
    final profile = waterProvider.farmProfile;
    final rec = waterProvider.lastRecommendation;
    final live = waterProvider.lastWeather;

    return Scaffold(
      backgroundColor: const Color(0xFFFDF6F0),
      appBar: AppBar(
        backgroundColor: const Color(0xFF2D5A27),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          _getLocalized('Water Tracker', '???? ??????', '???? ?????', appProvider.currentLanguage),
          style: GoogleFonts.outfit(fontWeight: FontWeight.bold, color: Colors.white),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // Welcome/Greeting Section
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Deu boro dis, Krishna',
                  style: GoogleFonts.manrope(
                    fontSize: 32,
                    fontWeight: FontWeight.w800,
                    color: const Color(0xFF2A170F),
                  ),
                ).animate().fadeIn(delay: 100.ms),
                const SizedBox(height: 8),
                Text(
                  'Your orchard needs attention today.',
                  style: GoogleFonts.manrope(
                    fontSize: 16,
                    color: const Color(0xFF514533),
                  ),
                ).animate().fadeIn(delay: 200.ms),
              ],
            ).animate().fadeIn(delay: 100.ms),
            
            const SizedBox(height: 40),

            if (profile == null)
              _buildProfileSetupCard(appProvider, waterProvider)
                  .animate()
                  .fadeIn(delay: 250.ms),

            if (profile != null) ...[
              _buildRecommendationCard(appProvider, waterProvider, profile, rec, live)
                  .animate()
                  .fadeIn(delay: 250.ms),
              const SizedBox(height: 18),
              _buildQuickLogRow(appProvider, waterProvider)
                  .animate()
                  .fadeIn(delay: 300.ms),
              const SizedBox(height: 18),
              if (rec?.next7DaysRain != null && rec!.next7DaysRain!.isNotEmpty)
                _buildRainForecastCard(appProvider, rec)
                    .animate()
                    .fadeIn(delay: 350.ms),
              const SizedBox(height: 18),
              _buildStreakCard(appProvider, waterProvider)
                  .animate()
                  .fadeIn(delay: 400.ms),
              const SizedBox(height: 30),
            ],
            
            // Soil Moisture Hero Card
            Container(
              padding: const EdgeInsets.all(32),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF1EC),
                borderRadius: BorderRadius.circular(32),
              ),
              child: Stack(
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'SOIL MOISTURE',
                            style: GoogleFonts.manrope(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              color: const Color(0xFF7F5600),
                              letterSpacing: 2,
                            ),
                          ),
                          Row(
                            children: [
                              Text(
                                '24%',
                                style: GoogleFonts.manrope(
                                  fontSize: 64,
                                  fontWeight: FontWeight.w800,
                                  color: const Color(0xFF2A170F),
                                ),
                              ),
                              const SizedBox(width: 16),
                              Text(
                                'DRY',
                                style: GoogleFonts.manrope(
                                  fontSize: 24,
                                  fontWeight: FontWeight.w700,
                                  color: const Color(0xFFAF2E32),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFE9E2),
                          borderRadius: BorderRadius.circular(32),
                        ),
                        child: Icon(
                          Icons.opacity,
                          color: const Color(0xFF7F5600),
                          size: 32,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'The earth is thirsting at the north slope.',
                        style: GoogleFonts.manrope(
                          fontSize: 16,
                          color: const Color(0xFF514533),
                        ),
                      ),
                    ],
                  ),
                  // Visual Moisture Bar
                  Positioned(
                    bottom: 0,
                    left: 0,
                    right: 0,
                    child: Container(
                      height: 16,
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFDBCE),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: FractionallySizedBox(
                        alignment: Alignment.centerLeft,
                        widthFactor: 0.24,
                        child: Container(
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [Color(0xFF7F5600), Color(0xFFF4A900)],
                            ),
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ).animate().fadeIn(delay: 300.ms),
            
            const SizedBox(height: 40),
            
            // Agentic Harvest Action Section
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Is harvest ready?',
                  style: GoogleFonts.manrope(
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF2A170F),
                  ),
                ).animate().fadeIn(delay: 500.ms),
                const SizedBox(height: 24),
                GridView.count(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisCount: 1,
                  childAspectRatio: 2.5,
                  children: [
                    // Water Now Button
                    Container(
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFF7F5600), Color(0xFFF4A900)],
                        ),
                        borderRadius: BorderRadius.circular(32),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFF7F5600).withOpacity(0.3),
                            blurRadius: 20,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      child: ElevatedButton(
                        onPressed: () {
                          // Navigate to water logging
                          _showWaterDialog();
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.transparent,
                          shadowColor: Colors.transparent,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(32),
                          ),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.water_drop,
                              color: Colors.white,
                              size: 32,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Water Now',
                              style: GoogleFonts.manrope(
                                fontSize: 24,
                                fontWeight: FontWeight.w800,
                                color: Colors.white,
                              ),
                            ),
                            Text(
                              'Udon ghal',
                              style: GoogleFonts.manrope(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: Colors.white.withValues(alpha: 0.9),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    // All Clear Button
                    Container(
                      decoration: BoxDecoration(
                        color: const Color(0xFFADF0B1),
                        borderRadius: BorderRadius.circular(32),
                      ),
                      child: ElevatedButton(
                        onPressed: () {
                          // Navigate to irrigation check
                          _showIrrigationDialog();
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.transparent,
                          shadowColor: Colors.transparent,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(32),
                          ),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.task_alt,
                              color: const Color(0xFF2D6A39),
                              size: 32,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'All Clear',
                              style: GoogleFonts.manrope(
                                fontSize: 24,
                                fontWeight: FontWeight.w800,
                                color: const Color(0xFF2D6A39),
                              ),
                            ),
                            Text(
                              'Soglem borem',
                              style: GoogleFonts.manrope(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: const Color(0xFF2D6A39).withValues(alpha: 0.8),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ).animate().fadeIn(delay: 600.ms),
            
            const SizedBox(height: 40),
            
            // Input Form
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _getLocalized('Log Water Usage', 'पानी उपयोग दर्ज करें', 'उदक वापर नोंद करात', appProvider.currentLanguage),
                    style: GoogleFonts.outfit(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.grey[800],
                    ),
                  ),
                  const SizedBox(height: 16),
                  
                  // Liters Input
                  TextField(
                    controller: _litersController,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: _getLocalized('Liters Applied', 'लिटर पानी', 'लिटर उदक', appProvider.currentLanguage),
                      prefixIcon: const Icon(Icons.water_drop, color: Color(0xFF4A90D9)),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  
                  // Area Input
                  TextField(
                    controller: _areaController,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: _getLocalized('Area (sq ft)', 'क्षेत्र (वर्ग फुट)', 'विस्तार (चौ. फूट)', appProvider.currentLanguage),
                      prefixIcon: const Icon(Icons.square_foot, color: Color(0xFF4A90D9)),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  
                  // Tree Age Slider
                  Text(
                    '${_getLocalized('Tree Age', 'पेड़ की उम्र', 'झाडाची वय', appProvider.currentLanguage)}: $_treeAge ${_getLocalized('years', 'वर्ष', 'वर्सां', appProvider.currentLanguage)}',
                    style: GoogleFonts.outfit(
                      fontSize: 14,
                      color: Colors.grey[700],
                    ),
                  ),
                  Slider(
                    value: _treeAge.toDouble(),
                    min: 0,
                    max: 20,
                    divisions: 20,
                    activeColor: const Color(0xFF4A90D9),
                    onChanged: (value) {
                      setState(() {
                        _treeAge = value.round();
                      });
                    },
                  ),
                  
                  // Soil Moisture
                  Text(
                    _getLocalized('Soil Moisture', 'मिट्टी की नमी', 'मातीची ओलांव', appProvider.currentLanguage),
                    style: GoogleFonts.outfit(
                      fontSize: 14,
                      color: Colors.grey[700],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      _buildMoistureChip('low', _getLocalized('Low', 'कम', 'कमी', appProvider.currentLanguage)),
                      const SizedBox(width: 8),
                      _buildMoistureChip('medium', _getLocalized('Medium', 'मध्यम', 'मध्यम', appProvider.currentLanguage)),
                      const SizedBox(width: 8),
                      _buildMoistureChip('high', _getLocalized('High', 'अधिक', 'चड', appProvider.currentLanguage)),
                    ],
                  ),
                  
                  const SizedBox(height: 20),
                  
                  // Submit Button
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () => _recordWater(waterProvider),
                      icon: const Icon(Icons.add),
                      label: Text(
                        _getLocalized('Record Day', 'दिन दर्ज करें', 'दीस नोंद करात', appProvider.currentLanguage),
                        style: GoogleFonts.outfit(fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF4A90D9),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ).animate().fadeIn(delay: 100.ms),
            
            const SizedBox(height: 24),
            
            // AI Analysis
            if (waterProvider.lastRecommendation != null)
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: _getRecommendationColor(waterProvider.lastRecommendation!.message).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: _getRecommendationColor(waterProvider.lastRecommendation!.message).withOpacity(0.3),
                  ),
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.psychology,
                          color: _getRecommendationColor(waterProvider.lastRecommendation!.message),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          _getLocalized('AI Analysis', 'AI विश्लेषण', 'AI विश्लेषण', appProvider.currentLanguage),
                          style: GoogleFonts.outfit(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: _getRecommendationColor(waterProvider.lastRecommendation!.message),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      waterProvider.getLocalizedMessage(
                        waterProvider.lastRecommendation!.message,
                        appProvider.currentLanguage,
                      ),
                      style: GoogleFonts.outfit(
                        fontSize: 16,
                        color: Colors.grey[700],
                      ),
                    ),
                  ],
                ),
              ).animate().fadeIn(delay: 200.ms),
            
            const SizedBox(height: 24),
            
            // Recent Logs
            if (waterProvider.logs.isNotEmpty)
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _getLocalized('Recent Logs', 'हाल के रिकॉर्ड', 'निमाणे रेकॉर्ड', appProvider.currentLanguage),
                      style: GoogleFonts.outfit(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.grey[800],
                      ),
                    ),
                    const SizedBox(height: 12),
                    ...waterProvider.last7Logs.take(7).map((log) => _buildLogItem(log)),
                  ],
                ),
              ).animate().fadeIn(delay: 300.ms),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileSetupCard(AppProvider appProvider, WaterTrackerProvider provider) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.agriculture, color: Color(0xFF2D5A27)),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  _getLocalized('Set up your orchard', 'बाग़ सेटअप करें', 'तुमचो बाग सेटअप करात', appProvider.currentLanguage),
                  style: GoogleFonts.outfit(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.grey[850],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            _getLocalized(
              'This helps CashewAI recommend exact watering (L/tree) using live weather + rainfall forecast.',
              'यह CashewAI को लाइव मौसम के आधार पर सही सिंचाई बताने में मदद करता है।',
              'हे CashewAI क live weather वापरून बरोबर सिंचन सांगपाक मदत करता.',
              appProvider.currentLanguage,
            ),
            style: GoogleFonts.manrope(
              fontSize: 13,
              color: Colors.grey[700],
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () => _showProfileSheet(appProvider, provider),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF2D5A27),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                elevation: 0,
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
              icon: const Icon(Icons.tune),
              label: Text(
                _getLocalized('Add orchard details', 'जानकारी जोड़ें', 'माहिती दियात', appProvider.currentLanguage),
                style: GoogleFonts.outfit(fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showProfileSheet(AppProvider appProvider, WaterTrackerProvider provider) {
    final existing = provider.farmProfile;

    final areaCtrl = TextEditingController(text: existing?.areaSqft.toStringAsFixed(0) ?? '1000');
    final treesCtrl = TextEditingController(text: existing?.treeCount.toString() ?? '50');
    int age = existing?.averageTreeAge ?? 5;
    String soil = existing?.soilType ?? 'loamy';
    String location = existing?.location ?? 'Ponda';
    bool mulching = existing?.mulching ?? false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Padding(
            padding: EdgeInsets.fromLTRB(20, 16, 20, 20 + MediaQuery.of(ctx).viewInsets.bottom),
            child: StatefulBuilder(
              builder: (ctx, setModal) {
                return Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        width: 44,
                        height: 5,
                        decoration: BoxDecoration(
                          color: Colors.grey[300],
                          borderRadius: BorderRadius.circular(20),
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      _getLocalized('Orchard profile', 'बाग़ प्रोफ़ाइल', 'बाग प्रोफाइल', appProvider.currentLanguage),
                      style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 14),
                    TextField(
                      controller: areaCtrl,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        labelText: _getLocalized('Area (sq ft)', 'क्षेत्र (sq ft)', 'विस्तार (sq ft)', appProvider.currentLanguage),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: treesCtrl,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        labelText: _getLocalized('Number of trees', 'पेड़ों की संख्या', 'झाडांची संख्या', appProvider.currentLanguage),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      '${_getLocalized('Average tree age', 'औसत उम्र', 'सरासरी वय', appProvider.currentLanguage)}: $age',
                      style: GoogleFonts.outfit(fontSize: 14, color: Colors.grey[700]),
                    ),
                    Slider(
                      value: age.toDouble(),
                      min: 1,
                      max: 20,
                      divisions: 19,
                      activeColor: const Color(0xFF2D5A27),
                      onChanged: (v) => setModal(() => age = v.round()),
                    ),
                    const SizedBox(height: 8),
                    DropdownButtonFormField<String>(
                      value: location,
                      decoration: InputDecoration(
                        labelText: _getLocalized('Taluka', 'तालुका', 'तालुका', appProvider.currentLanguage),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      items: const [
                        'Ponda', 'Panaji', 'Mapusa', 'Margao', 'Bicholim',
                        'Quepem', 'Canacona', 'Verna', 'Pernem', 'Sanguem',
                      ].map((t) => DropdownMenuItem(value: t, child: Text('$t, Goa'))).toList(),
                      onChanged: (v) => setModal(() => location = v ?? location),
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      value: soil,
                      decoration: InputDecoration(
                        labelText: _getLocalized('Soil type', 'मिट्टी प्रकार', 'माती प्रकार', appProvider.currentLanguage),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      items: const [
                        'sandy',
                        'loamy',
                        'clay',
                      ].map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
                      onChanged: (v) => setModal(() => soil = v ?? soil),
                    ),
                    const SizedBox(height: 12),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(
                        _getLocalized('Mulching used', 'मल्चिंग', 'मल्चिंग', appProvider.currentLanguage),
                        style: GoogleFonts.outfit(fontWeight: FontWeight.w600),
                      ),
                      value: mulching,
                      onChanged: (v) => setModal(() => mulching = v),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () async {
                          final area = double.tryParse(areaCtrl.text) ?? 1000;
                          final trees = int.tryParse(treesCtrl.text) ?? 50;
                          await provider.setFarmProfileAsync(
                            FarmProfile(
                              areaSqft: area,
                              treeCount: trees,
                              averageTreeAge: age,
                              soilType: soil,
                              location: location,
                              mulching: mulching,
                            ),
                          );
                          await provider.refreshLiveRecommendation(force: true);
                          if (mounted) Navigator.pop(ctx);
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF2D5A27),
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                          elevation: 0,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                        child: Text(
                          _getLocalized('Save & get recommendation', 'सेव करें', 'सेव करात', appProvider.currentLanguage),
                          style: GoogleFonts.outfit(fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        );
      },
    );
  }

  Widget _buildRecommendationCard(
    AppProvider appProvider,
    WaterTrackerProvider provider,
    FarmProfile profile,
    WaterRecommendation? rec,
    LiveWeatherSnapshot? live,
  ) {
    final shouldSkip = rec?.shouldSkipIrrigation ?? false;
    final title = shouldSkip
        ? _getLocalized('Skip irrigation today', 'आज सिंचाई न करें', 'आयज सिंचन नाका', appProvider.currentLanguage)
        : _getLocalized('Irrigation recommendation', 'सिंचाई सलाह', 'सिंचन सल्लो', appProvider.currentLanguage);

    final subtitle = '${profile.location}, Goa • ${profile.treeCount} trees';

    Color border = const Color(0xFF4A90D9);
    Color fill = const Color(0xFF4A90D9).withValues(alpha: 0.08);
    if (shouldSkip) {
      border = const Color(0xFF2D6A39);
      fill = const Color(0xFF2D6A39).withValues(alpha: 0.08);
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: fill,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: border.withValues(alpha: 0.35)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(shouldSkip ? Icons.umbrella : Icons.water_drop, color: border),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.grey[900]),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: GoogleFonts.manrope(fontSize: 12, color: Colors.grey[700]),
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: () => provider.refreshLiveRecommendation(force: true),
                icon: const Icon(Icons.refresh),
              ),
            ],
          ),
          const SizedBox(height: 10),
          if (!shouldSkip)
            Row(
              children: [
                Expanded(
                  child: _miniStat(
                    label: _getLocalized('Water today', 'आज पानी', 'आयज उदक', appProvider.currentLanguage),
                    value: rec?.litersPerTreeMin == null
                        ? '--'
                        : '${rec!.litersPerTreeMin!.toStringAsFixed(0)}–${rec.litersPerTreeMax!.toStringAsFixed(0)} L/tree',
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _miniStat(
                    label: _getLocalized('Best time', 'समय', 'वेळ', appProvider.currentLanguage),
                    value: rec?.bestTimeWindow ?? '--',
                  ),
                ),
              ],
            )
          else
            _miniStat(
              label: _getLocalized('Rain next 24h', 'अगले 24h बारिश', 'पयली 24h पावस', appProvider.currentLanguage),
              value: rec?.next24hRainMm == null ? '--' : '${rec!.next24hRainMm!.toStringAsFixed(1)} mm',
            ),
          const SizedBox(height: 10),
          if (live != null)
            Text(
              _getAlertText(appProvider, live, rec),
              style: GoogleFonts.manrope(fontSize: 12, height: 1.4, color: Colors.grey[800]),
            ),
          if ((rec?.reason ?? '').isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              rec!.reason!,
              style: GoogleFonts.manrope(fontSize: 12, height: 1.35, color: Colors.grey[700]),
            ),
          ],
        ],
      ),
    );
  }

  String _getAlertText(AppProvider appProvider, LiveWeatherSnapshot live, WaterRecommendation? rec) {
    final next24 = rec?.next24hRainMm ?? 0;
    if (next24 >= 10) {
      return _getLocalized(
        'Heavy rain expected. Avoid irrigation and check drainage.',
        'भारी बारिश की संभावना। सिंचाई न करें और निकासी देखें।',
        'चड पावस येता. सिंचन नाका, निकास तपासात.',
        appProvider.currentLanguage,
      );
    }
    if (live.temperature >= 35) {
      return _getLocalized(
        'Heatwave conditions. Water early morning and consider mulching.',
        'गर्मी ज्यादा है। सुबह जल्दी पानी दें और मल्चिंग करें।',
        'चड उणेचो ताप. सकाळी उदक दियात आनी मल्चिंग करात.',
        appProvider.currentLanguage,
      );
    }
    if (live.humidity >= 85) {
      return _getLocalized(
        'High humidity. Overwatering can increase fungal risk.',
        'नमी ज्यादा है। ज्यादा पानी देने से फंगस का खतरा।',
        'आर्दता चड. चड उदक दिल्यार फंगस धोको वाडटा.',
        appProvider.currentLanguage,
      );
    }
    return _getLocalized(
      'Based on live weather + 7-day forecast.',
      'लाइव मौसम और 7-दिन पूर्वानुमान के आधार पर।',
      'लाइव weather आणि 7 दिसांच्या अंदाजावर आधारू.',
      appProvider.currentLanguage,
    );
  }

  Widget _miniStat({required String label, required String value}) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: GoogleFonts.manrope(fontSize: 11, color: Colors.grey[700])),
          const SizedBox(height: 4),
          Text(value, style: GoogleFonts.outfit(fontSize: 14, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _buildQuickLogRow(AppProvider appProvider, WaterTrackerProvider provider) {
    return Row(
      children: [
        Expanded(
          child: ElevatedButton.icon(
            onPressed: () async {
              await provider.quickLogLitersPerTree(20);
              await provider.refreshLiveRecommendation(force: true);
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(_getLocalized('Logged: 20 L/tree', 'लॉग: 20 L/पेड़', 'नोंद: 20 L/झाड', appProvider.currentLanguage))),
                );
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF4A90D9),
              foregroundColor: Colors.white,
              elevation: 0,
              padding: const EdgeInsets.symmetric(vertical: 12),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            ),
            icon: const Icon(Icons.water_drop),
            label: Text('20 L/tree', style: GoogleFonts.outfit(fontWeight: FontWeight.bold)),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: ElevatedButton.icon(
            onPressed: () async {
              await provider.quickLogDripHours(2);
              await provider.refreshLiveRecommendation(force: true);
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(_getLocalized('Logged: drip 2h', 'लॉग: ड्रिप 2h', 'नोंद: ड्रिप 2h', appProvider.currentLanguage))),
                );
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFF4A900),
              foregroundColor: Colors.white,
              elevation: 0,
              padding: const EdgeInsets.symmetric(vertical: 12),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            ),
            icon: const Icon(Icons.timelapse),
            label: Text('Drip 2h', style: GoogleFonts.outfit(fontWeight: FontWeight.bold)),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: ElevatedButton.icon(
            onPressed: () async {
              await provider.quickLogSkipToday();
              await provider.refreshLiveRecommendation(force: true);
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(_getLocalized('Logged: skipped', 'लॉग: छोड़ा', 'नोंद: नाका', appProvider.currentLanguage))),
                );
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF2D6A39),
              foregroundColor: Colors.white,
              elevation: 0,
              padding: const EdgeInsets.symmetric(vertical: 12),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            ),
            icon: const Icon(Icons.do_not_disturb_on),
            label: Text('Skip', style: GoogleFonts.outfit(fontWeight: FontWeight.bold)),
          ),
        ),
      ],
    );
  }

  Widget _buildRainForecastCard(AppProvider appProvider, WaterRecommendation rec) {
    final list = rec.next7DaysRain ?? const <DailyRainForecast>[];
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.cloud, color: Color(0xFF4A90D9)),
              const SizedBox(width: 10),
              Text(
                _getLocalized('7-day rainfall forecast', '7-दिन बारिश', '7 दिस पावस', appProvider.currentLanguage),
                style: GoogleFonts.outfit(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ...list.take(7).map((d) {
            final day = '${d.date.day}/${d.date.month}';
            final prob = d.precipitationProbability;
            final right = prob == null ? '${d.precipitationMm.toStringAsFixed(1)}mm' : '${d.precipitationMm.toStringAsFixed(1)}mm • $prob%';
            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(day, style: GoogleFonts.manrope(fontSize: 13, color: Colors.grey[800])),
                  Text(right, style: GoogleFonts.outfit(fontSize: 13, fontWeight: FontWeight.w600, color: Colors.grey[900])),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildStreakCard(AppProvider appProvider, WaterTrackerProvider provider) {
    final streak = provider.wateringStreakDays;
    final text = streak <= 0
        ? _getLocalized('No watering streak yet', 'अभी स्ट्रीक नहीं', 'स्ट्रीक नाका', appProvider.currentLanguage)
        : _getLocalized('Watering streak: $streak days', 'स्ट्रीक: $streak दिन', 'स्ट्रीक: $streak दीस', appProvider.currentLanguage);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: const Color(0xFFADF0B1).withValues(alpha: 0.7),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(Icons.local_fire_department, color: Color(0xFF2D6A39)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: GoogleFonts.outfit(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.grey[900]),
            ),
          ),
          TextButton(
            onPressed: () {
              final profile = provider.farmProfile;
              if (profile != null) _showProfileSheet(appProvider, provider);
            },
            child: Text(
              _getLocalized('Edit', 'एडिट', 'बदलात', appProvider.currentLanguage),
              style: GoogleFonts.outfit(fontWeight: FontWeight.bold),
            ),
          )
        ],
      ),
    );
  }

  // Map Perspective Section
  Widget _buildMapPerspective() {
    return Container(
      height: 256,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(40),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          // Background Image
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                image: DecorationImage(
                  image: AssetImage('assets/images/farm.png'),
                  fit: BoxFit.cover,
                ),
              ),
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.05),
                ),
              ),
            ),
          ),
          // Overlay Content
          Positioned(
            bottom: 24,
            left: 24,
            right: 24,
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF8F6).withValues(alpha: 0.9),
                borderRadius: BorderRadius.circular(32),
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.2),
                  width: 1,
                ),
              ),
              child: Row(
                children: [
                  Container(
                    width: 12,
                    height: 12,
                    decoration: BoxDecoration(
                      color: const Color(0xFF7F5600),
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    'Main Grove: North Plot',
                    style: GoogleFonts.manrope(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF2A170F),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMoistureChip(String value, String label) {
    final isSelected = _soilMoisture == value;
    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (selected) {
        setState(() {
          _soilMoisture = value;
        });
      },
      selectedColor: const Color(0xFF4A90D9),
      labelStyle: TextStyle(
        color: isSelected ? Colors.white : Colors.black,
      ),
    );
  }

  Widget _buildLogItem(WaterLog log) {
    final String right;
    if (log.type == WaterLogType.skipped) {
      right = 'Skipped';
    } else if (log.type == WaterLogType.dripHours) {
      right = '${(log.dripHours ?? 0).toStringAsFixed(1)}h';
    } else {
      right = '${log.liters.toStringAsFixed(0)}L';
    }
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF4A90D9).withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            'Day ${log.date.day}/${log.date.month}',
            style: GoogleFonts.outfit(
              fontSize: 14,
              color: Colors.grey[700],
            ),
          ),
          Text(
            right,
            style: GoogleFonts.outfit(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: const Color(0xFF4A90D9),
            ),
          ),
        ],
      ),
    );
  }

  Color _getRecommendationColor(String message) {
    if (message.contains('Overwatering') || message.contains('⚠️')) {
      return Colors.red;
    } else if (message.contains('Enough') || message.contains('✅')) {
      return Colors.green;
    }
    return Colors.orange;
  }

  void _showWaterDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Water Now'),
        content: Text('Would you like to water your orchard now?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Watering initiated!')),
              );
            },
            child: Text('Water'),
          ),
        ],
      ),
    );
  }

  void _showIrrigationDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Irrigation Check'),
        content: Text('All clear! Your orchard irrigation is optimal.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('OK'),
          ),
        ],
      ),
    );
  }

  void _recordWater(WaterTrackerProvider provider) {
    final liters = double.tryParse(_litersController.text) ?? 0;
    final area = double.tryParse(_areaController.text) ?? 100;
    
    if (liters <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter valid liters')),
      );
      return;
    }
    
    final log = WaterLog(
      id: const Uuid().v4(),
      date: DateTime.now(),
      liters: liters,
      areaSqft: area,
      treeAge: _treeAge,
      soilMoisture: _soilMoisture,
      rainfall: _rainfall,
    );
    
    provider.addWaterLog(log);
    
    provider.calculateWaterNeed(
      areaSqft: area,
      treeAge: _treeAge,
      soilMoisture: _soilMoisture,
      rainfall: _rainfall,
      waterGiven: liters,
    );
    
    _litersController.clear();
    
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Water usage recorded!')),
    );
  }

  String _getLocalized(String en, String hi, String kok, String lang) {
    switch (lang) {
      case 'hi':
        return hi;
      case 'kok':
        return kok;
      default:
        return en;
    }
  }

  @override
  void dispose() {
    _litersController.dispose();
    _areaController.dispose();
    super.dispose();
  }
}
