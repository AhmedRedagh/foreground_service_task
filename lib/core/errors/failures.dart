// lib/core/error/failures.dart
import 'package:equatable/equatable.dart';

abstract class Failure extends Equatable {
  final String message;

  const Failure([this.message = 'An error occurred']);

  @override
  List<Object> get props => [message];
}

class PermissionFailure extends Failure {
  const PermissionFailure([super.message]);
}

class ServiceFailure extends Failure {
  const ServiceFailure([super.message]);
}

class OverlayFailure extends Failure {
  const OverlayFailure([super.message]);
}
