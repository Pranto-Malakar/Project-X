import 'package:flutter/material.dart';

enum ViolationType { helmet, redLight, lane, parking, speeding, noLicense }
enum ViolationStatus { pending, fineIssued, paid, appealed, dismissed }

extension ViolationTypeExt on ViolationType {
  String get label {
    switch (this) {
      case ViolationType.helmet: return 'No Helmet';
      case ViolationType.redLight: return 'Red Light';
      case ViolationType.lane: return 'Lane Violation';
      case ViolationType.parking: return 'Illegal Parking';
      case ViolationType.speeding: return 'Speeding';
      case ViolationType.noLicense: return 'No License';
    }
  }

  IconData get icon {
    switch (this) {
      case ViolationType.helmet: return Icons.sports_motorsports;
      case ViolationType.redLight: return Icons.traffic;
      case ViolationType.lane: return Icons.swap_horiz;
      case ViolationType.parking: return Icons.local_parking;
      case ViolationType.speeding: return Icons.speed;
      case ViolationType.noLicense: return Icons.credit_card_off;
    }
  }

  int get fineAmount {
    switch (this) {
      case ViolationType.helmet: return 500;
      case ViolationType.redLight: return 1000;
      case ViolationType.lane: return 750;
      case ViolationType.parking: return 300;
      case ViolationType.speeding: return 1500;
      case ViolationType.noLicense: return 2000;
    }
  }
}

extension ViolationStatusExt on ViolationStatus {
  String get label {
    switch (this) {
      case ViolationStatus.pending: return 'Pending';
      case ViolationStatus.fineIssued: return 'Fine Issued';
      case ViolationStatus.paid: return 'Paid';
      case ViolationStatus.appealed: return 'Under Appeal';
      case ViolationStatus.dismissed: return 'Dismissed';
    }
  }

  Color get color {
    switch (this) {
      case ViolationStatus.pending: return const Color(0xFFFFCA28);
      case ViolationStatus.fineIssued: return const Color(0xFFFFB300);
      case ViolationStatus.paid: return const Color(0xFF26A69A);
      case ViolationStatus.appealed: return const Color(0xFF42A5F5);
      case ViolationStatus.dismissed: return const Color(0xFF8BA3C7);
    }
  }
}

class Violation {
  final String id;
  final String plateNumber;
  final ViolationType type;
  final ViolationStatus status;
  final DateTime timestamp;
  final double latitude;
  final double longitude;
  final String location;
  final String officerId;
  final double confidence;
  final int fineAmount;
  final String? imagePath;
  final String evidenceHash;

  Violation({
    required this.id,
    required this.plateNumber,
    required this.type,
    required this.status,
    required this.timestamp,
    required this.latitude,
    required this.longitude,
    required this.location,
    required this.officerId,
    required this.confidence,
    required this.fineAmount,
    this.imagePath,
    required this.evidenceHash,
  });
}

class Officer {
  final String id;
  final String name;
  final String badgeNumber;
  final String precinct;
  final String rank;

  const Officer({
    required this.id,
    required this.name,
    required this.badgeNumber,
    required this.precinct,
    required this.rank,
  });
}

// ─── Mock Data ───────────────────────────────────────────────────────────────

final mockOfficer = Officer(
  id: 'OFF-001',
  name: 'Sgt. Apurba',
  badgeNumber: 'DMP-4421',
  precinct: 'Motijheel Thana',
  rank: 'Sergeant',
);

final List<Violation> mockViolations = [
  Violation(
    id: 'VIO-2024-001',
    plateNumber: 'DHAKA-BA-1234',
    type: ViolationType.helmet,
    status: ViolationStatus.fineIssued,
    timestamp: DateTime.now().subtract(const Duration(hours: 2)),
    latitude: 23.7461,
    longitude: 90.3742,
    location: 'Mirpur Road, Dhanmondi',
    officerId: 'OFF-001',
    confidence: 0.94,
    fineAmount: 500,
    evidenceHash: 'a3f2b1c9d8e7f6a5',
  ),
  Violation(
    id: 'VIO-2024-002',
    plateNumber: 'CTG-GA-5678',
    type: ViolationType.redLight,
    status: ViolationStatus.paid,
    timestamp: DateTime.now().subtract(const Duration(hours: 5)),
    latitude: 23.7501,
    longitude: 90.3855,
    location: 'Shahbag Intersection',
    officerId: 'OFF-001',
    confidence: 0.98,
    fineAmount: 1000,
    evidenceHash: 'b4g3c2d1e0f9a8b7',
  ),
  Violation(
    id: 'VIO-2024-003',
    plateNumber: 'DHAKA-DA-9012',
    type: ViolationType.lane,
    status: ViolationStatus.appealed,
    timestamp: DateTime.now().subtract(const Duration(days: 1)),
    latitude: 23.7721,
    longitude: 90.3994,
    location: 'Gulshan Avenue',
    officerId: 'OFF-002',
    confidence: 0.87,
    fineAmount: 750,
    evidenceHash: 'c5h4d3e2f1g0h9i8',
  ),
  Violation(
    id: 'VIO-2024-004',
    plateNumber: 'DHAKA-CA-3456',
    type: ViolationType.speeding,
    status: ViolationStatus.pending,
    timestamp: DateTime.now().subtract(const Duration(days: 1, hours: 3)),
    latitude: 23.7933,
    longitude: 90.4043,
    location: 'Uttara Sector 7',
    officerId: 'OFF-001',
    confidence: 0.91,
    fineAmount: 1500,
    evidenceHash: 'd6i5e4f3g2h1i0j9',
  ),
  Violation(
    id: 'VIO-2024-005',
    plateNumber: 'DHAKA-EA-7890',
    type: ViolationType.parking,
    status: ViolationStatus.fineIssued,
    timestamp: DateTime.now().subtract(const Duration(days: 2)),
    latitude: 23.7465,
    longitude: 90.3766,
    location: 'New Market Area',
    officerId: 'OFF-003',
    confidence: 0.99,
    fineAmount: 300,
    evidenceHash: 'e7j6f5g4h3i2j1k0',
  ),
];
