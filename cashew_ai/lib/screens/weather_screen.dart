import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;

const Map<String, List<double>> _goaCoords = {
  'Verna':     [15.3787, 73.9539],
  'Ponda':     [15.4037, 74.0147],
  'Panaji':    [15.4989, 73.8278],
  'Mapusa':    [15.5937, 73.8093],
  'Margao':    [15.2832, 73.9862],
  'Bicholim':  [15.5967, 73.9536],
  'Quepem':    [15.2127, 74.0769],
  'Canacona':  [15.0131, 74.0668],
  'Pernem':    [15.7241, 73.7958],
  'Sanguem':   [15.2280, 74.1493],
};

class WeatherData {
  final double temperature;
  final double feelsLike;
  final double humidity;
  final double windSpeed;
  final double rainfall;
  final String condition;
  final bool isOffline;

  WeatherData({
    required this.temperature,
    required this.feelsLike,
    required this.humidity,
    required this.windSpeed,
    required this.rainfall,
    required this.condition,
    this.isOffline = false,
  });

  String get humidityStatus {
    if (humidity < 50) return 'Low';
    if (humidity < 75) return 'Optimal';
    return 'High';
  }

  String get windStatus {
    if (windSpeed < 10) return 'Low';
    if (windSpeed < 25) return 'Moderate';
    return 'High';
  }

  double get rainProbability => (rainfall * 10).clamp(0, 100);
}

Future<WeatherData> fetchWeather(String location) async {
  final coords = _goaCoords[location] ?? _goaCoords['Verna']!;
  final lat = coords[0], lon = coords[1];

  final url = Uri.parse(
    'https://api.open-meteo.com/v1/forecast'
    '?latitude=$lat&longitude=$lon'
    '&current=temperature_2m,apparent_temperature,relative_humidity_2m,'
    'precipitation,wind_speed_10m,weather_code'
    '&timezone=Asia/Kolkata',
  );

  try {
    final response = await http.get(url).timeout(const Duration(seconds: 10));
    if (response.statusCode == 200) {
      final json = jsonDecode(response.body);
      final c = json['current'] as Map<String, dynamic>;
      final code = (c['weather_code'] ?? 0) as int;
      return WeatherData(
        temperature: (c['temperature_2m'] ?? 31).toDouble(),
        feelsLike: (c['apparent_temperature'] ?? 33).toDouble(),
        humidity: (c['relative_humidity_2m'] ?? 70).toDouble(),
        windSpeed: (c['wind_speed_10m'] ?? 8).toDouble(),
        rainfall: (c['precipitation'] ?? 0).toDouble(),
        condition: _wmoToCondition(code),
      );
    }
  } catch (_) {}

  return WeatherData(
    temperature: 31,
    feelsLike: 33,
    humidity: 72,
    windSpeed: 8,
    rainfall: 0,
    condition: 'Mostly Sunny',
    isOffline: true,
  );
}

String _wmoToCondition(int code) {
  if (code == 0) return 'Clear Sky';
  if (code <= 3) return 'Partly Cloudy';
  if (code <= 49) return 'Foggy';
  if (code <= 59) return 'Drizzle';
  if (code <= 69) return 'Rainy';
  if (code <= 79) return 'Snowy';
  if (code <= 82) return 'Heavy Rain';
  if (code <= 99) return 'Thunderstorm';
  return 'Mostly Sunny';
}

IconData _conditionIcon(String condition) {
  if (condition.contains('Rain') || condition.contains('Drizzle')) {
    return Icons.grain;
  }
  if (condition.contains('Cloud') || condition.contains('Foggy')) {
    return Icons.cloud;
  }
  if (condition.contains('Thunder')) return Icons.thunderstorm;
  return Icons.wb_sunny;
}

class WeatherScreen extends StatefulWidget {
  const WeatherScreen({super.key});

  @override
  State<WeatherScreen> createState() => _WeatherScreenState();
}

class _WeatherScreenState extends State<WeatherScreen> {
  String _location = 'Verna';
  WeatherData? _weather;
  bool _loading = true;

  final List<String> _locations = _goaCoords.keys.toList();

  @override
  void initState() {
    super.initState();
    _fetch();
  }

  Future<void> _fetch() async {
    setState(() => _loading = true);
    final data = await fetchWeather(_location);
    if (mounted) setState(() { _weather = data; _loading = false; });
  }

