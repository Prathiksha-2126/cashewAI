import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../theme/app_theme.dart';
import '../utils/ui_helpers.dart';
import '../services/api_service.dart';

class PestAlertScreen extends StatefulWidget {
  const PestAlertScreen({super.key});

  @override
  State<PestAlertScreen> createState() => _PestAlertScreenState();
}

class _PlanStep {
  final String heading;
  final String body;
  final IconData icon;
  const _PlanStep({required this.heading, required this.body, required this.icon});
}

class _PlanStepTile extends StatelessWidget {
  final _PlanStep step;
  const _PlanStepTile({required this.step});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: AppColors.outlineVariant.withValues(alpha: 0.25),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(step.icon, color: AppColors.primary, size: 18),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  step.heading,
                  style: GoogleFonts.manrope(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: AppColors.onSurface,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  step.body,
                  style: GoogleFonts.manrope(
                    fontSize: 12,
                    height: 1.45,
                    color: AppColors.onSurfaceVariant,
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

class _PestAlertScreenState extends State<PestAlertScreen> {
  String _selectedRegion = 'Ponda';
  PestAlertResult? _data;
  bool _loading = true;

  final List<String> _talukas = [
    'Ponda', 'Panaji', 'Mapusa', 'Margao', 'Bicholim',
    'Quepem', 'Canacona', 'Verna', 'Pernem', 'Sanguem',
  ];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final result = await ApiService.getPestAlert(region: _selectedRegion);
    if (mounted) setState(() { _data = result; _loading = false; });
  }

  void _showActionPlan(PestAlertResult data) {
    final risks = data.activeRisks;
    final title = data.overallRisk == 'HIGH'
        ? 'Immediate Action Plan'
        : data.overallRisk == 'MEDIUM'
            ? 'Preventive Action Plan'
            : 'Monitoring Plan';

    final List<_PlanStep> steps = [];

    if (risks.isNotEmpty) {
      for (final r in risks.take(3)) {
        steps.add(_PlanStep(
          heading: r.pest,
          body: r.action.isNotEmpty ? r.action : 'Follow recommended local practice.',
          icon: Icons.sanitizer,
        ));
      }
      steps.add(const _PlanStep(
        heading: 'Timing',
        body: 'Prefer early morning or late evening. Avoid spraying during strong wind or rain.',
        icon: Icons.schedule,
      ));
      steps.add(const _PlanStep(
        heading: 'Safety',
        body: 'Use gloves + mask. Keep children/animals away from sprayed area until dry.',
        icon: Icons.health_and_safety,
      ));
      steps.add(const _PlanStep(
        heading: 'Re-check',
        body: 'Inspect again in 48 hours and refresh this page for updated risk.',
        icon: Icons.refresh,
      ));
    } else {
      steps.add(const _PlanStep(
        heading: 'Scout',
        body: 'Check tender shoots + leaf flush for early signs of pests every 2–3 days.',
        icon: Icons.search,
      ));
      steps.add(const _PlanStep(
        heading: 'Hygiene',
        body: 'Remove and destroy infected plant parts. Keep canopy well ventilated.',
        icon: Icons.eco,
      ));
      steps.add(const _PlanStep(
        heading: 'Refresh',
        body: 'Come back later and refresh for updated weather-based risk.',
        icon: Icons.refresh,
      ));
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              20,
              16,
              20,
              20 + MediaQuery.of(ctx).viewInsets.bottom,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 44,
                    height: 5,
                    decoration: BoxDecoration(
                      color: AppColors.outlineVariant.withValues(alpha: 0.6),
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  title,
                  style: GoogleFonts.manrope(
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                    color: AppColors.onSurface,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '${data.region} • ${data.temperature.toStringAsFixed(1)}°C • ${data.humidity.toInt()}% humidity',
                  style: GoogleFonts.manrope(
                    fontSize: 12,
                    color: AppColors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 14),
                ...steps.map((s) => _PlanStepTile(step: s)),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton.icon(
                    onPressed: () => Navigator.of(ctx).pop(),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: AppColors.onPrimary,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18),
                      ),
                      elevation: 0,
                    ),
                    icon: const Icon(Icons.check_circle_outline),
                    label: Text(
                      'Got it',
                      style: GoogleFonts.manrope(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  _CardConfig _configForRisk(String risk) {
    switch (risk) {
      case 'HIGH':
        return _CardConfig(
          badge: 'Urgent',
          badgeColor: AppColors.error,
          badgeTextColor: AppColors.onError,
          title: 'HIGH RISK — Spray Now',
          backgroundColor: AppColors.errorContainer,
          titleColor: AppColors.onErrorContainer,
          descriptionColor: AppColors.onErrorContainer.withValues(alpha: 0.9),
          icon: Icons.warning_amber_rounded,
          iconColor: AppColors.error,
          buttonColor: AppColors.error,
          buttonText: 'View Action Plan',
          buttonIcon: Icons.sanitizer,
        );
      case 'MEDIUM':
        return _CardConfig(
          badge: 'Warning',
          badgeColor: AppColors.primary,
          badgeTextColor: AppColors.onPrimary,
          title: 'MEDIUM RISK — Watch Closely',
          backgroundColor: AppColors.surfaceContainerHighest,
          titleColor: AppColors.onPrimaryContainer,
          descriptionColor: AppColors.onPrimaryContainer.withValues(alpha: 0.9),
          icon: Icons.visibility,
          iconColor: AppColors.primary,
          buttonColor: AppColors.primary,
          buttonText: 'Start Inspection',
          buttonIcon: Icons.search,
        );
      default:
        return _CardConfig(
          badge: 'Safe',
          badgeColor: AppColors.secondary,
          badgeTextColor: AppColors.onSecondary,
          title: 'LOW RISK — All Clear',
          backgroundColor: AppColors.secondaryContainer,
          titleColor: AppColors.onSecondaryContainer,
          descriptionColor: AppColors.onSecondaryContainer.withValues(alpha: 0.9),
          icon: Icons.verified,
          iconColor: AppColors.secondary,
          buttonColor: AppColors.secondary,
          buttonText: 'Log Observations',
          buttonIcon: Icons.edit_note,
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.onSurface),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Pest Alerts',
          style: GoogleFonts.manrope(
            fontSize: 20, fontWeight: FontWeight.w800,
            color: AppColors.onSurface,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: AppColors.onSurface),
            onPressed: _load,
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _load,
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 100),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceContainerLow,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                            color: AppColors.outlineVariant.withValues(alpha: 0.3)),
                      ),
                      child: DropdownButton<String>(
                        value: _selectedRegion,
                        isExpanded: true,
                        underline: const SizedBox(),
                        icon: const Icon(Icons.location_on_outlined),
                        items: _talukas.map((t) => DropdownMenuItem(
                          value: t,
                          child: Text('$t, Goa',
                              style: GoogleFonts.manrope(fontSize: 15)),
                        )).toList(),
                        onChanged: (v) {
                          if (v != null && v != _selectedRegion) {
                            setState(() => _selectedRegion = v);
                            _load();
                          }
                        },
                      ),
                    ),
                    const SizedBox(height: 24),
                    if (_loading)
                      const Center(
                        child: Padding(
                          padding: EdgeInsets.all(48),
                          child: CircularProgressIndicator(),
                        ),
                      )
                    else if (_data != null) ...[
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 12),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceContainerLow,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
                            _WeatherChip(
                                icon: Icons.thermostat,
                                label: '${_data!.temperature.toStringAsFixed(1)}°C',
                                sub: 'Temp'),
                            _WeatherChip(
                                icon: Icons.water_drop,
                                label: '${_data!.humidity.toInt()}%',
                                sub: 'Humidity'),
                            _WeatherChip(
                                icon: Icons.grain,
                                label: '${_data!.rainfall.toStringAsFixed(1)}mm',
                                sub: 'Rainfall'),
                            _WeatherChip(
                                icon: Icons.bug_report,
                                label: '${_data!.affectedMicrozones}',
                                sub: 'Zones'),
                          ],
                        ),
                      ).animate().fadeIn(duration: 400.ms),
                      const SizedBox(height: 20),
                      Builder(builder: (_) {
                        final cfg = _configForRisk(_data!.overallRisk);
                        final topThreats = _data!.activeRisks.isEmpty
                            ? 'No active threats detected'
                            : _data!.activeRisks.map((r) => r.pest).join(', ');
                        final action = _data!.activeRisks.isEmpty
                            ? 'Continue routine monitoring.'
                            : _data!.activeRisks.first.action;
                        final description =
                            '${_data!.alertMessage}\n\nTop threats: $topThreats\n\nAction: $action';

                        return _PestCard(
                          badge: cfg.badge,
                          badgeColor: cfg.badgeColor,
                          badgeTextColor: cfg.badgeTextColor,
                          title: cfg.title,
                          description: description,
                          backgroundColor: cfg.backgroundColor,
                          titleColor: cfg.titleColor,
                          descriptionColor: cfg.descriptionColor,
                          icon: cfg.icon,
                          iconColor: cfg.iconColor,
                          buttonColor: cfg.buttonColor,
                          buttonText: cfg.buttonText,
                          buttonIcon: cfg.buttonIcon,
                          onButton: () {
                            final d = _data;
                            if (d != null) _showActionPlan(d);
                          },
                        ).animate(delay: 200.ms)
                            .slideX(begin: -0.2, end: 0, duration: 600.ms)
                            .fadeIn(duration: 500.ms);
                      }),
                      const SizedBox(height: 16),
                      if (_data!.activeRisks.length > 1)
                        ...List.generate(
                          (_data!.activeRisks.length - 1).clamp(0, 2),
                          (i) {
                            final risk = _data!.activeRisks[i + 1];
                            final cfg = _configForRisk(risk.riskLevel);
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 16),
                              child: _PestCard(
                                badge: risk.riskLevel,
                                badgeColor: cfg.badgeColor,
                                badgeTextColor: cfg.badgeTextColor,
                                title: risk.pest,
                                description: risk.action,
                                backgroundColor: cfg.backgroundColor,
                                titleColor: cfg.titleColor,
                                descriptionColor: cfg.descriptionColor,
                                icon: cfg.icon,
                                iconColor: cfg.iconColor,
                                buttonColor: cfg.buttonColor,
                                buttonText: 'View Details',
                                buttonIcon: Icons.info_outline,
                                onButton: () {},
                              ).animate(delay: Duration(milliseconds: 400 + i * 200))
                                  .slideX(begin: -0.2, end: 0, duration: 600.ms)
                                  .fadeIn(duration: 500.ms),
                            );
                          },
                        ),
                      if (_data!.activeRisks.isEmpty)
                        _PestCard(
                          badge: 'Safe',
                          badgeColor: AppColors.secondary,
                          badgeTextColor: AppColors.onSecondary,
                          title: 'All Clear in $_selectedRegion',
                          description:
                              'No active pest threats detected. Weather conditions are favourable for cashew growth. Keep monitoring every 6 hours.',
                          backgroundColor: AppColors.secondaryContainer,
                          titleColor: AppColors.onSecondaryContainer,
                          descriptionColor:
                              AppColors.onSecondaryContainer.withValues(alpha: 0.9),
                          icon: Icons.verified,
                          iconColor: AppColors.secondary,
                          buttonColor: AppColors.secondary,
                          buttonText: 'Log Observations',
                          buttonIcon: Icons.edit_note,
                          onButton: () {},
                        ).animate(delay: 200.ms)
                            .slideX(begin: -0.2, end: 0, duration: 600.ms)
                            .fadeIn(duration: 500.ms),
                      const SizedBox(height: 12),
                      Center(
                        child: Text(
                          _data!.isOffline
                              ? '⚠ Offline — cached data shown'
                              : '🔄 Live data · refreshes every 6 hrs · Pull to refresh',
                          style: GoogleFonts.manrope(
                              fontSize: 11,
                              color: AppColors.onSurfaceVariant.withValues(alpha: 0.6)),
                        ),
                      ),
                    ],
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

