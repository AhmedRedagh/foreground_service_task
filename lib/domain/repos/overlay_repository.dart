// lib/domain/repositories/overlay_repository.dart
import 'package:dartz/dartz.dart';
import 'package:foreground_service_task/core/errors/failures.dart';
import 'package:foreground_service_task/domain/entitities/overlay_data.dart';

abstract class OverlayRepository {
  Future<Either<Failure, Unit>> showOverlay(OverlayData data);
  Future<Either<Failure, Unit>> hideOverlay();
  Future<Either<Failure, bool>> isOverlayActive();
}
