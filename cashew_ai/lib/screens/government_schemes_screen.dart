import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';

class GovernmentSchemeFinderScreen extends StatefulWidget {
  const GovernmentSchemeFinderScreen({Key? key}) : super(key: key);

  @override
  State<GovernmentSchemeFinderScreen> createState() =>
      _GovernmentSchemeFinderScreenState();
}

class _GovernmentSchemeFinderScreenState
    extends State<GovernmentSchemeFinderScreen> {
  int _selectedTab = 3; // SCHEMES tab
  int _currentQuestion = 0;

  final Color _creamBg = const Color(0xFFFDF6F0);
  final Color _brownDark = const Color(0xFF3D2914);
  final Color _brownText = const Color(0xFF5C4033);
  final Color _peachLight = const Color(0xFFFFE4D6);
  final Color _goldAccent = const Color(0xFFC4880B);
  final Color _successGreen = const Color(0xFF10B981);

  // User selections
  String? _selectedFarmSize;
  String? _selectedFocus;

  final List<Map<String, dynamic>> _questions = [
    {
      'number': 1,
      'title': 'How big is your grove?',
      'options': [
        {'label': 'Small', 'desc': 'Under 2 Hectares'},
        {'label': 'Medium/Large', 'desc': 'Over 2 Hectares'},
      ]
    },
    {
      'number': 2,
      'title': 'What is your primary focus this season?',
      'options': [
        {'label': 'Drip Irrigation & Water', 'icon': '💧'},
        {'label': 'New Sapling Planting', 'icon': '🌱'},
      ]
    },
  ];

  @override
  Widget build(BuildContext context) {
    if (_currentQuestion < _questions.length) {
      return _buildQuestionnaireView();
    } else {
      return _buildResultsView();
    }
  }

  Widget _buildQuestionnaireView() {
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
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header
                  Text(
                    'ASSISTANCE FINDER',
                    style: GoogleFonts.manrope(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.08,
                      color: _brownText,
                    ),
                  ),
                  const SizedBox(height: 12),

                  Text(
                    'Finding help for your farm.',
                    style: GoogleFonts.manrope(
                      fontSize: 24,
                      fontWeight: FontWeight.w600,
                      color: _brownDark,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Answer four simple questions to discover government schemes designed for your grove.',
                    style: GoogleFonts.manrope(
                      fontSize: 13,
                      color: _brownText,
                      height: 1.6,
                    ),
                  ),
                  const SizedBox(height: 32),

                  // Question Card
                  _buildQuestionCard(),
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

  Widget _buildQuestionCard() {
    final question = _questions[_currentQuestion];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '${question['number']}. ${question['title']}',
          style: GoogleFonts.manrope(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: _brownDark,
          ),
        ),
        const SizedBox(height: 20),
        ...((question['options'] as List).map((option) {
          final isSelected = (_currentQuestion == 0 && _selectedFarmSize == option['label']) ||
              (_currentQuestion == 1 && _selectedFocus == option['label']);

          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: GestureDetector(
              onTap: () {
                setState(() {
                  if (_currentQuestion == 0) {
                    _selectedFarmSize = option['label'];
                  } else {
                    _selectedFocus = option['label'];
                  }
                });
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                decoration: BoxDecoration(
                  color: isSelected ? _goldAccent.withOpacity(0.15) : _peachLight,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: isSelected ? _goldAccent : Colors.transparent,
                    width: 2,
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 24,
                      height: 24,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: isSelected ? _goldAccent : Colors.grey[300]!,
                          width: 2,
                        ),
                      ),
                      child: isSelected
                          ? Center(
                              child: Container(
                                width: 12,
                                height: 12,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: _goldAccent,
                                ),
                              ),
                            )
                          : null,
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            option['label'],
                            style: GoogleFonts.manrope(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: _brownDark,
                            ),
                          ),
                          if (option['desc'] != null)
                            Text(
                              option['desc'],
                              style: GoogleFonts.manrope(
                                fontSize: 12,
                                color: _brownText,
                              ),
                            ),
                        ],
                      ),
                    ),
                    if (option['icon'] != null)
                      Text(option['icon'], style: TextStyle(fontSize: 24)),
                  ],
                ),
              ),
            ),
          );
        }).toList()),
        const SizedBox(height: 24),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: (_currentQuestion == 0 && _selectedFarmSize == null) ||
                    (_currentQuestion == 1 && _selectedFocus == null)
                ? null
                : () {
                    setState(() => _currentQuestion++);
                  },
            style: ElevatedButton.styleFrom(
              backgroundColor: _goldAccent,
              disabledBackgroundColor: Colors.grey[300],
              foregroundColor: Colors.white,
              minimumSize: const Size(double.infinity, 48),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: Text(
              'Next',
              style: GoogleFonts.manrope(
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ],
    )
        .animate()
        .slideY(begin: 0.2, end: 0)
        .fadeIn();
  }

  Widget _buildResultsView() {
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
      ),
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Good News Card
                  _buildGoodNewsCard(),
                  const SizedBox(height: 24),

                  // Scheme Cards
                  _buildSchemeCard(
                    'NHM Cashew\nSubsidy',
                    '₹8,500',
                    'National Horticulture\nMission',
                  ),
                  const SizedBox(height: 12),
                  _buildSchemeCard(
                    'CM\'s Farm Power',
                    '₹3,500',
                    'Solar pump installation',
                  ),
                  const SizedBox(height: 24),

                  // Help Section
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: _peachLight,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Need help with the paperwork?',
                          style: GoogleFonts.manrope(
                            fontSize: 13,
                            color: _brownText,
                          ),
                        ),
                        const SizedBox(height: 8),
                        GestureDetector(
                          onTap: () {},
                          child: Text(
                            'Talk to a Scheme Advisor',
                            style: GoogleFonts.manrope(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: _goldAccent,
                              decoration: TextDecoration.underline,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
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

  Widget _buildGoodNewsCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: _brownDark,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '🎉 Good News,\nKrishna!',
            style: GoogleFonts.manrope(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            '₹12,000',
            style: GoogleFonts.manrope(
              fontSize: 28,
              fontWeight: FontWeight.w700,
              color: _goldAccent,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Potential support from 3 eligible schemes.',
            style: GoogleFonts.manrope(
              fontSize: 13,
              color: Colors.white.withOpacity(0.9),
            ),
          ),
        ],
      ),
    )
        .animate()
        .slideY(begin: 0.2, end: 0)
        .fadeIn();
  }

  Widget _buildSchemeCard(String title, String amount, String description) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: _brownDark.withOpacity(0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _brownDark.withOpacity(0.15), width: 1),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.manrope(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: _brownDark,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  description,
                  style: GoogleFonts.manrope(
                    fontSize: 11,
                    color: _brownText,
                  ),
                ),
              ],
            ),
          ),
          Text(
            amount,
            style: GoogleFonts.manrope(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: _goldAccent,
            ),
          ),
        ],
      ),
    );
  }
}
