import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';

class TreePassportScreen extends StatefulWidget {
  final String? treeId;
  const TreePassportScreen({Key? key, this.treeId}) : super(key: key);

  @override
  State<TreePassportScreen> createState() => _TreePassportScreenState();
}

class _TreePassportScreenState extends State<TreePassportScreen> {
  int _selectedTab = 0;

  final Color _creamBg = const Color(0xFFFDF6F0);
  final Color _peachLight = const Color(0xFFFFE4D6);
  final Color _brownDark = const Color(0xFF3D2914);
  final Color _brownText = const Color(0xFF5C4033);
  final Color _warn = const Color(0xFFF59E0B);
  final Color _critical = const Color(0xFFDC2626);
  final Color _success = const Color(0xFF10B981);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _creamBg,
      appBar: AppBar(
        backgroundColor: _creamBg,
        elevation: 0,
        title: Text(
          'TREE #12 PASSPORT',
          style: GoogleFonts.manrope(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.08,
            color: _brownDark,
          ),
        ),
        centerTitle: false,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(
              child: Text(
                '🚩',
                style: GoogleFonts.manrope(fontSize: 20),
              ),
            ),
          ),
        ],
      ),
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Tree Identity Card
                  _buildTreeIdentityCard(),
                  const SizedBox(height: 20),

                  // Thikann (Location)
                  _buildLocationCard(),
                  const SizedBox(height: 20),

                  // AI Chodd (Insight)
                  _buildAIChoddCard(),
                  const SizedBox(height: 20),

                  // Itihas (History) header
                  Text(
                    'Itihas (History)',
                    style: GoogleFonts.manrope(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: _brownDark,
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Timeline
                  _buildHistoryTimeline(),
                  const SizedBox(height: 100),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: Colors.white,
        currentIndex: _selectedTab,
        onTap: (index) => setState(() => _selectedTab = index),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.spa), label: 'HEALTH'),
          BottomNavigationBarItem(icon: Icon(Icons.radar), label: 'RADAR'),
          BottomNavigationBarItem(icon: Icon(Icons.mic), label: 'DIARY'),
          BottomNavigationBarItem(icon: Icon(Icons.school), label: 'SCHEMES'),
        ],
      ),
    );
  }

  Widget _buildTreeIdentityCard() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: Container(
        color: Colors.white,
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header with label
            Text(
              'ZADDACHI OLOKH (IDENTITY)',
              style: GoogleFonts.manrope(
                fontSize: 11,
                fontWeight: FontWeight.w500,
                letterSpacing: 0.08,
                color: const Color(0xFF9CA3AF),
              ),
            ),
            const SizedBox(height: 12),

            // Image placeholder
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Container(
                height: 160,
                width: double.infinity,
                color: const Color(0xFFE5E7EB),
                child: Stack(
                  children: [
                    // Mock image
                    Center(
                      child: Icon(
                        Icons.image,
                        size: 48,
                        color: Colors.grey[400],
                      ),
                    ),
                    // Gradient overlay
                    Positioned.fill(
                      child: Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.transparent,
                              Colors.black.withOpacity(0.4),
                            ],
                          ),
                        ),
                      ),
                    ),
                    // Text overlay
                    Positioned(
                      bottom: 16,
                      left: 16,
                      child: Text(
                        'Kaju Zad #12\nBimbli Orchard • Section B',
                        style: GoogleFonts.manrope(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    ).animate().slideY(begin: 0.2, end: 0).fadeIn();
  }

  Widget _buildLocationCard() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Thikann (Location)',
          style: GoogleFonts.manrope(
            fontSize: 11,
            fontWeight: FontWeight.w500,
            letterSpacing: 0.08,
            color: const Color(0xFF9CA3AF),
          ),
        ),
        const SizedBox(height: 8),
        Align(
          alignment: Alignment.topRight,
          child: Text(
            'North Goa',
            style: GoogleFonts.manrope(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: _brownText,
            ),
          ),
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: Container(
            height: 140,
            color: const Color(0xFF4B7C59),
            child: Stack(
              children: [
                // Map placeholder
                Center(
                  child: Icon(
                    Icons.map,
                    size: 32,
                    color: Colors.white.withOpacity(0.3),
                  ),
                ),
                // Pin position
                Positioned(
                  right: 80,
                  top: 70,
                  child: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.9),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.location_on,
                      color: const Color(0xFF4B7C59),
                      size: 24,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    ).animate().slideY(begin: 0.2, end: 0).fadeIn(delay: 100.ms);
  }

  Widget _buildAIChoddCard() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: Container(
        color: _peachLight,
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'AI CHODD (AI INSIGHT)',
              style: GoogleFonts.manrope(
                fontSize: 11,
                fontWeight: FontWeight.w500,
                letterSpacing: 0.08,
                color: const Color(0xFF9CA3AF),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              '"This tree has a recurring issue - check drainage"',
              style: GoogleFonts.manrope(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: _brownDark,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Amchea AI sarkea, hea zaddat udkachon nitt nalo na. Udok thambta tea zagear लागvl (Check) krat.',
              style: GoogleFonts.manrope(
                fontSize: 12,
                color: _brownText,
                height: 1.6,
              ),
            ),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: () {},
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFC4880B),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Text(
                '✓ Done (Zalam)',
                style: GoogleFonts.manrope(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    ).animate().slideY(begin: 0.2, end: 0).fadeIn(delay: 200.ms);
  }

  Widget _buildHistoryTimeline() {
    final entries = [
      ('🌱', 'MARCH 2024', 'HEALTHY', 'Strong Flowering',
          'Zaddak bori fulam ailim. Kherit tras na.', Colors.green),
      ('🔴', 'JUNE 2023', 'CRITICAL', 'Anthracnose 2023',
          'Pausachea vellai Anthracnose\' piddent tras zalo. Upai (Action) ghetti.',
          Colors.red),
      ('💧', 'JANUARY 2023', 'REGULAR', 'Root Treatment',
          'Mullant sarem (Fertilizer) ghatiem.',
          Colors.amber),
    ];

    return Column(
      children: List.generate(entries.length, (idx) {
        final (icon, month, status, title, desc, statusColor) = entries[idx];
        return Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Timeline dot
              Column(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: statusColor.withOpacity(0.2),
                      border: Border.all(color: statusColor, width: 2),
                    ),
                    child: Center(
                      child: Text(icon, style: const TextStyle(fontSize: 18)),
                    ),
                  ),
                  if (idx < entries.length - 1)
                    Container(
                      width: 2,
                      height: 80,
                      color: Colors.grey[300],
                    ),
                ],
              ),
              const SizedBox(width: 16),
              // Content
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          month,
                          style: GoogleFonts.manrope(
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                            letterSpacing: 0.05,
                            color: const Color(0xFF9CA3AF),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: statusColor.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            status,
                            style: GoogleFonts.manrope(
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                              color: statusColor,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      title,
                      style: GoogleFonts.manrope(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: _brownDark,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      desc,
                      style: GoogleFonts.manrope(
                        fontSize: 12,
                        color: _brownText,
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      }),
    );
  }
}
