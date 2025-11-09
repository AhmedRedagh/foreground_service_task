// lib/domain/repositories/service_repository.dart
import 'package:dartz/dartz.dart';
import 'package:foreground_service_task/core/errors/failures.dart';
import 'package:foreground_service_task/domain/entitities/service_status.dart';


abstract class ServiceRepository {
  Future<Either<Failure, Unit>> startService();
  Future<Either<Failure, Unit>> stopService();
  Future<Either<Failure, ServiceStatus>> getServiceStatus();
  Stream<ServiceStatus> watchServiceStatus();
}
