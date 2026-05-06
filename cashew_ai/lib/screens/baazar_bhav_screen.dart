import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../theme/app_theme.dart';

class BaazarBhavScreen extends StatelessWidget {
  const BaazarBhavScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: AppColors.onSurface),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Market Prices',
          style: GoogleFonts.manrope(
            fontSize: 20,
            fontWeight: FontWeight.w800,
            color: AppColors.onSurface,
          ),
        ),
      ),
      body: Container(
        color: AppColors.background,
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 100),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Today's Best Price Hero
                    _TodayPriceCard()
                      .animate(delay: const Duration(milliseconds: 100))
                      .slideY(begin: 0.3, end: 0, duration: 600.ms)
                      .fadeIn(duration: 500.ms),

                    const SizedBox(height: 28),

                    Text(
                      'Baazar Bhav',
                      style: GoogleFonts.manrope(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: AppColors.onSurface,
                      ),
                    ).animate(delay: const Duration(milliseconds: 200))
                     .slideY(begin: 0.2, end: 0, duration: 500.ms)
                     .fadeIn(duration: 400.ms),

                    const SizedBox(height: 16),

                    // Price cards grid
                    _PriceGrid()
                        .animate(delay: const Duration(milliseconds: 300))
                        .slideY(begin: 0.3, end: 0, duration: 600.ms)
                        .fadeIn(duration: 500.ms),

                    const SizedBox(height: 24),

                    // Market news
                    _MarketNewsCard()
                        .animate(delay: const Duration(milliseconds: 400))
                        .slideY(begin: 0.3, end: 0, duration: 600.ms)
                        .fadeIn(duration: 500.ms),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TodayPriceCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: AppColors.onBackground.withOpacity(0.06),
            blurRadius: 32,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          // Glow blobs
          Stack(
            alignment: Alignment.center,
            children: [
              Positioned(
                top: -20,
                right: -20,
                child: Container(
                  width: 120,
                  height: 120,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.primaryContainer.withOpacity(0.15),
                  ),
                ),
              ),
              Column(
                children: [
                  Text(
                    'MARKET INSIGHT',
                    style: GoogleFonts.manrope(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 2,
                      color: AppColors.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    "Today's Best Price",
                    style: GoogleFonts.manrope(
                      fontSize: 26,
                      fontWeight: FontWeight.w800,
                      color: AppColors.onSurface,
                      letterSpacing: -0.5,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Text(
                        '₹120',
                        style: GoogleFonts.manrope(
                          fontSize: 64,
                          fontWeight: FontWeight.w900,
                          color: AppColors.primary,
                          letterSpacing: -2,
                          height: 1,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        '/kg',
                        style: GoogleFonts.manrope(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          color: AppColors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      color: AppColors.secondaryContainer,
                      borderRadius: BorderRadius.circular(50),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.trending_up,
                            color: AppColors.secondary, size: 18),
                        const SizedBox(width: 6),
                        Text(
                          'Cashew Nut is up by 4% today',
                          style: GoogleFonts.manrope(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: AppColors.onSecondaryContainer,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _PriceGrid extends StatelessWidget {
  final List<_PriceItem> items = const [
    _PriceItem(
      icon: Icons.energy_savings_leaf,
      name: 'Cashew Nut',
      price: '₹120',
      unit: '/kg',
      change: '+₹5.20',
      changeUp: true,
    ),
    _PriceItem(
      icon: Icons.spa,
      name: 'Cashew Apple',
      price: '₹45',
      unit: '/kg',
      change: '-₹1.50',
      changeUp: false,
    ),
    _PriceItem(
      icon: Icons.local_bar,
      name: 'Feni (Bottle)',
      price: '₹450',
      unit: '/unit',
      change: 'Stable',
      changeUp: null,
    ),
  ];

  const _PriceGrid();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: items.map((item) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: _PriceCard(item: item),
      )).toList(),
    );
  }
}

class _PriceItem {
  final IconData icon;
  final String name;
  final String price;
  final String unit;
  final String change;
  final bool? changeUp; // true = up, false = down, null = stable

  const _PriceItem({
    required this.icon,
    required this.name,
    required this.price,
    required this.unit,
    required this.change,
    required this.changeUp,
  });
}

class _PriceCard extends StatelessWidget {
  final _PriceItem item;
  const _PriceCard({required this.item});

  @override
  Widget build(BuildContext context) {
    Color changeColor;
    IconData changeIcon;
    if (item.changeUp == true) {
      changeColor = AppColors.secondary;
      changeIcon = Icons.north_east;
    } else if (item.changeUp == false) {
      changeColor = AppColors.error;
      changeIcon = Icons.south_east;
    } else {
      changeColor = AppColors.onSurfaceVariant;
      changeIcon = Icons.horizontal_rule;
    }

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.outlineVariant.withOpacity(0.15)),
      ),
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: AppColors.primaryContainer.withOpacity(0.2),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(item.icon, color: AppColors.primary, size: 28),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.name,
                  style: GoogleFonts.manrope(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppColors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Text(
                      item.price,
                      style: GoogleFonts.manrope(
                        fontSize: 28,
                        fontWeight: FontWeight.w800,
                        color: AppColors.primary,
                        letterSpacing: -0.5,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      item.unit,
                      style: GoogleFonts.manrope(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: AppColors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Row(
            children: [
              Icon(changeIcon, color: changeColor, size: 16),
              const SizedBox(width: 4),
              Text(
                item.change,
                style: GoogleFonts.manrope(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: changeColor,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MarketNewsCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.outlineVariant.withOpacity(0.25)),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: Container(
              width: 64,
              height: 64,
              color: AppColors.surfaceContainerHighest,
              child: Image.asset(
                'assets/images/cashew.jpg',
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => const Icon(
                  Icons.store,
                  color: AppColors.primary,
                  size: 32,
                ),
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Global demand for Goan Cashews rises by 15%',
                  style: GoogleFonts.manrope(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppColors.onSurface,
                    height: 1.3,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Export quality grades are expected to see a price hike next week.',
                  style: GoogleFonts.manrope(
                    fontSize: 12,
                    color: AppColors.onSurfaceVariant,
                    height: 1.4,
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
