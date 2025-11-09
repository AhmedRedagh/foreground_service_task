// lib/presentation/bloc/overlay_service_bloc.dart
import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:foreground_service_task/domain/repos/service_repository.dart';
import 'package:injectable/injectable.dart';

import '../../core/usecases/usecase.dart';
import '../../domain/usecases/request_permissions.dart';
import '../../domain/usecases/start_overlay_service.dart';
import '../../domain/usecases/stop_overlay_service.dart';
import 'overlay_service_event.dart';
import 'overlay_service_state.dart';

@injectable
class OverlayServiceBloc
    extends Bloc<OverlayServiceEvent, OverlayServiceState> {
  final StartOverlayService startOverlayService;
  final StopOverlayService stopOverlayService;
  final RequestPermissions requestPermissions;
  final ServiceRepository serviceRepository;

  StreamSubscription? _statusSubscription;

  OverlayServiceBloc({
    required this.startOverlayService,
    required this.stopOverlayService,
    required this.requestPermissions,
    required this.serviceRepository,
  }) : super(OverlayServiceInitial()) {
    on<RequestPermissionsEvent>(_onRequestPermissions);
    on<StartServiceEvent>(_onStartService);
    on<StopServiceEvent>(_onStopService);
    on<CheckServiceStatusEvent>(_onCheckServiceStatus);

    _statusSubscription = serviceRepository.watchServiceStatus().listen((
      status,
    ) {
      if (status.isRunning) {
        add(CheckServiceStatusEvent());
      }
    });
  }

  Future<void> _onRequestPermissions(
    RequestPermissionsEvent event,
    Emitter<OverlayServiceState> emit,
  ) async {
    emit(OverlayServiceLoading());

    final result = await requestPermissions(NoParams());

    result.fold(
      (failure) => emit(
        PermissionsDenied('Failed to get permissions: ${failure.message}'),
      ),
      (granted) {
        if (granted == true) {
          emit(PermissionsGranted());
        } else {
          emit(
            const PermissionsDenied('Please grant all required permissions'),
          );
        }
      },
    );
  }

  Future<void> _onStartService(
    StartServiceEvent event,
    Emitter<OverlayServiceState> emit,
  ) async {
    emit(OverlayServiceLoading());

    final result = await startOverlayService(NoParams());

    await result.fold(
      (failure) async => emit(OverlayServiceError(failure.message)),
      (_) async {
        final statusResult = await serviceRepository.getServiceStatus();
        statusResult.fold(
          (failure) => emit(OverlayServiceError(failure.message)),
          (status) => emit(OverlayServiceRunning(status)),
        );
      },
    );
  }

  Future<void> _onStopService(
    StopServiceEvent event,
    Emitter<OverlayServiceState> emit,
  ) async {
    emit(OverlayServiceLoading());

    final result = await stopOverlayService(NoParams());

    result.fold(
      (failure) => emit(OverlayServiceError(failure.message)),
      (_) => emit(OverlayServiceStopped()),
    );
  }

  Future<void> _onCheckServiceStatus(
    CheckServiceStatusEvent event,
    Emitter<OverlayServiceState> emit,
  ) async {
    final result = await serviceRepository.getServiceStatus();

    result.fold((failure) => emit(OverlayServiceError(failure.message)), (
      status,
    ) {
      if (status.isRunning) {
        emit(OverlayServiceRunning(status));
      } else {
        emit(OverlayServiceStopped());
      }
    });
  }

  @override
  Future<void> close() {
    _statusSubscription?.cancel();
    return super.close();
  }
}
