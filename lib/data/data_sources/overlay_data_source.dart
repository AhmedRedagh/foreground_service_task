// lib/data/datasources/overlay_data_source.dart
import 'package:flutter_overlay_window/flutter_overlay_window.dart';
import 'package:foreground_service_task/domain/entitities/overlay_data.dart';
import 'package:injectable/injectable.dart';

abstract class OverlayDataSource {
  Future<void> showOverlay(OverlayData data);
  Future<void> hideOverlay();
  Future<bool> isOverlayActive();
}

@LazySingleton(as: OverlayDataSource)
class OverlayDataSourceImpl implements OverlayDataSource {
  @override
  Future<void> showOverlay(OverlayData data) async {
    print(
      '[OverlayDataSource] showOverlay called with data: ${data.callerName}',
    );
    final isActive = await FlutterOverlayWindow.isActive();
    print('[OverlayDataSource] isActive: $isActive');

    if (!isActive) {
      print('[OverlayDataSource] Showing overlay window');
      await FlutterOverlayWindow.showOverlay(
        height: 300,
        width: WindowSize.matchParent,
        alignment: OverlayAlignment.topCenter,
        enableDrag: true,
      );
      await FlutterOverlayWindow.shareData({
        'callerName': data.callerName,
        'phoneNumber': data.phoneNumber,
        'location': data.location,
        'spamScore': data.spamScore,
        'timestamp': data.timestamp.toIso8601String(),
      });
    }
  }

  @override
  Future<void> hideOverlay() async {
    final isActive = await FlutterOverlayWindow.isActive();
    if (isActive) {
      await FlutterOverlayWindow.closeOverlay();
    }
  }

  @override
  Future<bool> isOverlayActive() async {
    return await FlutterOverlayWindow.isActive();
  }
}
