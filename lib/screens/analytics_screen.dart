import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/models.dart';
import '../utils/app_theme.dart';
import '../widgets/common_widgets.dart';

class AnalyticsScreen extends StatelessWidget {
  const AnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final total = mockViolations.length;
    final paid = mockViolations.where((v) => v.status == ViolationStatus.paid).length;
    final totalRevenue = mockViolations
        .where((v) => v.status == ViolationStatus.paid)
        .fold(0, (s, v) => s + v.fineAmount);
    final pendingRevenue = mockViolations
        .where((v) => v.status != ViolationStatus.paid && v.status != ViolationStatus.dismissed)
        .fold(0, (s, v) => s + v.fineAmount);

    return Scaffold(
      appBar: AppBar(title: const Text('Analytics')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Revenue Cards
            Row(
              children: [
                Expanded(child: _RevenueCard(
                  label: 'Collected', amount: totalRevenue, color: AppTheme.success)),
                const SizedBox(width: 12),
                Expanded(child: _RevenueCard(
                  label: 'Pending', amount: pendingRevenue, color: AppTheme.warning)),
              ],
            ),
            const SizedBox(height: 20),

            // Enforcement rate
            const SectionHeader(title: 'Enforcement Rate'),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppTheme.surface,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Payment Rate', style: GoogleFonts.inter(color: AppTheme.textSecondary, fontSize: 13)),
                      Text('${(paid / total * 100).toStringAsFixed(0)}%',
                          style: GoogleFonts.rajdhani(color: AppTheme.success, fontSize: 20, fontWeight: FontWeight.w700)),
                    ],
                  ),
                  const SizedBox(height: 10),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: LinearProgressIndicator(
                      value: paid / total,
                      backgroundColor: AppTheme.surfaceLight,
                      valueColor: const AlwaysStoppedAnimation(AppTheme.success),
                      minHeight: 10,
                    ),
                  ),
                  const SizedBox(height: 16),
                  // Status breakdown
                  ...ViolationStatus.values.map((s) {
                    final count = mockViolations.where((v) => v.status == s).length;
                    if (count == 0) return const SizedBox.shrink();
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Row(
                        children: [
                          Container(width: 8, height: 8,
                              decoration: BoxDecoration(color: s.color, shape: BoxShape.circle)),
                          const SizedBox(width: 8),
                          Expanded(child: Text(s.label, style: GoogleFonts.inter(
                              color: AppTheme.textSecondary, fontSize: 12))),
                          Text('$count', style: GoogleFonts.rajdhani(
                              color: AppTheme.textPrimary, fontSize: 15, fontWeight: FontWeight.w600)),
                          const SizedBox(width: 8),
                          Text('${(count / total * 100).toStringAsFixed(0)}%',
                              style: GoogleFonts.inter(color: AppTheme.textSecondary, fontSize: 11)),
                        ],
                      ),
                    );
                  }),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Violation type stats
            const SectionHeader(title: 'By Violation Type'),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: AppTheme.surface, borderRadius: BorderRadius.circular(16)),
              child: Column(
                children: ViolationType.values.map((t) {
                  final count = mockViolations.where((v) => v.type == t).length;
                  final revenue = mockViolations.where((v) => v.type == t).fold(0, (s, v) => s + v.fineAmount);
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: Row(
                      children: [
                        Container(
                          width: 36, height: 36,
                          decoration: BoxDecoration(
                            color: AppTheme.accent.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Icon(t.icon, color: AppTheme.accent, size: 18),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(t.label, style: GoogleFonts.inter(
                                  color: AppTheme.textPrimary, fontSize: 13)),
                              Text('BDT $revenue revenue', style: GoogleFonts.inter(
                                  color: AppTheme.textSecondary, fontSize: 11)),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: AppTheme.surfaceLight,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text('$count cases', style: GoogleFonts.rajdhani(
                              color: AppTheme.textPrimary, fontSize: 14, fontWeight: FontWeight.w600)),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 20),

            // Weekly trend (simulated bar chart)
            const SectionHeader(title: 'Weekly Trend'),
            const SizedBox(height: 14),
            _WeeklyChart(),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }
}

class _RevenueCard extends StatelessWidget {
  final String label;
  final int amount;
  final Color color;
  const _RevenueCard({required this.label, required this.amount, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: GoogleFonts.inter(color: AppTheme.textSecondary, fontSize: 12)),
          const SizedBox(height: 6),
          Text('BDT', style: GoogleFonts.inter(color: color.withOpacity(0.7), fontSize: 11)),
          Text('$amount', style: GoogleFonts.rajdhani(
              color: color, fontSize: 24, fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }
}

class _WeeklyChart extends StatelessWidget {
  final days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
  final values = [3, 5, 4, 7, 6, 2, 1];

  @override
  Widget build(BuildContext context) {
    final max = values.fold(0, (a, b) => a > b ? a : b);
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      decoration: BoxDecoration(color: AppTheme.surface, borderRadius: BorderRadius.circular(16)),
      child: Column(
        children: [
          SizedBox(
            height: 120,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: List.generate(days.length, (i) {
                final ratio = max > 0 ? values[i] / max : 0.0;
                final isToday = i == 3;
                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Text('${values[i]}', style: GoogleFonts.rajdhani(
                            color: isToday ? AppTheme.accent : AppTheme.textSecondary,
                            fontSize: 12, fontWeight: FontWeight.w600)),
                        const SizedBox(height: 4),
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 800),
                          height: 90 * ratio,
                          decoration: BoxDecoration(
                            color: isToday ? AppTheme.accent : AppTheme.accent.withOpacity(0.3),
                            borderRadius: const BorderRadius.vertical(top: Radius.circular(6)),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: days.map((d) => Expanded(
              child: Text(d, textAlign: TextAlign.center,
                  style: GoogleFonts.inter(color: AppTheme.textSecondary, fontSize: 11)),
            )).toList(),
          ),
        ],
      ),
    );
  }
}
