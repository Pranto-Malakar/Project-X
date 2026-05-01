import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/models.dart';
import '../utils/app_theme.dart';
import '../widgets/common_widgets.dart';
import 'violation_detail_screen.dart';

class CaptureScreen extends StatefulWidget {
  const CaptureScreen({super.key});
  @override
  State<CaptureScreen> createState() => _CaptureScreenState();
}

class _CaptureScreenState extends State<CaptureScreen> with TickerProviderStateMixin {
  _CaptureState _state = _CaptureState.idle;
  String? _detectedPlate;
  ViolationType? _detectedViolation;
  double _confidence = 0;
  ViolationType? _selectedViolation;
  late AnimationController _scanAnim;
  late AnimationController _pulseAnim;

  @override
  void initState() {
    super.initState();
    _scanAnim = AnimationController(vsync: this, duration: const Duration(seconds: 2))..repeat();
    _pulseAnim = AnimationController(vsync: this, duration: const Duration(milliseconds: 800))..repeat(reverse: true);
  }

  @override
  void dispose() {
    _scanAnim.dispose();
    _pulseAnim.dispose();
    super.dispose();
  }

  void _simulateCapture() async {
    setState(() => _state = _CaptureState.scanning);
    await Future.delayed(const Duration(seconds: 2));
    setState(() {
      _state = _CaptureState.detected;
      _detectedPlate = 'DHAKA-FA-${(1000 + (DateTime.now().millisecond * 8) % 8999)}';
      _detectedViolation = ViolationType.values[DateTime.now().second % ViolationType.values.length];
      _confidence = 0.85 + (DateTime.now().millisecond % 15) / 100;
      _selectedViolation = _detectedViolation;
    });
  }

  void _issueNotice() {
    if (_detectedPlate == null) return;
    final newViolation = Violation(
      id: 'VIO-NEW-${DateTime.now().millisecondsSinceEpoch}',
      plateNumber: _detectedPlate!,
      type: _selectedViolation!,
      status: ViolationStatus.fineIssued,
      timestamp: DateTime.now(),
      latitude: 23.7461,
      longitude: 90.3742,
      location: 'Current Location',
      officerId: mockOfficer.id,
      confidence: _confidence,
      fineAmount: _selectedViolation!.fineAmount,
      evidenceHash: DateTime.now().millisecondsSinceEpoch.toRadixString(16),
    );
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => ViolationDetailScreen(violation: newViolation, isNew: true)),
    );
  }

  void _reset() => setState(() {
    _state = _CaptureState.idle;
    _detectedPlate = null;
    _detectedViolation = null;
    _selectedViolation = null;
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Capture Violation'),
        leading: IconButton(icon: const Icon(Icons.arrow_back), onPressed: () => Navigator.pop(context)),
      ),
      body: Column(
        children: [
          // Camera Preview Simulation
          Expanded(
            flex: 5,
            child: Stack(
              children: [
                Container(
                  width: double.infinity,
                  color: const Color(0xFF050D1A),
                  child: _state == _CaptureState.idle
                      ? _IdleViewfinder()
                      : _state == _CaptureState.scanning
                          ? _ScanningViewfinder(animation: _scanAnim)
                          : _DetectedViewfinder(plate: _detectedPlate!, violation: _detectedViolation!),
                ),
                // Top info bar
                Positioned(
                  top: 0, left: 0, right: 0,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Colors.black.withOpacity(0.6), Colors.transparent],
                      ),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.location_on, color: AppTheme.accent, size: 14),
                        const SizedBox(width: 4),
                        Text('Mirpur Rd, Dhaka  •  23.7461°N 90.3742°E',
                            style: GoogleFonts.inter(color: Colors.white70, fontSize: 11)),
                        const Spacer(),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: Colors.black45,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(DateTime.now().toString().substring(0, 16),
                              style: GoogleFonts.rajdhani(color: Colors.white, fontSize: 11)),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Bottom Controls
          Expanded(
            flex: 4,
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: const BoxDecoration(
                color: AppTheme.surface,
                borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
              ),
              child: _state == _CaptureState.idle
                  ? _IdlePanel(onCapture: _simulateCapture)
                  : _state == _CaptureState.scanning
                      ? _ScanningPanel()
                      : _DetectedPanel(
                          plate: _detectedPlate!,
                          detectedViolation: _detectedViolation!,
                          selectedViolation: _selectedViolation!,
                          confidence: _confidence,
                          onViolationChanged: (v) => setState(() => _selectedViolation = v),
                          onIssue: _issueNotice,
                          onRetake: _reset,
                        ),
            ),
          ),
        ],
      ),
    );
  }
}

