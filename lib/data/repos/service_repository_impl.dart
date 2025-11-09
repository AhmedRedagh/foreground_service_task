// lib/data/repositories/service_repository_impl.dart
import 'package:dartz/dartz.dart';
import 'package:foreground_service_task/core/errors/failures.dart';
import 'package:foreground_service_task/domain/entitities/service_status.dart';
import 'package:foreground_service_task/domain/repos/service_repository.dart';
import 'package:injectable/injectable.dart';

import '../services/foreground_service_manager.dart';

@LazySingleton(as: ServiceRepository)
class ServiceRepositoryImpl implements ServiceRepository {
  final ForegroundServiceManager serviceManager;

  ServiceRepositoryImpl(this.serviceManager);

  @override
  Future<Either<Failure, Unit>> startService() async {
    try {
      final started = await serviceManager.startService();

      if (started) {
        return const Right(unit);
      } else {
        return const Left(ServiceFailure('Failed to start service'));
      }
    } catch (e) {
      return Left(ServiceFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Unit>> stopService() async {
    try {
      await serviceManager.stopService();
      return const Right(unit);
    } catch (e) {
      return Left(ServiceFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, ServiceStatus>> getServiceStatus() async {
    try {
      final isRunning = await serviceManager.isServiceRunning();
      final status = ServiceStatus(
        state: isRunning ? ServiceState.running : ServiceState.stopped,
        lastUpdate: DateTime.now(),
      );
      return Right(status);
    } catch (e) {
      return Left(ServiceFailure(e.toString()));
    }
  }

  @override
  Stream<ServiceStatus> watchServiceStatus() {
    return serviceManager.statusStream;
  }
}
