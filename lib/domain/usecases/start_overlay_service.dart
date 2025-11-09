// lib/domain/usecases/start_overlay_service.dart
import 'package:dartz/dartz.dart';
import 'package:foreground_service_task/core/errors/failures.dart';
import 'package:foreground_service_task/domain/repos/permission_repository.dart';
import 'package:foreground_service_task/domain/repos/service_repository.dart';
import 'package:injectable/injectable.dart';

import '../../core/usecases/usecase.dart';

@injectable
class StartOverlayService implements UseCase<Unit, NoParams> {
  final ServiceRepository serviceRepository;
  final PermissionRepository permissionRepository;

  StartOverlayService({
    required this.serviceRepository,
    required this.permissionRepository,
  });

  @override
  Future<Either<Failure, Unit>> call(NoParams params) async {
    // Check overlay permission
    final overlayPermission = await permissionRepository.hasOverlayPermission();
    if (overlayPermission.isLeft()) {
      return Left(overlayPermission.fold((l) => l, (r) => PermissionFailure('Unexpected error')));
    }

    final hasOverlay = overlayPermission.getOrElse(() => false);
    if (!hasOverlay) {
      return const Left(PermissionFailure('Overlay permission not granted'));
    }

    // Check notification permission
    final notificationPermission = await permissionRepository
        .hasNotificationPermission();
    final hasNotification = notificationPermission.getOrElse(() => false);
    if (!hasNotification) {
      return const Left(
        PermissionFailure('Notification permission not granted'),
      );
    }

    // Start the service
    return serviceRepository.startService();
  }
}
