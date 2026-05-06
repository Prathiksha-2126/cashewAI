import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';

class VoiceCropDiaryScreen extends StatefulWidget {
  const VoiceCropDiaryScreen({Key? key}) : super(key: key);

  @override
  State<VoiceCropDiaryScreen> createState() => _VoiceCropDiaryScreenState();
}

class _VoiceCropDiaryScreenState extends State<VoiceCropDiaryScreen> {
  int _selectedTab = 2; // DIARY tab
  bool _isRecording = false;

  final Color _creamBg = const Color(0xFFFDF6F0);
  final Color _brownDark = const Color(0xFF3D2914);
  final Color _brownText = const Color(0xFF5C4033);
  final Color _goldAccent = const Color(0xFFC4880B);
  final Color _mintGreen = const Color(0xFFB8E0D2);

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
                color: Colors.amber[200],
              ),
              child: const Center(
                child: Text('👨', style: TextStyle(fontSize: 16)),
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
                  // Title
                  Text(
                    'Kashay Diary',
                    style: GoogleFonts.manrope(
                      fontSize: 24,
                      fontWeight: FontWeight.w600,
                      color: _brownDark,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Diary boroyat / Write your diary',
                    style: GoogleFonts.manrope(
                      fontSize: 13,
                      color: _brownText,
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Voice Recording Card
                  _buildVoiceRecordingCard(),
                  const SizedBox(height: 24),

                  // AI Summary
                  _buildAISummaryCard(),
                  const SizedBox(height: 24),

                  // Recent Entries Header
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Haliche Note (Recent)',
                        style: GoogleFonts.manrope(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: _brownDark,
                        ),
                      ),
                      GestureDetector(
                        onTap: () {},
                        child: Text(
                          'See All',
                          style: GoogleFonts.manrope(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: _goldAccent,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Diary Entries Timeline
                  _buildDiaryEntries(),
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
          BottomNavigationBarItem(icon: Icon(Icons.radar_chart), label: 'RADAR'),
          BottomNavigationBarItem(icon: Icon(Icons.mic), label: 'DIARY'),
          BottomNavigationBarItem(icon: Icon(Icons.school), label: 'SCHEMES'),
        ],
      ),
    );
  }

  Widget _buildVoiceRecordingCard() {
    return Column(
      children: [
        Text(
          'Uloyat (Speak Now)',
          style: GoogleFonts.manrope(
            fontSize: 13,
            fontWeight: FontWeight.w500,
            color: _brownText,
          ),
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            children: [
              GestureDetector(
                onTap: () {
                  setState(() => _isRecording = !_isRecording);
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  width: 120,
                  height: 120,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: _isRecording ? _goldAccent : const Color(0xFFA68B3E),
                    boxShadow: _isRecording
                        ? [
                            BoxShadow(
                              color: _goldAccent.withOpacity(0.3),
                              blurRadius: 20,
                              spreadRadius: 5,
                            ),
                          ]
                        : [],
                  ),
                  child: Transform.scale(
                    scale: _isRecording ? 1.1 : 1.0,
                    child: Icon(
                      Icons.mic,
                      color: Colors.white,
                      size: 48,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                _isRecording ? 'Recording...' : 'Tap to Record',
                style: GoogleFonts.manrope(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: _brownDark,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'CashewAI is listening...',
                style: GoogleFonts.manrope(
                  fontSize: 12,
                  color: _brownText,
                ),
              ),
            ],
          ),
        ),
      ],
    )
        .animate()
        .slideY(begin: 0.2, end: 0)
        .fadeIn();
  }

  Widget _buildAISummaryCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _mintGreen.withOpacity(0.3),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _mintGreen, width: 0.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.auto_awesome, color: Color(0xFF059669)),
              const SizedBox(width: 8),
              Text(
                'SUMMARY / SARANSH',
                style: GoogleFonts.manrope(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.05,
                  color: const Color(0xFF059669),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            'Weekly summary: 2 sprayings logged. The soil in North Grove is moisture-rich.',
            style: GoogleFonts.manrope(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: _brownDark,
              height: 1.6,
            ),
          ),
        ],
      ),
    )
        .animate()
        .slideY(begin: 0.2, end: 0)
        .fadeIn(delay: 100.ms);
  }

  Widget _buildDiaryEntries() {
    final entries = [
      {
        'time': 'TODAY, 10:45 AM',
        'tag': 'AIKAT',
        'title': 'Noticed yellowing on leaf today near East stream.',
        'text': 'Paane halduve jalyat...',
      },
      {
        'time': 'YESTERDAY',
        'tag': 'AIKAT',
        'title': 'Fertilizer applied to 20 trees in Block B.',
        'text': 'Sarem ghatlem...',
      },
    ];

    return Column(
      children: List.generate(entries.length, (idx) {
        final entry = entries[idx];
        return Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: idx == 0
                  ? const Color(0xFFFFE4D6)
                  : const Color(0xFFFFEDE6),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      entry['time'] as String,
                      style: GoogleFonts.manrope(
                        fontSize: 10,
                        fontWeight: FontWeight.w500,
                        letterSpacing: 0.05,
                        color: _brownText,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: const Color(0xFFDEB887).withOpacity(0.2),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        '▶ ${entry['tag']}',
                        style: GoogleFonts.manrope(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF8B6914),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  entry['title'] as String,
                  style: GoogleFonts.manrope(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: _brownDark,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  entry['text'] as String,
                  style: GoogleFonts.manrope(
                    fontSize: 12,
                    color: _brownText,
                  ),
                ),
              ],
            ),
          ),
        );
      }),
    )
        .animate()
        .slideY(begin: 0.2, end: 0)
        .fadeIn(delay: 200.ms);
  }
}
