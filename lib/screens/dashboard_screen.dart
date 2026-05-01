import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/models.dart';
import '../utils/app_theme.dart';
import '../widgets/common_widgets.dart';
import 'violation_detail_screen.dart';
import 'capture_screen.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final today = mockViolations.where((v) =>
        DateTime.now().difference(v.timestamp).inHours < 24).toList();
    final totalFines = mockViolations.fold(0, (sum, v) => sum + v.fineAmount);

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // App Bar
          SliverAppBar(
            expandedHeight: 130,
            floating: false,
            pinned: true,
            backgroundColor: AppTheme.primary,
            flexibleSpace: FlexibleSpaceBar(
              background: Padding(
                padding: const EdgeInsets.fromLTRB(20, 52, 20, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Good morning,', style: GoogleFonts.inter(
                              color: AppTheme.textSecondary, fontSize: 13)),
                            Text(mockOfficer.name, style: GoogleFonts.rajdhani(
                              color: AppTheme.textPrimary, fontSize: 22, fontWeight: FontWeight.w700)),
                          ],
                        ),
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                              decoration: BoxDecoration(
                                color: AppTheme.success.withOpacity(0.15),
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(color: AppTheme.success.withOpacity(0.4)),
                              ),
                              child: Row(
                                children: [
                                  Container(width: 7, height: 7,
                                    decoration: const BoxDecoration(color: AppTheme.success, shape: BoxShape.circle)),
                                  const SizedBox(width: 5),
                                  Text('ON DUTY', style: GoogleFonts.rajdhani(
                                    color: AppTheme.success, fontSize: 11, fontWeight: FontWeight.w700, letterSpacing: 0.8)),
                                ],
                              ),
                            ),
                            const SizedBox(width: 10),
                            CircleAvatar(
                              radius: 20,
                              backgroundColor: AppTheme.surfaceLight,
                              child: Text(mockOfficer.name[0],
                                style: GoogleFonts.rajdhani(color: AppTheme.accent, fontSize: 18, fontWeight: FontWeight.w700)),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),

          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Quick capture CTA
                  GestureDetector(
                    onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const CaptureScreen())),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [AppTheme.accent, AppTheme.accentDark],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(18),
                        boxShadow: [
                          BoxShadow(color: AppTheme.accent.withOpacity(0.3), blurRadius: 20, offset: const Offset(0, 8))
                        ],
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.camera_alt, color: AppTheme.primary, size: 32),
                          const SizedBox(width: 16),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('CAPTURE VIOLATION', style: GoogleFonts.rajdhani(
                                color: AppTheme.primary, fontSize: 18, fontWeight: FontWeight.w800, letterSpacing: 1)),
                              Text('Tap to open camera & detect', style: GoogleFonts.inter(
                                color: AppTheme.primary.withOpacity(0.7), fontSize: 12)),
                            ],
                          ),
                          const Spacer(),
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: AppTheme.primary.withOpacity(0.2),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.arrow_forward, color: AppTheme.primary, size: 18),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Stats Grid
                  const SectionHeader(title: 'Today\'s Summary'),
                  const SizedBox(height: 14),
                  GridView.count(
                    crossAxisCount: 2,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 1.4,
                    children: [
                      StatCard(label: 'Violations', value: '${today.length}',
                          icon: Icons.warning_amber_rounded, color: AppTheme.warning),
                      StatCard(label: 'Fines Issued', value: '${mockViolations.where((v) => v.status == ViolationStatus.fineIssued).length}',
                          icon: Icons.receipt_long, color: AppTheme.accent),
                      StatCard(label: 'Revenue (BDT)', value: '$totalFines',
                          icon: Icons.currency_exchange, color: AppTheme.success),
                      StatCard(label: 'Pending Review', value: '${mockViolations.where((v) => v.status == ViolationStatus.pending).length}',
                          icon: Icons.hourglass_empty, color: AppTheme.danger),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // Recent violations
                  SectionHeader(
                    title: 'Recent Violations',
                    actionLabel: 'See All',
                    onAction: () {},
                  ),
                  const SizedBox(height: 14),
                  ...mockViolations.take(3).map((v) => ViolationTile(
                    violation: v,
                    onTap: () => Navigator.push(context,
                        MaterialPageRoute(builder: (_) => ViolationDetailScreen(violation: v))),
                  )),

                  const SizedBox(height: 20),
                  // Violation type breakdown
                  const SectionHeader(title: 'Violation Breakdown'),
                  const SizedBox(height: 14),
                  _ViolationBreakdown(),
                  const SizedBox(height: 30),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ViolationBreakdown extends StatelessWidget {
  final types = ViolationType.values;

  @override
  Widget build(BuildContext context) {
    final counts = {for (var t in types) t: mockViolations.where((v) => v.type == t).length};
    final max = counts.values.fold(0, (a, b) => a > b ? a : b);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: types.where((t) => counts[t]! > 0).map((t) {
          final count = counts[t]!;
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Row(
              children: [
                Icon(t.icon, color: AppTheme.accent, size: 16),
                const SizedBox(width: 10),
                SizedBox(
                  width: 110,
                  child: Text(t.label, style: GoogleFonts.inter(color: AppTheme.textSecondary, fontSize: 12)),
                ),
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: max > 0 ? count / max : 0,
                      backgroundColor: AppTheme.surfaceLight,
                      valueColor: const AlwaysStoppedAnimation(AppTheme.accent),
                      minHeight: 8,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Text('$count', style: GoogleFonts.rajdhani(
                  color: AppTheme.textPrimary, fontWeight: FontWeight.w700, fontSize: 16)),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }
}
