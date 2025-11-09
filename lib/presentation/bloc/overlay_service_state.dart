// lib/presentation/bloc/overlay_service_state.dart
import 'package:equatable/equatable.dart';
import 'package:foreground_service_task/domain/entitities/service_status.dart';

abstract class OverlayServiceState extends Equatable {
  const OverlayServiceState();

  @override
  List<Object?> get props => [];
}

class OverlayServiceInitial extends OverlayServiceState {}

class OverlayServiceLoading extends OverlayServiceState {}

class OverlayServiceRunning extends OverlayServiceState {
  final ServiceStatus status;

  const OverlayServiceRunning(this.status);

  @override
  List<Object> get props => [status];
}

class OverlayServiceStopped extends OverlayServiceState {}

class OverlayServiceError extends OverlayServiceState {
  final String message;

  const OverlayServiceError(this.message);

  @override
  List<Object> get props => [message];
}

class PermissionsGranted extends OverlayServiceState {}

class PermissionsDenied extends OverlayServiceState {
  final String message;

  const PermissionsDenied(this.message);

  @override
  List<Object> get props => [message];
}
