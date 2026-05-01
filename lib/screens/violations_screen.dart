import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/models.dart';
import '../utils/app_theme.dart';
import '../widgets/common_widgets.dart';
import 'violation_detail_screen.dart';

class ViolationsScreen extends StatefulWidget {
  const ViolationsScreen({super.key});
  @override
  State<ViolationsScreen> createState() => _ViolationsScreenState();
}

class _ViolationsScreenState extends State<ViolationsScreen> {
  ViolationStatus? _filterStatus;
  ViolationType? _filterType;
  String _search = '';

  List<Violation> get _filtered {
    return mockViolations.where((v) {
      if (_filterStatus != null && v.status != _filterStatus) return false;
      if (_filterType != null && v.type != _filterType) return false;
      if (_search.isNotEmpty &&
          !v.plateNumber.toLowerCase().contains(_search.toLowerCase()) &&
          !v.location.toLowerCase().contains(_search.toLowerCase())) return false;
      return true;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('All Violations'),
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_list),
            onPressed: _showFilterSheet,
          ),
        ],
      ),
      body: Column(
        children: [
          // Search bar
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: TextField(
              onChanged: (v) => setState(() => _search = v),
              style: GoogleFonts.inter(color: AppTheme.textPrimary, fontSize: 14),
              decoration: InputDecoration(
                hintText: 'Search plate or location...',
                prefixIcon: const Icon(Icons.search, size: 20),
                suffixIcon: _search.isNotEmpty
                    ? IconButton(icon: const Icon(Icons.clear, size: 16),
                        onPressed: () => setState(() => _search = ''))
                    : null,
              ),
            ),
          ),

          // Active filters
          if (_filterStatus != null || _filterType != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
              child: Row(
                children: [
                  Text('Filters: ', style: GoogleFonts.inter(color: AppTheme.textSecondary, fontSize: 12)),
                  if (_filterStatus != null)
                    _FilterChip(label: _filterStatus!.label, onRemove: () => setState(() => _filterStatus = null)),
                  if (_filterType != null)
                    _FilterChip(label: _filterType!.label, onRemove: () => setState(() => _filterType = null)),
                ],
              ),
            ),

          const SizedBox(height: 12),

          // Count
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: SectionHeader(title: '${_filtered.length} records'),
          ),
          const SizedBox(height: 10),

          Expanded(
            child: _filtered.isEmpty
                ? Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.search_off, color: AppTheme.textSecondary, size: 48),
                        const SizedBox(height: 12),
                        Text('No violations found', style: GoogleFonts.rajdhani(
                            color: AppTheme.textSecondary, fontSize: 16)),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: _filtered.length,
                    itemBuilder: (ctx, i) => ViolationTile(
                      violation: _filtered[i],
                      onTap: () => Navigator.push(ctx,
                          MaterialPageRoute(builder: (_) => ViolationDetailScreen(violation: _filtered[i]))),
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  void _showFilterSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppTheme.surface,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (_) => StatefulBuilder(
        builder: (ctx, setSheetState) => Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Filter Violations', style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 20),
              Text('By Status', style: GoogleFonts.inter(color: AppTheme.textSecondary, fontSize: 12)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8, runSpacing: 8,
                children: ViolationStatus.values.map((s) {
                  final sel = _filterStatus == s;
                  return GestureDetector(
                    onTap: () { setSheetState(() {}); setState(() => _filterStatus = sel ? null : s); },
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                      decoration: BoxDecoration(
                        color: sel ? s.color.withOpacity(0.15) : AppTheme.surfaceLight,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: sel ? s.color : Colors.transparent),
                      ),
                      child: Text(s.label, style: GoogleFonts.inter(
                          color: sel ? s.color : AppTheme.textSecondary, fontSize: 12)),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 16),
              Text('By Type', style: GoogleFonts.inter(color: AppTheme.textSecondary, fontSize: 12)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8, runSpacing: 8,
                children: ViolationType.values.map((t) {
                  final sel = _filterType == t;
                  return GestureDetector(
                    onTap: () { setSheetState(() {}); setState(() => _filterType = sel ? null : t); },
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                      decoration: BoxDecoration(
                        color: sel ? AppTheme.accent.withOpacity(0.15) : AppTheme.surfaceLight,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: sel ? AppTheme.accent : Colors.transparent),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(t.icon, size: 13, color: sel ? AppTheme.accent : AppTheme.textSecondary),
                          const SizedBox(width: 5),
                          Text(t.label, style: GoogleFonts.inter(
                              color: sel ? AppTheme.accent : AppTheme.textSecondary, fontSize: 12)),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('APPLY FILTERS'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final VoidCallback onRemove;
  const _FilterChip({required this.label, required this.onRemove});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(right: 6),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: AppTheme.accent.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.accent.withOpacity(0.4)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(label, style: GoogleFonts.inter(color: AppTheme.accent, fontSize: 11)),
          const SizedBox(width: 4),
          GestureDetector(onTap: onRemove,
              child: const Icon(Icons.close, size: 13, color: AppTheme.accent)),
        ],
      ),
    );
  }
}
