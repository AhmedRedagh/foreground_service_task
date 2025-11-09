// lib/presentation/bloc/overlay_service_event.dart
import 'package:equatable/equatable.dart';

abstract class OverlayServiceEvent extends Equatable {
  const OverlayServiceEvent();

  @override
  List<Object> get props => [];
}

class StartServiceEvent extends OverlayServiceEvent {}

class StopServiceEvent extends OverlayServiceEvent {}

class RequestPermissionsEvent extends OverlayServiceEvent {}

class CheckServiceStatusEvent extends OverlayServiceEvent {}