  @override
  Widget build(BuildContext context) {
    final w = _weather;

    return Scaffold(
      backgroundColor: const Color(0xFFFDF6F0),
      appBar: AppBar(
        backgroundColor: const Color(0xFF2D5A27),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text('Weather',
            style: GoogleFonts.outfit(
                fontWeight: FontWeight.bold, color: Colors.white)),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white),
            onPressed: _fetch,
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(children: [
          Container(
            margin: const EdgeInsets.only(bottom: 20),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            decoration: BoxDecoration(
              color: const Color(0xFFFFE9E2),
              borderRadius: BorderRadius.circular(16),
            ),
            child: DropdownButton<String>(
              value: _location,
              isExpanded: true,
              underline: const SizedBox(),
              icon: const Icon(Icons.location_on, color: Color(0xFF7F5600)),
              items: _locations.map((l) => DropdownMenuItem(
                value: l,
                child: Text('$l, Goa',
                    style: GoogleFonts.manrope(fontSize: 15)),
              )).toList(),
              onChanged: (v) {
                if (v != null && v != _location) {
                  setState(() => _location = v);
                  _fetch();
                }
              },
            ),
          ),
          Container(
            padding: const EdgeInsets.all(32),
            decoration: BoxDecoration(
              color: const Color(0xFFF4A900),
              borderRadius: BorderRadius.circular(40),
              boxShadow: [BoxShadow(
                color: const Color(0xFF7F5600).withValues(alpha: 0.2),
                blurRadius: 20, offset: const Offset(0, 8),
              )],
            ),
            child: _loading
                ? const SizedBox(
                    height: 160,
                    child: Center(child: CircularProgressIndicator(
                        color: Colors.white)),
                  )
                : Column(children: [
                    const SizedBox(height: 8),
                    Text(_location,
                        style: GoogleFonts.manrope(
                            fontSize: 32, fontWeight: FontWeight.w800,
                            color: Colors.white, letterSpacing: -0.5)),
                    const SizedBox(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(children: [
                          Text('${w!.temperature.toStringAsFixed(0)}°',
                              style: GoogleFonts.manrope(
                                  fontSize: 80, fontWeight: FontWeight.w800,
                                  color: Colors.white, letterSpacing: -2)),
                          const SizedBox(width: 16),
                          Column(crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                            Text(w.condition,
                                style: GoogleFonts.manrope(
                                    fontSize: 20, fontWeight: FontWeight.w700,
                                    color: Colors.white)),
                            Text('Feels like ${w.feelsLike.toStringAsFixed(0)}°',
                                style: GoogleFonts.manrope(
                                    fontSize: 14,
                                    color: Colors.white.withValues(alpha: 0.8))),
                          ]),
                        ]),
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(20)),
                          child: Icon(_conditionIcon(w.condition),
                              size: 52, color: Colors.white),
                        ),
                      ],
                    ),
                    if (w.isOffline)
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Text('⚠ Offline — cached data',
                            style: GoogleFonts.manrope(
                                fontSize: 11,
                                color: Colors.white.withValues(alpha: 0.7))),
                      ),
                  ]),
          ).animate().fadeIn(),
          const SizedBox(height: 32),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Agri-Weather Metrics',
                  style: GoogleFonts.manrope(
                      fontSize: 22, fontWeight: FontWeight.w800,
                      color: const Color(0xFF7F5600))),
              const SizedBox(height: 20),
              if (_loading)
                const Center(child: CircularProgressIndicator())
              else
                GridView.count(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisCount: 2,
                  crossAxisSpacing: 16, mainAxisSpacing: 16,
                  childAspectRatio: 1.2,
                  children: [
                    _MetricCard(
                      icon: Icons.water_drop,
                      value: '${w!.humidity.toInt()}%',
                      label: 'Humidity level',
                      badge: w.humidityStatus,
                      badgeGood: w.humidityStatus == 'Optimal',
                    ),
                    _MetricCard(
                      icon: Icons.air,
                      value: '${w.windSpeed.toStringAsFixed(0)} km/h',
                      label: 'Wind Speed',
                      badge: w.windStatus,
                      badgeGood: w.windStatus == 'Low',
                    ),
                    _MetricCard(
                      icon: Icons.grain,
                      value: '${w.rainProbability.toStringAsFixed(0)}%',
                      label: 'Rain Probability',
                      badge: w.rainfall > 0 ? 'Active' : 'Clear',
                      badgeGood: w.rainfall == 0,
                    ),
                    _MetricCard(
                      icon: Icons.thermostat,
                      value: '${w.feelsLike.toStringAsFixed(0)}°C',
                      label: 'Feels Like',
                      badge: w.feelsLike < 35 ? 'Normal' : 'Hot',
                      badgeGood: w.feelsLike < 35,
                    ),
                  ],
                ),
            ],
          ).animate().fadeIn(delay: 200.ms),
          const SizedBox(height: 32),
          if (!_loading && w != null)
            Builder(builder: (_) {
              final goodToSpray =
                  w.windSpeed < 15 && w.rainfall == 0 && w.humidity < 90;
              return Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: goodToSpray
                      ? const Color(0xFFADF0B1)
                      : const Color(0xFFFFDAD7),
                  borderRadius: BorderRadius.circular(32),
                ),
                child: Column(children: [
                  Row(children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(color: Colors.white,
                          borderRadius: BorderRadius.circular(16)),
                      child: Icon(
                        goodToSpray ? Icons.check_circle : Icons.warning_amber,
                        color: goodToSpray
                            ? const Color(0xFF2D6A39)
                            : const Color(0xFF8D131D),
                        size: 32,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                      Text(
                        goodToSpray
                            ? 'Good Window for Spraying'
                            : 'Not Ideal for Spraying',
                        style: GoogleFonts.manrope(
                            fontSize: 18, fontWeight: FontWeight.w700,
                            color: goodToSpray
                                ? const Color(0xFF2D6A39)
                                : const Color(0xFF8D131D)),
                      ),
                      Text(
                        goodToSpray
                            ? 'Low wind and no rain expected. Perfect conditions for pesticide application.'
                            : 'High wind, humidity, or rainfall detected. Wait for better conditions.',
                        style: GoogleFonts.manrope(
                            fontSize: 13, height: 1.4,
                            color: goodToSpray
                                ? const Color(0xFF2D6A39).withValues(alpha: 0.85)
                                : const Color(0xFF8D131D).withValues(alpha: 0.85)),
                      ),
                    ])),
                  ]),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity, height: 56,
                    child: ElevatedButton(
                      onPressed: () =>
                          Navigator.pushNamed(context, '/pest-alerts'),
                      style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF7F5600),
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(32)),
                          elevation: 8),
                      child: Text('View Pest Alerts',
                          style: GoogleFonts.manrope(
                              fontSize: 16, fontWeight: FontWeight.w800)),
                    ),
                  ),
                ]),
              );
            }).animate().fadeIn(delay: 300.ms),
          const SizedBox(height: 32),
          if (!_loading)
            Text(
              w?.isOffline == true
                  ? '⚠ Offline — showing cached data'
                  : '✅ Live data from Open-Meteo · Tap ↻ to refresh',
              style: GoogleFonts.manrope(
                  fontSize: 11,
                  color: const Color(0xFF514533).withValues(alpha: 0.6)),
            ),
          const SizedBox(height: 40),
        ]),
      ),
    );
  }
}

class _MetricCard extends StatelessWidget {
  final IconData icon;
  final String value, label, badge;
  final bool badgeGood;

  const _MetricCard({
    required this.icon,
    required this.value,
    required this.label,
    required this.badge,
    required this.badgeGood,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
          color: const Color(0xFFFFF1EC),
          borderRadius: BorderRadius.circular(24)),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Icon(icon, color: const Color(0xFF7F5600), size: 28),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: badgeGood
                  ? const Color(0xFFADF0B1)
                  : const Color(0xFFFFDAD7),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(badge,
                style: GoogleFonts.manrope(
                    fontSize: 10, fontWeight: FontWeight.w700,
                    color: badgeGood
                        ? const Color(0xFF326F3D)
                        : const Color(0xFF8D131D),
                    letterSpacing: 1.2)),
          ),
        ]),
        const SizedBox(height: 10),
        Flexible(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              style: GoogleFonts.manrope(
                fontSize: 28,
                fontWeight: FontWeight.w800,
                color: const Color(0xFF2A170F),
              ),
            ),
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: GoogleFonts.manrope(
            fontSize: 13,
            color: const Color(0xFF514533),
          ),
        ),
      ],
      ),
    );
  }
}