enum _CaptureState { idle, scanning, detected }

// ─── Viewfinders ──────────────────────────────────────────────────────────────
class _IdleViewfinder extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Corner brackets
          CustomPaint(painter: _BracketPainter(), size: const Size(220, 140)),
          Text('Point camera at vehicle', style: GoogleFonts.inter(color: Colors.white38, fontSize: 13)),
        ],
      ),
    );
  }
}

class _ScanningViewfinder extends StatelessWidget {
  final Animation<double> animation;
  const _ScanningViewfinder({required this.animation});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Stack(
        alignment: Alignment.center,
        children: [
          CustomPaint(painter: _BracketPainter(color: AppTheme.accent), size: const Size(220, 140)),
          AnimatedBuilder(
            animation: animation,
            builder: (_, __) => Positioned(
              top: 30 + animation.value * 80,
              child: Container(
                width: 180,
                height: 2,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Colors.transparent, AppTheme.accent, Colors.transparent],
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            bottom: 20,
            child: Text('Scanning...', style: GoogleFonts.rajdhani(
                color: AppTheme.accent, fontSize: 16, letterSpacing: 2)),
          ),
        ],
      ),
    );
  }
}

class _DetectedViewfinder extends StatelessWidget {
  final String plate;
  final ViolationType violation;
  const _DetectedViewfinder({required this.plate, required this.violation});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Stack(
        alignment: Alignment.center,
        children: [
          CustomPaint(painter: _BracketPainter(color: AppTheme.success), size: const Size(220, 140)),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.check_circle, color: AppTheme.success, size: 36),
              const SizedBox(height: 8),
              Text(plate, style: GoogleFonts.rajdhani(
                  color: AppTheme.accent, fontSize: 22, fontWeight: FontWeight.w800, letterSpacing: 3)),
              const SizedBox(height: 4),
              Text(violation.label, style: GoogleFonts.inter(color: Colors.white70, fontSize: 12)),
            ],
          ),
        ],
      ),
    );
  }
}

// ─── Bottom Panels ────────────────────────────────────────────────────────────
class _IdlePanel extends StatelessWidget {
  final VoidCallback onCapture;
  const _IdlePanel({required this.onCapture});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text('Ready to Capture', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 8),
        Text('GPS and timestamp will be auto-attached to evidence.',
            style: GoogleFonts.inter(color: AppTheme.textSecondary, fontSize: 13), textAlign: TextAlign.center),
        const Spacer(),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _CircleBtn(icon: Icons.flash_on, label: 'Flash', onTap: () {}),
            const SizedBox(width: 32),
            GestureDetector(
              onTap: onCapture,
              child: Container(
                width: 70, height: 70,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: AppTheme.accent, width: 3),
                ),
                child: Center(
                  child: Container(
                    width: 54, height: 54,
                    decoration: const BoxDecoration(shape: BoxShape.circle, color: AppTheme.accent),
                    child: const Icon(Icons.camera_alt, color: AppTheme.primary, size: 28),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 32),
            _CircleBtn(icon: Icons.flip_camera_ios, label: 'Flip', onTap: () {}),
          ],
        ),
        const SizedBox(height: 10),
      ],
    );
  }
}

