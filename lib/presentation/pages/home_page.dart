// lib/presentation/pages/home_page.dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/overlay_service_bloc.dart';
import '../bloc/overlay_service_event.dart';
import '../bloc/overlay_service_state.dart';

class HomePage extends StatelessWidget {
  const HomePage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Truecaller Overlay'),
        centerTitle: true,
        elevation: 0,
      ),
      body: BlocConsumer<OverlayServiceBloc, OverlayServiceState>(
        listener: (context, state) {
          if (state is OverlayServiceError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: Colors.red,
              ),
            );
          } else if (state is PermissionsDenied) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: Colors.orange,
                action: SnackBarAction(
                  label: 'Retry',
                  textColor: Colors.white,
                  onPressed: () {
                    context.read<OverlayServiceBloc>().add(
                      RequestPermissionsEvent(),
                    );
                  },
                ),
              ),
            );
          } else if (state is PermissionsGranted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Permissions granted successfully!'),
                backgroundColor: Colors.green,
              ),
            );
          }
        },
        builder: (context, state) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildStatusCard(context, state),
                const SizedBox(height: 24),
                _buildInfoCard(),
                const SizedBox(height: 24),
                _buildControlButtons(context, state),
                const SizedBox(height: 24),
                _buildTestButton(context, state),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildStatusCard(BuildContext context, OverlayServiceState state) {
    final isRunning = state is OverlayServiceRunning;
    final isLoading = state is OverlayServiceLoading;

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: isRunning
                    ? Colors.green.withOpacity(0.1)
                    : Colors.grey.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                isRunning ? Icons.check_circle : Icons.circle_outlined,
                size: 60,
                color: isRunning ? Colors.green : Colors.grey,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              isRunning ? 'Service Active' : 'Service Inactive',
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              isRunning
                  ? 'Overlay will appear every 10 seconds'
                  : 'Start the service to enable overlay',
              style: TextStyle(fontSize: 14, color: Colors.grey[600]),
              textAlign: TextAlign.center,
            ),
            if (isLoading) ...[
              const SizedBox(height: 16),
              const CircularProgressIndicator(),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildInfoCard() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.info_outline, color: Colors.blue[700]),
                const SizedBox(width: 8),
                const Text(
                  'How it works',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _buildInfoItem(
              Icons.timer,
              'Runs every 10 seconds',
              'The service triggers periodically in the background',
            ),
            const SizedBox(height: 12),
            _buildInfoItem(
              Icons.layers,
              'Works when app is closed',
              'Foreground service ensures continuous operation',
            ),
            const SizedBox(height: 12),
            _buildInfoItem(
              Icons.notifications_active,
              'System overlay permission',
              'Displays caller info above all apps',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoItem(IconData icon, String title, String description) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 20, color: Colors.grey[700]),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                ),
              ),
              Text(
                description,
                style: TextStyle(fontSize: 12, color: Colors.grey[600]),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildControlButtons(BuildContext context, OverlayServiceState state) {
    final isRunning = state is OverlayServiceRunning;
    final isLoading = state is OverlayServiceLoading;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!isRunning) ...[
          ElevatedButton.icon(
            onPressed: isLoading
                ? null
                : () {
                    context.read<OverlayServiceBloc>().add(
                      RequestPermissionsEvent(),
                    );
                  },
            icon: const Icon(Icons.security),
            label: const Text('Request Permissions'),
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.all(16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
          const SizedBox(height: 12),
          ElevatedButton.icon(
            onPressed: isLoading
                ? null
                : () {
                    context.read<OverlayServiceBloc>().add(StartServiceEvent());
                  },
            icon: const Icon(Icons.play_arrow),
            label: const Text('Start Service'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.all(16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ] else ...[
          ElevatedButton.icon(
            onPressed: isLoading
                ? null
                : () {
                    context.read<OverlayServiceBloc>().add(StopServiceEvent());
                  },
            icon: const Icon(Icons.stop),
            label: const Text('Stop Service'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.all(16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildTestButton(BuildContext context, OverlayServiceState state) {
    final isRunning = state is OverlayServiceRunning;

    return Card(
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Text(
              'Test Overlay',
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[700],
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              isRunning
                  ? 'Service will automatically show overlay every 10 seconds'
                  : 'Start the service first to test overlay',
              style: TextStyle(fontSize: 12, color: Colors.grey[600]),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
