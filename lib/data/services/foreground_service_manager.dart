// lib/data/services/foreground_service_manager.dart
import 'dart:async';

import 'package:flutter_foreground_task/flutter_foreground_task.dart'
    hide NotificationVisibility;
import 'package:flutter_overlay_window/flutter_overlay_window.dart';
import 'package:foreground_service_task/domain/entitities/service_status.dart';
import 'package:injectable/injectable.dart';

@lazySingleton
class ForegroundServiceManager {
  final _statusController = StreamController<ServiceStatus>.broadcast();

  Stream<ServiceStatus> get statusStream => _statusController.stream;



  Future<bool> startService() async {
    _statusController.add(const ServiceStatus(state: ServiceState.starting));

    final serviceStatus = await FlutterForegroundTask.startService(
      notificationTitle: 'Truecaller Overlay Active',
      notificationText: 'Monitoring for incoming calls',
      callback: startCallback,
    );

    if (serviceStatus is ServiceRequestSuccess) {
      _statusController.add(
        ServiceStatus(state: ServiceState.running, lastUpdate: DateTime.now()),
      );
      return true;
    } else {
      _statusController.add(
        const ServiceStatus(
          state: ServiceState.stopped,
          errorMessage: 'Failed to start service',
        ),
      );
      return false;
    }
  }

  Future<ServiceRequestResult> stopService() async {
    _statusController.add(const ServiceStatus(state: ServiceState.stopping));

    final result = await FlutterForegroundTask.stopService();

    _statusController.add(
      ServiceStatus(state: ServiceState.stopped, lastUpdate: DateTime.now()),
    );

    return result;
  }

  Future<bool> isServiceRunning() async {
    return await FlutterForegroundTask.isRunningService;
  }

  void dispose() {
    _statusController.close();
  }
}

// Top-level callback function
@pragma('vm:entry-point')
void startCallback() {
  FlutterForegroundTask.setTaskHandler(OverlayTaskHandler());
}

// Task Handler
class OverlayTaskHandler extends TaskHandler {
  int _counter = 0;

  @override
  Future<void> onStart(DateTime timestamp, TaskStarter starter) async {
    print('[OverlayTaskHandler] Service started at $timestamp');
  }

  @override
  void onRepeatEvent(DateTime timestamp) async {
    _counter++;

    // Send update to main isolate
    FlutterForegroundTask.updateService(
      notificationTitle: 'Truecaller Overlay Active',
      notificationText: 'Checked $_counter times',
    );

    // Trigger overlay display every 10 seconds
    FlutterForegroundTask.sendDataToMain({
      'action': 'show_overlay',
      'timestamp': timestamp.toIso8601String(),
      'counter': _counter,
    });
    await FlutterOverlayWindow.showOverlay(
      alignment: OverlayAlignment.center,
      enableDrag: true,
      height: 1200,

      visibility: NotificationVisibility.visibilityPublic,
      overlayTitle: "Title",
    );
    print('[OverlayTaskHandler] Periodic check $_counter at $timestamp');
  }

  @override
  Future<void> onDestroy(DateTime timestamp, bool isDestroyedByUser) async {
    print('[OverlayTaskHandler] Service destroyed at $timestamp');
  }

  @override
  void onNotificationButtonPressed(String id) {
    print('[OverlayTaskHandler] Notification button pressed: $id');
  }

  @override
  void onNotificationPressed() {
    print('[OverlayTaskHandler] Notification pressed');
    FlutterForegroundTask.launchApp('/');
  }
}