class _ScanningPanel extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const CircularProgressIndicator(color: AppTheme.accent, strokeWidth: 2),
        const SizedBox(height: 20),
        Text('Running ANPR + ML Detection...', style: GoogleFonts.rajdhani(
            color: AppTheme.textPrimary, fontSize: 17, fontWeight: FontWeight.w600)),
        const SizedBox(height: 8),
        Text('Detecting plate • Classifying violation', style: GoogleFonts.inter(
            color: AppTheme.textSecondary, fontSize: 12)),
      ],
    );
  }
}

class _DetectedPanel extends StatelessWidget {
  final String plate;
  final ViolationType detectedViolation;
  final ViolationType selectedViolation;
  final double confidence;
  final ValueChanged<ViolationType> onViolationChanged;
  final VoidCallback onIssue;
  final VoidCallback onRetake;

  const _DetectedPanel({
    required this.plate,
    required this.detectedViolation,
    required this.selectedViolation,
    required this.confidence,
    required this.onViolationChanged,
    required this.onIssue,
    required this.onRetake,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              PlateDisplay(plate, fontSize: 16),
              const Spacer(),
              ConfidenceBar(confidence),
              const SizedBox(width: 10),
            ],
          ),
          const SizedBox(height: 16),
          Text('Detected Violation', style: GoogleFonts.inter(color: AppTheme.textSecondary, fontSize: 12)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: ViolationType.values.map((type) {
              final selected = type == selectedViolation;
              return GestureDetector(
                onTap: () => onViolationChanged(type),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: selected ? AppTheme.accent.withOpacity(0.15) : AppTheme.surfaceLight,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: selected ? AppTheme.accent : Colors.transparent,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(type.icon, color: selected ? AppTheme.accent : AppTheme.textSecondary, size: 14),
                      const SizedBox(width: 5),
                      Text(type.label, style: GoogleFonts.inter(
                        color: selected ? AppTheme.accent : AppTheme.textSecondary, fontSize: 12)),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppTheme.accent.withOpacity(0.08),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppTheme.accent.withOpacity(0.2)),
            ),
            child: Row(
              children: [
                const Icon(Icons.receipt_long, color: AppTheme.accent, size: 18),
                const SizedBox(width: 10),
                Text('Fine Amount: ', style: GoogleFonts.inter(color: AppTheme.textSecondary, fontSize: 13)),
                Text('BDT ${selectedViolation.fineAmount}',
                    style: GoogleFonts.rajdhani(color: AppTheme.accent, fontSize: 18, fontWeight: FontWeight.w700)),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: onRetake,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppTheme.textSecondary,
                    side: const BorderSide(color: AppTheme.surfaceLight),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  child: const Text('Retake'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 2,
                child: ElevatedButton(
                  onPressed: onIssue,
                  child: const Text('ISSUE NOTICE'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _CircleBtn extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  const _CircleBtn({required this.icon, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            width: 46, height: 46,
            decoration: BoxDecoration(
              color: AppTheme.surfaceLight,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: AppTheme.textSecondary, size: 20),
          ),
          const SizedBox(height: 4),
          Text(label, style: GoogleFonts.inter(color: AppTheme.textSecondary, fontSize: 11)),
        ],
      ),
    );
  }
}

class _BracketPainter extends CustomPainter {
  final Color color;
  const _BracketPainter({this.color = Colors.white24});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color..strokeWidth = 2.5..style = PaintingStyle.stroke;
    const len = 24.0;
    final corners = [
      Offset.zero, Offset(size.width, 0), Offset(0, size.height), Offset(size.width, size.height),
    ];
    for (final c in corners) {
      final dx = c.dx == 0 ? 1 : -1;
      final dy = c.dy == 0 ? 1 : -1;
      canvas.drawLine(c, Offset(c.dx + dx * len, c.dy), paint);
      canvas.drawLine(c, Offset(c.dx, c.dy + dy * len), paint);
    }
  }

  @override
  bool shouldRepaint(_) => false;
}
