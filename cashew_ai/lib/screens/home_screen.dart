import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  // Warm color palette matching the design
  final Color _creamBg = const Color(0xFFFDF6F0);
  final Color _peachLight = const Color(0xFFFFE4D6);
  final Color _peachContainer = const Color(0xFFFFEDE6);
  final Color _brownDark = const Color(0xFF3D2914);
  final Color _brownText = const Color(0xFF5C4033);
  final Color _goldAccent = const Color(0xFFD4A017);
  final Color _mintGreen = const Color(0xFFB8E0D2);
  final Color _mintDark = const Color(0xFF2D6A4F);
  final Color _darkRed = const Color(0xFF8B0000);
  final Color _creamYellow = const Color(0xFFFEE5B1);

  @override
  Widget build(BuildContext context) {
    // Get screen size for responsive layout
    final screenWidth = MediaQuery.of(context).size.width;
    final horizontalPadding = screenWidth > 600 ? 32.0 : 20.0;
    
    return Container(
      color: _creamBg,
      child: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.fromLTRB(horizontalPadding, 16, horizontalPadding, 100),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Weather Card with background image
                  _WeatherCard()
                      .animate(delay: const Duration(milliseconds: 150))
                      .slideY(begin: 0.3, end: 0, duration: 600.ms)
                      .fadeIn(duration: 500.ms),

                  const SizedBox(height: 16),

                  // Harvest Gold Alert Card
                  _HarvestAlertCard(
                    peachLight: _peachLight,
                    goldAccent: _goldAccent,
                    brownDark: _brownDark,
                    brownText: _brownText,
                  )
                      .animate(delay: const Duration(milliseconds: 200))
                      .slideY(begin: 0.3, end: 0, duration: 600.ms)
                      .fadeIn(duration: 500.ms),

                  const SizedBox(height: 20),

                  // Bento Grid - 4 cards
                  _BentoGrid(
                    mintGreen: _mintGreen,
                    mintDark: _mintDark,
                    peachLight: _peachLight,
                    darkRed: _darkRed,
                    brownDark: _brownDark,
                    creamYellow: _creamYellow,
                  )
                      .animate(delay: const Duration(milliseconds: 300))
                      .slideY(begin: 0.3, end: 0, duration: 600.ms)
                      .fadeIn(duration: 500.ms),

                  const SizedBox(height: 20),

                  // Farm Summary
                  _FarmSummaryCard(
                    peachContainer: _peachContainer,
                    brownDark: _brownDark,
                    brownText: _brownText,
                    mintDark: _mintDark,
                  )
                      .animate(delay: const Duration(milliseconds: 400))
                      .slideY(begin: 0.3, end: 0, duration: 600.ms)
                      .fadeIn(duration: 500.ms),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _WeatherCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(28),
      child: Container(
        height: 200,
        width: double.infinity,
        decoration: BoxDecoration(
          color: const Color(0xFF1A3A2F),
        ),
        child: Stack(
          fit: StackFit.expand,
          children: [
            // Background image
            Image.asset(
              'assets/images/home.png',
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(
                color: const Color(0xFF1A3A2F),
              ),
            ),
            // Gradient overlay for text readability
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.transparent,
                    Colors.black.withOpacity(0.5),
                  ],
                ),
              ),
            ),
            // Weather content
            Positioned(
              bottom: 20,
              left: 20,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.wb_sunny,
                        color: Colors.amber,
                        size: 28,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '32°C',
                        style: GoogleFonts.manrope(
                          fontSize: 32,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Ponda, North Goa',
                    style: GoogleFonts.manrope(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      color: Colors.white.withOpacity(0.9),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HarvestAlertCard extends StatelessWidget {
  final Color peachLight;
  final Color goldAccent;
  final Color brownDark;
  final Color brownText;

  const _HarvestAlertCard({
    required this.peachLight,
    required this.goldAccent,
    required this.brownDark,
    required this.brownText,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: goldAccent,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: goldAccent.withOpacity(0.3),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          // Hand/wheat icon in peach circle
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: peachLight,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(
              Icons.waving_hand,
              color: brownDark,
              size: 28,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Harvest Gold Alert!',
                  style: GoogleFonts.manrope(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: brownDark,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Powdery Mildew alert! Spray sulphur before 10am.',
                  style: GoogleFonts.manrope(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: brownText,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _BentoGrid extends StatelessWidget {
  final Color mintGreen;
  final Color mintDark;
  final Color peachLight;
  final Color darkRed;
  final Color brownDark;
  final Color creamYellow;

  const _BentoGrid({
    required this.mintGreen,
    required this.mintDark,
    required this.peachLight,
    required this.darkRed,
    required this.brownDark,
    required this.creamYellow,
  });

  @override
  Widget build(BuildContext context) {
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 16,
      crossAxisSpacing: 16,
      childAspectRatio: 1.0,
      children: [
        // Scan Leaf - Mint green -> Scan page
        _BentoCard(
          icon: Icons.center_focus_weak,
          label: 'Scan Leaf',
          backgroundColor: mintGreen,
          foregroundColor: mintDark,
          onTap: () => Navigator.pushNamed(context, '/scan'),
        ),
        // Weather - Peach with brown -> Weather page
        _BentoCard(
          icon: Icons.wb_sunny,
          label: 'Weather',
          backgroundColor: peachLight,
          foregroundColor: brownDark,
          onTap: () => Navigator.pushNamed(context, '/weather'),
        ),
        // Water Tracker - Mint green with dark -> Water Tracker page
        _BentoCard(
          icon: Icons.water_drop,
          label: 'Water Tracker',
          backgroundColor: mintGreen,
          foregroundColor: mintDark,
          onTap: () => Navigator.pushNamed(context, '/water-tracker'),
        ),
        // Ask AI Saathi - Cream yellow with brown -> AI Saathi page
        _BentoCard(
          icon: Icons.smart_toy,
          label: 'Ask AI Saathi',
          backgroundColor: creamYellow,
          foregroundColor: brownDark,
          onTap: () => Navigator.pushNamed(context, '/ai-saathi'),
        ),
        // Forum - Mint green -> Community Forum page
        _BentoCard(
          icon: Icons.forum,
          label: 'Forum',
          backgroundColor: mintGreen,
          foregroundColor: mintDark,
          onTap: () => Navigator.pushNamed(context, '/forum'),
        ),
      ],
    );
  }
}

class _BentoCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color backgroundColor;
  final Color foregroundColor;
  final VoidCallback onTap;

  const _BentoCard({
    required this.icon,
    required this.label,
    required this.backgroundColor,
    required this.foregroundColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(28),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: foregroundColor, size: 44),
            const SizedBox(height: 12),
            Text(
              label,
              textAlign: TextAlign.center,
              style: GoogleFonts.manrope(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: foregroundColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FarmSummaryCard extends StatelessWidget {
  final Color peachContainer;
  final Color brownDark;
  final Color brownText;
  final Color mintDark;

  const _FarmSummaryCard({
    required this.peachContainer,
    required this.brownDark,
    required this.brownText,
    required this.mintDark,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: peachContainer,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'FARM SUMMARY',
            style: GoogleFonts.manrope(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.5,
              color: brownText,
            ),
          ),
          const SizedBox(height: 12),
          Text.rich(
            TextSpan(
              text: 'Your harvest is ',
              style: GoogleFonts.manrope(
                fontSize: 20,
                fontWeight: FontWeight.w600,
                color: brownDark,
                height: 1.4,
              ),
              children: [
                TextSpan(
                  text: '12%',
                  style: GoogleFonts.manrope(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: mintDark,
                  ),
                ),
                TextSpan(
                  text: ' higher',
                  style: GoogleFonts.manrope(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: mintDark,
                  ),
                ),
                TextSpan(
                  text: " than yesterday's projection.",
                  style: GoogleFonts.manrope(
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                    color: brownDark,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
