// lib/domain/entities/service_status.dart
import 'package:equatable/equatable.dart';

enum ServiceState { stopped, starting, running, stopping }

class ServiceStatus extends Equatable {
  final ServiceState state;
  final DateTime? lastUpdate;
  final String? errorMessage;

  const ServiceStatus({
    required this.state,
    this.lastUpdate,
    this.errorMessage,
  });

  bool get isRunning => state == ServiceState.running;

  ServiceStatus copyWith({
    ServiceState? state,
    DateTime? lastUpdate,
    String? errorMessage,
  }) {
    return ServiceStatus(
      state: state ?? this.state,
      lastUpdate: lastUpdate ?? this.lastUpdate,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [state, lastUpdate, errorMessage];
}
