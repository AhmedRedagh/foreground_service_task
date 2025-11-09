// lib/domain/entities/overlay_data.dart
import 'package:equatable/equatable.dart';

class OverlayData extends Equatable {
  final String callerName;
  final String phoneNumber;
  final String? location;
  final int spamScore;
  final DateTime timestamp;

  const OverlayData({
    required this.callerName,
    required this.phoneNumber,
    this.location,
    required this.spamScore,
    required this.timestamp,
  });

  @override
  List<Object?> get props => [
    callerName,
    phoneNumber,
    location,
    spamScore,
    timestamp,
  ];
}
