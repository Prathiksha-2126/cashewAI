import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';

class OutbreakRadarScreen extends StatefulWidget {
  const OutbreakRadarScreen({Key? key}) : super(key: key);

  @override
  State<OutbreakRadarScreen> createState() => _OutbreakRadarScreenState();
}

class _OutbreakRadarScreenState extends State<OutbreakRadarScreen> {
  int _selectedTab = 1; // RADAR tab

  final Color _creamBg = const Color(0xFFFDF6F0);
  final Color _brownDark = const Color(0xFF3D2914);
  final Color _brownText = const Color(0xFF5C4033);
  final Color _urgent = const Color(0xFFF59E0B); // Amber
  final Color _high = const Color(0xFFDC2626); // Red
  final Color _safe = const Color(0xFF10B981); // Green

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _creamBg,
      appBar: AppBar(
        backgroundColor: _creamBg,
        elevation: 0,
        title: Row(
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                image: DecorationImage(
                  image: AssetImage('assets/images/avatar.png'),
                  fit: BoxFit.cover,
                  onError: (_, __) {},
                ),
              ),
              child: Container(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.grey[300],
                ),
                child: Center(
                  child: Text('👨', style: TextStyle(fontSize: 16)),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Text(
              'Golden Hour',
              style: GoogleFonts.manrope(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: _brownDark,
              ),
            ),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(
              child: Text('🚩', style: TextStyle(fontSize: 20)),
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
                  // Alert Message Header
                  _buildAlertHeader(),
                  const SizedBox(height: 16),

                  // Urgent Alert Card
                  _buildUrgentAlertCard(),
                  const SizedBox(height: 20),

                  // Taluka Radar Map
                  _buildTalukaRadarMap(),
                  const SizedBox(height: 20),

                  // Status Row
                  _buildStatusRow(),
                  const SizedBox(height: 20),

                  // Community Info
                  _buildCommunityInfo(),
                  const SizedBox(height: 20),

                  // Expert Help
                  _buildExpertButton(),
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
          BottomNavigationBarItem(
            icon: Icon(Icons.radar_chart),
            label: 'RADAR',
          ),
          BottomNavigationBarItem(icon: Icon(Icons.mic), label: 'DIARY'),
          BottomNavigationBarItem(icon: Icon(Icons.school), label: 'SCHEMES'),
        ],
      ),
    );
  }

  Widget _buildAlertHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Devanand, check your grove.',
          style: GoogleFonts.manrope(
            fontSize: 24,
            fontWeight: FontWeight.w600,
            color: _brownDark,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'The local taluka is seeing pest movement.',
          style: GoogleFonts.manrope(
            fontSize: 14,
            color: _brownText,
          ),
        ),
      ],
    ).animate().slideY(begin: -0.2, end: 0).fadeIn();
  }

  Widget _buildUrgentAlertCard() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: Container(
        color: _urgent,
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.25),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    'URGENT',
                    style: GoogleFonts.manrope(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                      letterSpacing: 0.05,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              'Tea Mosquito Bug\nreported 1.8km from you',
              style: GoogleFonts.manrope(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Spray within 5 days to protect your harvest.',
              style: GoogleFonts.manrope(
                fontSize: 13,
                color: Colors.white.withOpacity(0.9),
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () {},
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF3D2914),
                foregroundColor: Colors.white,
                minimumSize: const Size(double.infinity, 44),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.bug_report),
                  const SizedBox(width: 8),
                  Text(
                    'View Spray Guide',
                    style: GoogleFonts.manrope(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    ).animate().slideY(begin: 0.2, end: 0).fadeIn(delay: 100.ms);
  }

  Widget _buildTalukaRadarMap() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Taluka Radar',
              style: GoogleFonts.manrope(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: _brownDark,
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: _safe.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Container(
                    width: 6,
                    height: 6,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: Color(0xFF10B981),
                    ),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    'Live Updates',
                    style: GoogleFonts.manrope(
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                      color: const Color(0xFF10B981),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: Container(
            height: 200,
            color: const Color(0xFFC8E6C9),
            child: Stack(
              children: [
                // Map background
                Center(
                  child: Icon(
                    Icons.map,
                    size: 48,
                    color: Colors.white.withOpacity(0.3),
                  ),
                ),
                // Active outbreak marker (red)
                Positioned(
                  left: 80,
                  top: 60,
                  child: Container(
                    width: 20,
                    height: 20,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: _high,
                      border: Border.all(color: Colors.white, width: 2),
                    ),
                  ),
                ),
                // High risk marker (amber)
                Positioned(
                  right: 80,
                  top: 50,
                  child: Container(
                    width: 16,
                    height: 16,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: _urgent,
                      border: Border.all(color: Colors.white, width: 2),
                    ),
                  ),
                ),
                // User location (green)
                Positioned(
                  left: 120,
                  top: 120,
                  child: Column(
                    children: [
                      Container(
                        width: 24,
                        height: 24,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: _safe,
                          border: Border.all(color: Colors.white, width: 2),
                        ),
                        child: const Center(
                          child: Text('📍', style: TextStyle(fontSize: 12)),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: Colors.black,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          'Your Grove',
                          style: GoogleFonts.manrope(
                            fontSize: 10,
                            fontWeight: FontWeight.w500,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            _buildLegendItem(_high, 'Active Outbreak'),
            const SizedBox(width: 16),
            _buildLegendItem(_urgent, 'High Risk'),
            const SizedBox(width: 16),
            _buildLegendItem(_safe, 'SAFE Zone'),
          ],
        ),
      ],
    ).animate().slideY(begin: 0.2, end: 0).fadeIn(delay: 200.ms);
  }

  Widget _buildLegendItem(Color color, String label) {
    return Row(
      children: [
        Container(
          width: 8,
          height: 8,
          decoration:
              BoxDecoration(shape: BoxShape.circle, color: color),
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style: GoogleFonts.manrope(
            fontSize: 11,
            color: _brownText,
          ),
        ),
      ],
    );
  }

  Widget _buildStatusRow() {
    return Row(
      children: [
        Expanded(
          child: _buildStatusCard('REPORTS', '12', 'Past 24 hours'),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildStatusCard('STATUS', 'SAFE', 'North Block',
              bgColor: _safe.withOpacity(0.1), textColor: _safe),
        ),
      ],
    ).animate().slideY(begin: 0.2, end: 0).fadeIn(delay: 300.ms);
  }

  Widget _buildStatusCard(
    String label,
    String value,
    String subtitle, {
    Color? bgColor,
    Color? textColor,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      decoration: BoxDecoration(
        color: bgColor ?? const Color(0xFFFFE4D6),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: GoogleFonts.manrope(
              fontSize: 10,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.05,
              color: _brownText,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: GoogleFonts.manrope(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: textColor ?? _brownDark,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            subtitle,
            style: GoogleFonts.manrope(
              fontSize: 10,
              color: _brownText,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCommunityInfo() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFFFE4D6),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'COMMUNITY',
            style: GoogleFonts.manrope(
              fontSize: 10,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.05,
              color: _brownText,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Neighbors are spraying',
            style: GoogleFonts.manrope(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: _brownDark,
            ),
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              // Avatars
              for (int i = 0; i < 3; i++)
                Positioned(
                  child: Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: [Colors.orange, Colors.brown, Colors.amber][i],
                      border: Border.all(color: Colors.white, width: 2),
                    ),
                    child: Center(
                      child: Text(['👨', '👩', '👨'][i],
                          style: TextStyle(fontSize: 14)),
                    ),
                  ),
                ),
              const SizedBox(width: 12),
              Text(
                '8 farmers in Ponda active',
                style: GoogleFonts.manrope(
                  fontSize: 12,
                  color: _brownText,
                ),
              ),
            ],
          ),
        ],
      ),
    ).animate().slideY(begin: 0.2, end: 0).fadeIn(delay: 400.ms);
  }

  Widget _buildExpertButton() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFFFE4D6),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Need help identifying a pest?',
            style: GoogleFonts.manrope(
              fontSize: 12,
              color: _brownText,
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {},
              style: ElevatedButton.styleFrom(
                backgroundColor: _brownDark,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.mic),
                  const SizedBox(width: 8),
                  Text(
                    'Speak to Expert',
                    style: GoogleFonts.manrope(fontWeight: FontWeight.w600),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
