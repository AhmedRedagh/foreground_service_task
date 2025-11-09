// lib/domain/repositories/permission_repository.dart
import 'package:dartz/dartz.dart';
import 'package:foreground_service_task/core/errors/failures.dart';

abstract class PermissionRepository {
  Future<Either<Failure, bool>> hasOverlayPermission();
  Future<Either<Failure, bool?>> requestOverlayPermission();
  Future<Either<Failure, bool>> hasNotificationPermission();
  Future<Either<Failure, bool>> requestNotificationPermission();
  Future<Either<Failure, bool>> hasBatteryOptimization();
  Future<Either<Failure, Unit>> requestIgnoreBatteryOptimization();
}
