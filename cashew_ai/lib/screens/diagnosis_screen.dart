import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class DiagnosisScreen extends StatelessWidget {
  const DiagnosisScreen({super.key});

  // Color palette matching the design
  final Color _darkBg = const Color(0xFF1A1A1A);
  final Color _creamBg = const Color(0xFFFDF6F0);
  final Color _peachLight = const Color(0xFFFFE4D6);
  final Color _peachContainer = const Color(0xFFFFEDE6);
  final Color _brownDark = const Color(0xFF3D2914);
  final Color _goldAccent = const Color(0xFFD4A017);
  final Color _darkRed = const Color(0xFF8B0000);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _darkBg,
      body: Column(
        children: [
          // Header - Subhprabhat with profile
          SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Left side - Back button + Tractor icon + Subhprabhat
                  Row(
                    children: [
                      IconButton(
                        icon: Icon(
                          Icons.arrow_back,
                          color: Colors.white,
                          size: 24,
                        ),
                        onPressed: () => Navigator.pop(context),
                      ),
                      const SizedBox(width: 8),
                      Icon(
                        Icons.agriculture,
                        color: _goldAccent,
                        size: 24,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Subhprabhat',
                        style: GoogleFonts.manrope(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                  // Right side - Profile picture
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: _goldAccent,
                        width: 2,
                      ),
                      image: const DecorationImage(
                        image: AssetImage('assets/images/farmer.jpg'),
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Main Image with diagnosis info
          Expanded(
            flex: 5,
            child: Stack(
              fit: StackFit.expand,
              children: [
                // Background image - cashew plant
                Image.asset(
                  'assets/images/diagnosisimg.png',
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(
                    color: const Color(0xFF0D3328),
                    child: Center(
                      child: Icon(
                        Icons.eco,
                        size: 80,
                        color: _goldAccent,
                      ),
                    ),
                  ),
                ),

                // Gradient overlay at bottom for text
                Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.transparent,
                        Colors.transparent,
                        Colors.black.withOpacity(0.7),
                      ],
                      stops: const [0.0, 0.5, 1.0],
                    ),
                  ),
                ),

                // 98% Confident badge
                Positioned(
                  top: 16,
                  right: 20,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(
                      color: _peachContainer,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.verified,
                          color: _goldAccent,
                          size: 16,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          '98% Confident',
                          style: GoogleFonts.manrope(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: _brownDark,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // Safe to work + Detected banner
                Positioned(
                  bottom: 20,
                  left: 20,
                  right: 20,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      // Safe to work text
                      Text(
                        'Safe to work',
                        style: GoogleFonts.manrope(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: Colors.white.withOpacity(0.8),
                        ),
                      ),
                      const SizedBox(height: 8),
                      // Detected banner
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                        decoration: BoxDecoration(
                          color: _peachLight,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          'DETECTED: ANTHRACNOSE',
                          style: GoogleFonts.manrope(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            color: _brownDark,
                            letterSpacing: 1,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Treatment Panel
          Expanded(
            flex: 6,
            child: Container(
              decoration: BoxDecoration(
                color: _darkBg,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
              ),
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(24, 24, 24, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // UPAAY • TREATMENT PLAN
                    Text(
                      'UPAAY • TREATMENT PLAN',
                      style: GoogleFonts.manrope(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.5,
                        color: _goldAccent,
                      ),
                    ),
                    const SizedBox(height: 8),

                    // Kazu Jhadacho Upay
                    Text(
                      'Kazu Jhadacho Upay',
                      style: GoogleFonts.manrope(
                        fontSize: 28,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                        letterSpacing: -0.5,
                      ),
                    ),

                    const SizedBox(height: 24),

                    // Treatment Steps
                    _TreatmentStep(
                      number: 1,
                      title: 'Piddechi panam kadun uddai',
                      description: 'Remove and discard infected leaves immediately to stop spread.',
                      goldAccent: _goldAccent,
                    ),
                    const SizedBox(height: 20),
                    _TreatmentStep(
                      number: 2,
                      title: 'Bordeaux mishran vaprat',
                      description: 'Apply 1% Bordeaux mixture on the affected stems and foliage.',
                      goldAccent: _goldAccent,
                    ),
                    const SizedBox(height: 20),
                    _TreatmentStep(
                      number: 3,
                      title: 'Sanje vellar udak ghalat',
                      description: 'Water the roots only in late evening to maintain moisture without leaf dampness.',
                      goldAccent: _goldAccent,
                    ),

                    const SizedBox(height: 28),

                    // Spray Now Button
                    Container(
                      width: double.infinity,
                      height: 56,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.centerLeft,
                          end: Alignment.centerRight,
                          colors: [
                            const Color(0xFFB8860B),
                            _goldAccent,
                          ],
                        ),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: ElevatedButton.icon(
                        onPressed: () {},
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.transparent,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        icon: const Icon(Icons.sanitizer, size: 20),
                        label: Text(
                          'Spray Now',
                          style: GoogleFonts.manrope(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 12),

                    // Ask more in Konkani Button
                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: ElevatedButton.icon(
                        onPressed: () {},
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF2D2D2D),
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        icon: const Icon(Icons.chat_bubble_outline, size: 18),
                        label: Text(
                          'Ask more in Konkani',
                          style: GoogleFonts.manrope(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Bottom Navigation Bar
          Container(
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
            decoration: BoxDecoration(
              color: _creamBg,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
            ),
            child: SafeArea(
              top: false,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _buildNavItem(Icons.home, 'GHAR', false),
                  _buildNavItem(Icons.waving_hand, 'AATAVNI', true),
                  _buildNavItem(Icons.smart_toy, 'SAATHI', false),
                  _buildNavItem(Icons.storefront, 'BHAV', false),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNavItem(IconData icon, String label, bool isActive) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: isActive
          ? BoxDecoration(
              color: _peachLight,
              borderRadius: BorderRadius.circular(16),
            )
          : null,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            color: isActive ? _brownDark : _brownDark.withOpacity(0.5),
            size: 24,
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: GoogleFonts.manrope(
              fontSize: 11,
              fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
              color: isActive ? _brownDark : _brownDark.withOpacity(0.5),
            ),
          ),
        ],
      ),
    );
  }
}

class _TreatmentStep extends StatelessWidget {
  final int number;
  final String title;
  final String description;
  final Color goldAccent;

  const _TreatmentStep({
    required this.number,
    required this.title,
    required this.description,
    required this.goldAccent,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Number in gold circle
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: goldAccent,
            shape: BoxShape.circle,
          ),
          child: Center(
            child: Text(
              '$number',
              style: GoogleFonts.manrope(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: Colors.white,
              ),
            ),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Konkani title
              Text(
                title,
                style: GoogleFonts.manrope(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 4),
              // English description
              Text(
                description,
                style: GoogleFonts.manrope(
                  fontSize: 13,
                  color: Colors.white.withOpacity(0.6),
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
