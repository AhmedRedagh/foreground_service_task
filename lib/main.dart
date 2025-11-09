// lib/main.dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_foreground_task/flutter_foreground_task.dart';
// ignore: depend_on_referenced_packages
import 'package:flutter_overlay_window/flutter_overlay_window.dart';
import 'package:foreground_service_task/data/data_sources/overlay_data_source.dart';
import 'package:foreground_service_task/data/data_sources/permission_data_source.dart';
import 'package:foreground_service_task/data/repos/ermission_repository_impl.dart';
import 'package:foreground_service_task/data/repos/overlay_repository_impl.dart';
import 'package:foreground_service_task/data/repos/service_repository_impl.dart';
import 'package:foreground_service_task/data/services/foreground_service_manager.dart';
import 'package:foreground_service_task/domain/entitities/overlay_data.dart';
import 'package:foreground_service_task/domain/usecases/request_permissions.dart';
import 'package:foreground_service_task/domain/usecases/start_overlay_service.dart';
import 'package:foreground_service_task/domain/usecases/stop_overlay_service.dart';

import 'presentation/bloc/overlay_service_bloc.dart';
import 'presentation/pages/home_page.dart';
import 'presentation/widgets/overlay_widget.dart';

@pragma('vm:entry-point')
void overlayMain() {
  WidgetsFlutterBinding.ensureInitialized();

  runApp(
    const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: TrueCallerOverlayWidget(),
    ),
  );
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize foreground task
  FlutterForegroundTask.init(
    androidNotificationOptions: AndroidNotificationOptions(
      channelId: 'truecaller_overlay_service',
      channelName: 'Truecaller Overlay Service',
      channelDescription: 'Shows caller identification overlay',
      channelImportance: NotificationChannelImportance.HIGH,
      priority: NotificationPriority.HIGH,
    ),
    iosNotificationOptions: const IOSNotificationOptions(
      showNotification: true,
      playSound: false,
    ),
    foregroundTaskOptions: ForegroundTaskOptions(
      eventAction: ForegroundTaskEventAction.repeat(10000),
      autoRunOnBoot: true,
      allowWakeLock: true,
      allowWifiLock: false,
    ),
  );

  // Add callback to receive data from service
  FlutterForegroundTask.addTaskDataCallback(_onReceiveTaskData);

  // Check if running in overlay mode
  final isOverlay = await FlutterOverlayWindow.isActive();

  if (isOverlay) {
    runApp(
      const MaterialApp(
        debugShowCheckedModeBanner: false,
        home: TrueCallerOverlayWidget(),
      ),
    );
  } else {
    runApp(const MyApp());
  }
}

// Callback to handle data from foreground service
void _onReceiveTaskData(Object data) {
  print('[Main] _onReceiveTaskData called with data: $data');
  if (data is Map && data['action'] == 'show_overlay') {
    print('[Main] Showing overlay');
    // Create overlay repository and show overlay
    final overlayDataSource = OverlayDataSourceImpl();
    final overlayRepository = OverlayRepositoryImpl(overlayDataSource);

    // Create sample overlay data
    final overlayData = OverlayData(
      callerName: 'John Doe',
      phoneNumber: '+1 (555) 123-4567',
      location: 'New York, NY',
      spamScore: 25,
      timestamp: DateTime.now(),
    );

    // Show overlay
    overlayRepository.showOverlay(overlayData);
  }
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => OverlayServiceBloc(
        startOverlayService: StartOverlayService(
          serviceRepository: ServiceRepositoryImpl(ForegroundServiceManager()),
          permissionRepository: PermissionRepositoryImpl(
            PermissionDataSourceImpl(),
          ),
        ),
        stopOverlayService: StopOverlayService(
          ServiceRepositoryImpl(ForegroundServiceManager()),
        ),
        requestPermissions: RequestPermissions(
          PermissionRepositoryImpl(PermissionDataSourceImpl()),
        ),
        serviceRepository: ServiceRepositoryImpl(ForegroundServiceManager()),
      ),
      child: MaterialApp(
        title: 'Truecaller Overlay',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
          useMaterial3: true,
          appBarTheme: const AppBarTheme(centerTitle: true, elevation: 0),
          cardTheme: CardThemeData(
            elevation: 2,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
          ),
        ),
        home: const HomePage(),
      ),
    );
  }
}

// @pragma('vm:entry-point')
// void showOverlayEntry() {
//   WidgetsFlutterBinding.ensureInitialized();

//   runApp(
//     const MaterialApp(
//       debugShowCheckedModeBanner: false,
//       home: Material(
//         color: Colors.transparent,
//         child: TrueCallerOverlayWidget(),
//       ),
//     ),
//   );
// }