class _CardConfig {
  final String badge, title, buttonText;
  final Color badgeColor, badgeTextColor, backgroundColor,
      titleColor, descriptionColor, iconColor, buttonColor;
  final IconData icon, buttonIcon;

  _CardConfig({
    required this.badge, required this.title, required this.buttonText,
    required this.badgeColor, required this.badgeTextColor,
    required this.backgroundColor, required this.titleColor,
    required this.descriptionColor, required this.iconColor,
    required this.buttonColor, required this.icon, required this.buttonIcon,
  });
}

class _WeatherChip extends StatelessWidget {
  final IconData icon;
  final String label, sub;
  const _WeatherChip({required this.icon, required this.label, required this.sub});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, size: 18, color: AppColors.primary),
        const SizedBox(height: 4),
        Text(label, style: GoogleFonts.manrope(
            fontSize: 14, fontWeight: FontWeight.w800,
            color: AppColors.onSurface)),
        Text(sub, style: GoogleFonts.manrope(
            fontSize: 10, color: AppColors.onSurfaceVariant)),
      ],
    );
  }
}

class _PestCard extends StatefulWidget {
  final String badge, title, description, buttonText;
  final Color badgeColor, badgeTextColor, backgroundColor,
      titleColor, descriptionColor, iconColor, buttonColor;
  final IconData icon, buttonIcon;
  final VoidCallback onButton;

