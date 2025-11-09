// lib/domain/usecases/stop_overlay_service.dart
import 'package:dartz/dartz.dart';
import 'package:foreground_service_task/core/errors/failures.dart';
import 'package:foreground_service_task/domain/repos/service_repository.dart';
import 'package:injectable/injectable.dart';

import '../../core/usecases/usecase.dart';

@injectable
class StopOverlayService implements UseCase<Unit, NoParams> {
  final ServiceRepository serviceRepository;

  StopOverlayService(this.serviceRepository);

  @override
  Future<Either<Failure, Unit>> call(NoParams params) async {
    return serviceRepository.stopService();
  }
}
