// lib/data/repositories/permission_repository_impl.dart
import 'package:dartz/dartz.dart';
import 'package:foreground_service_task/core/errors/failures.dart';
import 'package:foreground_service_task/data/data_sources/permission_data_source.dart';
import 'package:foreground_service_task/domain/repos/permission_repository.dart';
import 'package:injectable/injectable.dart';

@LazySingleton(as: PermissionRepository)
class PermissionRepositoryImpl implements PermissionRepository {
  final PermissionDataSource dataSource;

  PermissionRepositoryImpl(this.dataSource);

  @override
  Future<Either<Failure, bool>> hasOverlayPermission() async {
    try {
      final hasPermission = await dataSource.hasOverlayPermission();
      return Right(hasPermission);
    } catch (e) {
      return Left(PermissionFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, bool?>> requestOverlayPermission() async {
    try {
      final granted = await dataSource.requestOverlayPermission();
      return Right(granted);
    } catch (e) {
      return Left(PermissionFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, bool>> hasNotificationPermission() async {
    try {
      final hasPermission = await dataSource.hasNotificationPermission();
      return Right(hasPermission);
    } catch (e) {
      return Left(PermissionFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, bool>> requestNotificationPermission() async {
    try {
      final granted = await dataSource.requestNotificationPermission();
      return Right(granted);
    } catch (e) {
      return Left(PermissionFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, bool>> hasBatteryOptimization() async {
    try {
      final isIgnoring = await dataSource.isIgnoringBatteryOptimizations();
      return Right(isIgnoring);
    } catch (e) {
      return Left(PermissionFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Unit>> requestIgnoreBatteryOptimization() async {
    try {
      await dataSource.requestIgnoreBatteryOptimizations();
      return const Right(unit);
    } catch (e) {
      return Left(PermissionFailure(e.toString()));
    }
  }
}
