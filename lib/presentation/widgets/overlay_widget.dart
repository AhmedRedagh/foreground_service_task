// lib/presentation/widgets/overlay_widget.dart
import 'package:flutter/material.dart';
import 'package:flutter_overlay_window/flutter_overlay_window.dart';
import 'dart:async';

class TrueCallerOverlayWidget extends StatefulWidget {
  const TrueCallerOverlayWidget({Key? key}) : super(key: key);
  @override
  State<TrueCallerOverlayWidget> createState() =>
      _TrueCallerOverlayWidgetState();
}

class _TrueCallerOverlayWidgetState extends State<TrueCallerOverlayWidget>
    with SingleTickerProviderStateMixin {
  // State variables
  String callerName = 'Unknown Caller';
  String phoneNumber = '+1 (555) 123-4567';
  String? location;
  int spamScore = 0;
  late AnimationController _controller;
  late Animation<double> _animation;
  StreamSubscription? _dataSubscription;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _animation = CurvedAnimation(parent: _controller, curve: Curves.easeOut);
    _controller.forward();

    print('[OverlayWidget] Initializing overlay listener');
    _dataSubscription = FlutterOverlayWindow.overlayListener.listen((data) {
      print('[OverlayWidget] Received data: $data');
      if (data is Map) {
        setState(() {
          callerName = data['callerName'] ?? 'Unknown Caller';
          phoneNumber = data['phoneNumber'] ?? '';
          location = data['location'];
          spamScore = data['spamScore'] ?? 0;
        });
        print('[OverlayWidget] Updated state: callerName=$callerName, phoneNumber=$phoneNumber');
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _dataSubscription?.cancel();
    super.dispose();
  }

  Color _getSpamColor() {
    if (spamScore >= 70) return Colors.red;
    if (spamScore >= 40) return Colors.orange;
    return Colors.green;
  }

  String _getSpamLabel() {
    if (spamScore >= 70) return 'High Spam Risk';
    if (spamScore >= 40) return 'Suspected Spam';
    return 'Verified Caller';
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: ScaleTransition(
        scale: _animation,
        child: Container(
          margin: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.3),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Header with spam indicator
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: _getSpamColor().withOpacity(0.1),
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(16),
                    topRight: Radius.circular(16),
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      _getSpamColor() == Colors.red
                          ? Icons.warning_rounded
                          : _getSpamColor() == Colors.orange
                          ? Icons.info_outline
                          : Icons.verified_rounded,
                      color: _getSpamColor(),
                      size: 24,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        _getSpamLabel(),
                        style: TextStyle(
                          color: _getSpamColor(),
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: _getSpamColor(),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        '$spamScore%',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              // Caller info
              Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    CircleAvatar(
                      radius: 40,
                      backgroundColor: _getSpamColor().withOpacity(0.2),
                      child: Text(
                        callerName.isNotEmpty
                            ? callerName[0].toUpperCase()
                            : '?',
                        style: TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                          color: _getSpamColor(),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      callerName,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      phoneNumber,
                      style: TextStyle(fontSize: 16, color: Colors.grey[600]),
                    ),
                    if (location != null) ...[
                      const SizedBox(height: 4),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.location_on,
                            size: 16,
                            color: Colors.grey[600],
                          ),
                          const SizedBox(width: 4),
                          Text(
                            location!,
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.grey[600],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              // Actions
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  borderRadius: const BorderRadius.only(
                    bottomLeft: Radius.circular(16),
                    bottomRight: Radius.circular(16),
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: TextButton.icon(
                        onPressed: () => FlutterOverlayWindow.closeOverlay(),
                        icon: const Icon(Icons.close),
                        label: const Text('Dismiss'),
                        style: TextButton.styleFrom(
                          foregroundColor: Colors.grey[700],
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () {},
                        icon: const Icon(Icons.block),
                        label: const Text('Block'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red,
                          foregroundColor: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
