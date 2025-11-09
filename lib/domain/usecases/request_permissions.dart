// lib/domain/usecases/request_permissions.dart
import 'package:dartz/dartz.dart';
import 'package:foreground_service_task/core/errors/failures.dart';
import 'package:foreground_service_task/domain/repos/permission_repository.dart';
import 'package:injectable/injectable.dart';

import '../../core/usecases/usecase.dart';

@injectable
class RequestPermissions implements UseCase<bool?, NoParams> {
  final PermissionRepository permissionRepository;

  RequestPermissions(this.permissionRepository);

  @override
  Future<Either<Failure, bool?>> call(NoParams params) async {
    // Request notification permission
    final notificationResult = await permissionRepository
        .requestNotificationPermission();
    if (notificationResult.isLeft()) {
      return notificationResult;
    }

    // Request overlay permission
    final overlayResult = await permissionRepository.requestOverlayPermission();
    if (overlayResult.isLeft()) {
      return overlayResult;
    }

    // Request battery optimization exemption
    await permissionRepository.requestIgnoreBatteryOptimization();

    final hasOverlay = overlayResult.getOrElse(() => false);
    final hasNotification = notificationResult.getOrElse(() => false);

    return Right(hasOverlay == true && hasNotification);
  }
}
