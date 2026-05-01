import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/models.dart';
import '../utils/app_theme.dart';
import '../widgets/common_widgets.dart';
import 'login_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // Officer Card
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [AppTheme.surface, AppTheme.surfaceLight],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: AppTheme.accent.withOpacity(0.2)),
              ),
              child: Column(
                children: [
                  Container(
                    width: 70, height: 70,
                    decoration: BoxDecoration(
                      color: AppTheme.accent.withOpacity(0.15),
                      shape: BoxShape.circle,
                      border: Border.all(color: AppTheme.accent, width: 2),
                    ),
                    child: Center(
                      child: Text(mockOfficer.name[0], style: GoogleFonts.rajdhani(
                          color: AppTheme.accent, fontSize: 32, fontWeight: FontWeight.w700)),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(mockOfficer.name, style: GoogleFonts.rajdhani(
                      color: AppTheme.textPrimary, fontSize: 22, fontWeight: FontWeight.w700)),
                  Text(mockOfficer.rank, style: GoogleFonts.inter(color: AppTheme.textSecondary, fontSize: 13)),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _BadgeChip(icon: Icons.badge, label: mockOfficer.badgeNumber),
                      const SizedBox(width: 10),
                      _BadgeChip(icon: Icons.location_city, label: mockOfficer.precinct),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Stats
            const SectionHeader(title: 'My Performance'),
            const SizedBox(height: 14),
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 12, mainAxisSpacing: 12,
              childAspectRatio: 1.4,
              children: [
                StatCard(label: 'Total Cases', value: '${mockViolations.where((v) => v.officerId == mockOfficer.id).length}',
                    icon: Icons.assignment, color: AppTheme.accent),
                StatCard(label: 'This Month', value: '12', icon: Icons.calendar_month, color: AppTheme.success),
                StatCard(label: 'Avg Confidence', value: '93%', icon: Icons.auto_graph, color: AppTheme.warning),
                StatCard(label: 'Fines Issued', value: '18', icon: Icons.receipt, color: AppTheme.danger),
              ],
            ),
            const SizedBox(height: 20),

            // Settings sections
            _SettingsSection(title: 'App Settings', items: [
              _SettingsTile(icon: Icons.notifications_outlined, label: 'Notifications', onTap: () {}),
              _SettingsTile(icon: Icons.language, label: 'Language', trailing: 'English', onTap: () {}),
              _SettingsTile(icon: Icons.dark_mode_outlined, label: 'Theme', trailing: 'Dark', onTap: () {}),
            ]),
            const SizedBox(height: 16),
            _SettingsSection(title: 'Device & Sync', items: [
              _SettingsTile(icon: Icons.sync, label: 'Sync Status', trailing: 'Synced', trailingColor: AppTheme.success, onTap: () {}),
              _SettingsTile(icon: Icons.offline_bolt_outlined, label: 'Offline Mode', trailing: '0 pending', onTap: () {}),
              _SettingsTile(icon: Icons.storage_outlined, label: 'Local Storage', trailing: '42 MB', onTap: () {}),
            ]),
            const SizedBox(height: 16),
            _SettingsSection(title: 'Security', items: [
              _SettingsTile(icon: Icons.lock_outline, label: 'Change Password', onTap: () {}),
              _SettingsTile(icon: Icons.fingerprint, label: 'Biometric Login', onTap: () {}),
              _SettingsTile(icon: Icons.history, label: 'Audit Log', onTap: () {}),
            ]),
            const SizedBox(height: 20),

            // Sign out
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () => Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(builder: (_) => const LoginScreen()),
                    (_) => false),
                icon: const Icon(Icons.logout, size: 18, color: AppTheme.danger),
                label: Text('Sign Out', style: GoogleFonts.rajdhani(
                    color: AppTheme.danger, fontSize: 16, fontWeight: FontWeight.w600)),
                style: OutlinedButton.styleFrom(
                  side: BorderSide(color: AppTheme.danger.withOpacity(0.4)),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
              ),
            ),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }
}

class _BadgeChip extends StatelessWidget {
  final IconData icon;
  final String label;
  const _BadgeChip({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: AppTheme.primary,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.surfaceLight),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: AppTheme.textSecondary),
          const SizedBox(width: 5),
          Text(label, style: GoogleFonts.rajdhani(
              color: AppTheme.textSecondary, fontSize: 12, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}

class _SettingsSection extends StatelessWidget {
  final String title;
  final List<Widget> items;
  const _SettingsSection({required this.title, required this.items});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: GoogleFonts.inter(color: AppTheme.textSecondary, fontSize: 12, letterSpacing: 0.5)),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            color: AppTheme.surface,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Column(children: items),
        ),
      ],
    );
  }
}

class _SettingsTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String? trailing;
  final Color? trailingColor;
  final VoidCallback onTap;
  const _SettingsTile({required this.icon, required this.label, this.trailing, this.trailingColor, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      leading: Icon(icon, color: AppTheme.textSecondary, size: 20),
      title: Text(label, style: GoogleFonts.inter(color: AppTheme.textPrimary, fontSize: 14)),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (trailing != null)
            Text(trailing!, style: GoogleFonts.inter(
                color: trailingColor ?? AppTheme.textSecondary, fontSize: 12)),
          const SizedBox(width: 4),
          const Icon(Icons.chevron_right, color: AppTheme.textSecondary, size: 16),
        ],
      ),
      dense: true,
    );
  }
}
