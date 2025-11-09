import 'package:dartz/dartz.dart';
import 'package:foreground_service_task/core/errors/failures.dart';
import 'package:foreground_service_task/domain/entitities/overlay_data.dart';
import 'package:foreground_service_task/domain/repos/overlay_repository.dart';
import 'package:injectable/injectable.dart';
import '../data_sources/overlay_data_source.dart';

@LazySingleton(as: OverlayRepository)
class OverlayRepositoryImpl implements OverlayRepository {
  final OverlayDataSource overlayDataSource;

  OverlayRepositoryImpl(this.overlayDataSource);

  @override
  Future<Either<Failure, Unit>> showOverlay(OverlayData data) async {
    try {
      await overlayDataSource.showOverlay(data);
      return const Right(unit);
    } catch (e) {
      return Left(OverlayFailure('Failed to show overlay: $e'));
    }
  }

  @override
  Future<Either<Failure, Unit>> hideOverlay() async {
    try {
      await overlayDataSource.hideOverlay();
      return const Right(unit);
    } catch (e) {
      return Left(OverlayFailure('Failed to hide overlay: $e'));
    }
  }

  @override
  Future<Either<Failure, bool>> isOverlayActive() async {
    try {
      final isActive = await overlayDataSource.isOverlayActive();
      return Right(isActive);
    } catch (e) {
      return Left(OverlayFailure('Failed to check overlay status: $e'));
    }
  }
}