  const _PestCard({
    required this.badge, required this.badgeColor, required this.badgeTextColor,
    required this.title, required this.description,
    required this.backgroundColor, required this.titleColor,
    required this.descriptionColor, required this.icon, required this.iconColor,
    required this.buttonColor, required this.buttonText,
    required this.buttonIcon, required this.onButton,
  });

  @override
  State<_PestCard> createState() => _PestCardState();
}

class _PestCardState extends State<_PestCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 100),
        lowerBound: 0, upperBound: 0.05);
    _scale = Tween<double>(begin: 1.0, end: 0.97).animate(_ctrl);
  }

  @override
  void dispose() { _ctrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return ScaleTransition(
      scale: _scale,
      child: GestureDetector(
        onTapDown: (_) => _ctrl.forward(),
        onTapUp: (_) => _ctrl.reverse(),
        onTapCancel: () => _ctrl.reverse(),
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
              color: widget.backgroundColor,
              borderRadius: BorderRadius.circular(32)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 5),
                      decoration: BoxDecoration(
                          color: widget.badgeColor,
                          borderRadius: BorderRadius.circular(50)),
                      child: Text(widget.badge,
                          style: GoogleFonts.manrope(
                              fontSize: 11, fontWeight: FontWeight.w700,
                              letterSpacing: 1.5,
                              color: widget.badgeTextColor)),
                    ),
                    const SizedBox(height: 8),
                    SizedBox(
                      width: MediaQuery.of(context).size.width * 0.55,
                      child: Text(widget.title,
                          style: GoogleFonts.manrope(
                              fontSize: 20, fontWeight: FontWeight.w900,
                              color: widget.titleColor, height: 1.1)),
                    ),
                  ]),
                  Icon(widget.icon, color: widget.iconColor, size: 44),
                ],
              ),
              const SizedBox(height: 16),
              Text(widget.description,
                  style: GoogleFonts.manrope(
                      fontSize: 14, color: widget.descriptionColor,
                      height: 1.5)),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity, height: 56,
                child: ElevatedButton.icon(
                  onPressed: widget.onButton,
                  style: ElevatedButton.styleFrom(
                      backgroundColor: widget.buttonColor,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20)),
                      elevation: 0),
                  icon: Icon(widget.buttonIcon),
                  label: Text(widget.buttonText,
                      style: GoogleFonts.manrope(
                          fontSize: 15, fontWeight: FontWeight.w700)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
