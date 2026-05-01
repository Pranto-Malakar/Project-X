import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/models.dart';
import '../utils/app_theme.dart';
import '../widgets/common_widgets.dart';

class ViolationDetailScreen extends StatelessWidget {
  final Violation violation;
  final bool isNew;
  const ViolationDetailScreen({super.key, required this.violation, this.isNew = false});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Case ${violation.id}'),
        actions: [
          IconButton(icon: const Icon(Icons.share_outlined), onPressed: () {}),
          IconButton(icon: const Icon(Icons.print_outlined), onPressed: () {}),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Success banner for new violations
            if (isNew) ...[
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppTheme.success.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppTheme.success.withOpacity(0.3)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.check_circle, color: AppTheme.success, size: 24),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Notice Issued Successfully', style: GoogleFonts.rajdhani(
                              color: AppTheme.success, fontSize: 16, fontWeight: FontWeight.w700)),
                          Text('SMS sent to registered owner', style: GoogleFonts.inter(
                              color: AppTheme.success.withOpacity(0.7), fontSize: 12)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
            ],

            // Plate + Status
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                PlateDisplay(violation.plateNumber, fontSize: 18),
                StatusBadge(violation.status),
              ],
            ),
            const SizedBox(height: 16),

            // Violation type card
            _InfoCard(
              children: [
                _InfoRow(label: 'Violation Type', value: violation.type.label,
                    icon: violation.type.icon, valueColor: AppTheme.accent),
                const Divider(color: AppTheme.surfaceLight, height: 20),
                _InfoRow(label: 'Fine Amount', value: 'BDT ${violation.fineAmount}',
                    icon: Icons.currency_exchange, valueColor: AppTheme.accent),
                const Divider(color: AppTheme.surfaceLight, height: 20),
                ConfidenceBar(violation.confidence),
              ],
            ),
            const SizedBox(height: 14),

            // Location & Time
            _InfoCard(
              children: [
                Text('Incident Details', style: GoogleFonts.rajdhani(
                    color: AppTheme.textSecondary, fontSize: 13, letterSpacing: 0.5)),
                const SizedBox(height: 12),
                _InfoRow(label: 'Date & Time',
                    value: violation.timestamp.toString().substring(0, 16),
                    icon: Icons.access_time),
                const SizedBox(height: 10),
                _InfoRow(label: 'Location', value: violation.location, icon: Icons.location_on),
                const SizedBox(height: 10),
                _InfoRow(label: 'GPS Coordinates',
                    value: '${violation.latitude.toStringAsFixed(4)}°N, ${violation.longitude.toStringAsFixed(4)}°E',
                    icon: Icons.gps_fixed),
                const SizedBox(height: 10),
                _InfoRow(label: 'Officer ID', value: violation.officerId, icon: Icons.badge),
              ],
            ),
            const SizedBox(height: 14),

            // Evidence integrity
            _InfoCard(
              children: [
                Row(
                  children: [
                    const Icon(Icons.verified_user, color: AppTheme.success, size: 18),
                    const SizedBox(width: 8),
                    Text('Evidence Integrity', style: GoogleFonts.rajdhani(
                        color: AppTheme.textSecondary, fontSize: 13)),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: AppTheme.success.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text('VERIFIED', style: GoogleFonts.rajdhani(
                          color: AppTheme.success, fontSize: 11, fontWeight: FontWeight.w700)),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                GestureDetector(
                  onTap: () {
                    Clipboard.setData(ClipboardData(text: violation.evidenceHash));
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Hash copied'), backgroundColor: AppTheme.surface));
                  },
                  child: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppTheme.surfaceLight,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.fingerprint, color: AppTheme.textSecondary, size: 16),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'SHA-256: ${violation.evidenceHash}',
                            style: GoogleFonts.robotoMono(color: AppTheme.textSecondary, fontSize: 11),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const Icon(Icons.copy, color: AppTheme.textSecondary, size: 14),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // Actions
            if (violation.status == ViolationStatus.fineIssued || violation.status == ViolationStatus.pending)
              Column(
                children: [
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () => _showAppealDialog(context),
                      icon: const Icon(Icons.gavel, size: 18),
                      label: const Text('FILE APPEAL'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.surfaceLight,
                        foregroundColor: AppTheme.textPrimary,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () => _showPaymentSheet(context),
                      icon: const Icon(Icons.payment, size: 18),
                      label: Text('PAY FINE — BDT ${violation.fineAmount}'),
                    ),
                  ),
                ],
              ),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  void _showAppealDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppTheme.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text('File an Appeal', style: GoogleFonts.rajdhani(color: AppTheme.textPrimary, fontWeight: FontWeight.w700)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Provide a reason for the appeal. A human review will be initiated.',
                style: GoogleFonts.inter(color: AppTheme.textSecondary, fontSize: 13)),
            const SizedBox(height: 14),
            TextField(
              maxLines: 3,
              style: GoogleFonts.inter(color: AppTheme.textPrimary, fontSize: 13),
              decoration: const InputDecoration(hintText: 'State your reason...'),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context),
              child: Text('Cancel', style: GoogleFonts.inter(color: AppTheme.textSecondary))),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Appeal submitted for review'), backgroundColor: AppTheme.surface));
            },
            child: const Text('SUBMIT'),
          ),
        ],
      ),
    );
  }

  void _showPaymentSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppTheme.surface,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Pay Fine', style: GoogleFonts.rajdhani(
                color: AppTheme.textPrimary, fontSize: 22, fontWeight: FontWeight.w700)),
            const SizedBox(height: 4),
            Text('Case ${violation.id}  •  BDT ${violation.fineAmount}',
                style: GoogleFonts.inter(color: AppTheme.textSecondary, fontSize: 13)),
            const SizedBox(height: 20),
            _PaymentOption(icon: Icons.phone_android, label: 'bKash', color: const Color(0xFFE2136E)),
            const SizedBox(height: 10),
            _PaymentOption(icon: Icons.phone_android, label: 'Nagad', color: const Color(0xFFFF6B00)),
            const SizedBox(height: 10),
            _PaymentOption(icon: Icons.credit_card, label: 'Card / Bank Transfer', color: AppTheme.accent),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  final List<Widget> children;
  const _InfoCard({required this.children});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.surfaceLight),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: children),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color? valueColor;

  const _InfoRow({required this.label, required this.value, required this.icon, this.valueColor});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 16, color: AppTheme.textSecondary),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: GoogleFonts.inter(color: AppTheme.textSecondary, fontSize: 11)),
              Text(value, style: GoogleFonts.rajdhani(
                  color: valueColor ?? AppTheme.textPrimary, fontSize: 15, fontWeight: FontWeight.w600)),
            ],
          ),
        ),
      ],
    );
  }
}

class _PaymentOption extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  const _PaymentOption({required this.icon, required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Redirecting to $label...'), backgroundColor: AppTheme.surface));
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: AppTheme.surfaceLight,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Container(
              width: 36, height: 36,
              decoration: BoxDecoration(color: color.withOpacity(0.15), shape: BoxShape.circle),
              child: Icon(icon, color: color, size: 18),
            ),
            const SizedBox(width: 14),
            Text(label, style: GoogleFonts.inter(color: AppTheme.textPrimary, fontSize: 14)),
            const Spacer(),
            const Icon(Icons.chevron_right, color: AppTheme.textSecondary, size: 18),
          ],
        ),
      ),
    );
  }
}
