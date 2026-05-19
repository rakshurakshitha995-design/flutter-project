import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../../models/emergency_model.dart';
import '../../providers/emergency_provider.dart';
import '../../services/emergency_service.dart';
import '../../constants/app_colors.dart';
import '../../constants/app_constants.dart';
import '../../utils/helpers.dart';
import '../../widgets/glass_card.dart';

/// Live emergency tracking screen — map, countdown, recording status
class EmergencyScreen extends StatefulWidget {
  final String emergencyId;

  const EmergencyScreen({super.key, required this.emergencyId});

  @override
  State<EmergencyScreen> createState() => _EmergencyScreenState();
}

class _EmergencyScreenState extends State<EmergencyScreen>
    with SingleTickerProviderStateMixin {
  final EmergencyService _emergencyService = EmergencyService();
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;
  Timer? _countdownTimer;
  int _secondsElapsed = 0;
  GoogleMapController? _mapController;
  EmergencyModel? _emergency;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    )..repeat(reverse: true);
    _pulseAnimation =
        Tween<double>(begin: 0.9, end: 1.1).animate(_pulseController);

    _startCountdown();
    _listenToEmergency();
  }

  void _startCountdown() {
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() => _secondsElapsed++);
    });
  }

  void _listenToEmergency() {
    _emergencyService
        .getEmergencyStream(widget.emergencyId)
        .listen((emergency) {
      if (mounted) setState(() => _emergency = emergency);
    });
  }

  String get _elapsedFormatted {
    final mins = _secondsElapsed ~/ 60;
    final secs = _secondsElapsed % 60;
    return '${mins.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';
  }

  Future<void> _stopEmergency() async {
    final confirm = await Helpers.showConfirmDialog(
      context,
      title: 'Stop Emergency?',
      message:
          'Are you safe? This will notify your contacts that the emergency is resolved.',
      confirmText: 'Yes, I am safe',
      cancelText: 'Cancel',
    );
    if (!confirm) return;

    await context.read<EmergencyProvider>().stopEmergency();
    if (mounted) Navigator.pop(context);
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _countdownTimer?.cancel();
    _mapController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final emergency = _emergency;
    final emergencyProvider = context.watch<EmergencyProvider>();

    return Scaffold(
      body: Stack(
        children: [
          // Google Map background
          if (emergency != null)
            GoogleMap(
              initialCameraPosition: CameraPosition(
                target: LatLng(
                  emergency.location.latitude,
                  emergency.location.longitude,
                ),
                zoom: 15,
              ),
              onMapCreated: (c) => _mapController = c,
              myLocationEnabled: true,
              myLocationButtonEnabled: false,
              zoomControlsEnabled: false,
              markers: {
                Marker(
                  markerId: const MarkerId('user'),
                  position: LatLng(
                    emergency.location.latitude,
                    emergency.location.longitude,
                  ),
                  icon: BitmapDescriptor.defaultMarkerWithHue(
                      BitmapDescriptor.hueRed),
                  infoWindow: InfoWindow(
                    title: emergency.userName,
                    snippet: 'Emergency Location',
                  ),
                ),
                // Demo volunteer markers
                ...AppConstants.demoVolunteers.asMap().entries.map((entry) {
                  return Marker(
                    markerId: MarkerId('vol_${entry.key}'),
                    position: LatLng(
                      emergency.location.latitude + (entry.key + 1) * 0.001,
                      emergency.location.longitude + (entry.key + 1) * 0.001,
                    ),
                    icon: BitmapDescriptor.defaultMarkerWithHue(
                        BitmapDescriptor.hueBlue),
                    infoWindow: InfoWindow(
                      title: entry.value['name'] as String,
                      snippet:
                          '${Helpers.formatDistance((entry.value['distance'] as int).toDouble())} away',
                    ),
                  );
                }),
              },
            )
          else
            Container(color: AppColors.background),

          // Overlay
          SafeArea(
            child: Column(
              children: [
                // Top bar — EMERGENCY ACTIVE badge + elapsed time
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      AnimatedBuilder(
                        animation: _pulseAnimation,
                        builder: (_, child) => Transform.scale(
                          scale: _pulseAnimation.value,
                          child: child,
                        ),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 8),
                          decoration: BoxDecoration(
                            color: AppColors.primary,
                            borderRadius: BorderRadius.circular(20),
                            boxShadow: [
                              BoxShadow(
                                  color: AppColors.primary.withOpacity(0.5),
                                  blurRadius: 12),
                            ],
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.warning_rounded,
                                  color: Colors.white, size: 16),
                              SizedBox(width: 6),
                              Text(
                                'EMERGENCY ACTIVE',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 12,
                                  letterSpacing: 1,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(
                          color: AppColors.surface.withOpacity(0.9),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.timer_outlined,
                                color: AppColors.textSecondary, size: 14),
                            const SizedBox(width: 6),
                            Text(
                              _elapsedFormatted,
                              style: const TextStyle(
                                color: AppColors.textPrimary,
                                fontWeight: FontWeight.w700,
                                fontSize: 14,
                                fontFamily: 'monospace',
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                const Spacer(),

                // Bottom panel
                Container(
                  margin: const EdgeInsets.all(16),
                  child: GlassCard(
                    blur: 15,
                    color: AppColors.surface.withOpacity(0.92),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Recording status
                        if (emergencyProvider.isRecording)
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 8),
                            margin: const EdgeInsets.only(bottom: 12),
                            decoration: BoxDecoration(
                              color: AppColors.error.withOpacity(0.15),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                  color: AppColors.error.withOpacity(0.3)),
                            ),
                            child: Row(
                              children: [
                                AnimatedBuilder(
                                  animation: _pulseAnimation,
                                  builder: (_, __) => Container(
                                    width: 10,
                                    height: 10,
                                    decoration: BoxDecoration(
                                      color: AppColors.error.withOpacity(
                                          _pulseAnimation.value - 0.5),
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                const Text(
                                  'Audio Recording Active',
                                  style: TextStyle(
                                      color: AppColors.error, fontSize: 12),
                                ),
                                const Spacer(),
                                Text(
                                  '${AppConstants.recordingDurationSeconds}s',
                                  style: const TextStyle(
                                      color: AppColors.error, fontSize: 12),
                                ),
                              ],
                            ),
                          ),

                        // Notified contacts
                        if (emergency != null &&
                            emergency.notifiedContacts.isNotEmpty) ...[
                          Text(
                            '${emergency.notifiedContacts.length} contacts notified',
                            style: const TextStyle(
                              color: AppColors.textPrimary,
                              fontWeight: FontWeight.w700,
                              fontSize: 14,
                            ),
                          ),
                          const SizedBox(height: 8),
                        ],

                        // Demo nearby volunteers
                        const Text(
                          'Nearby Volunteers',
                          style: TextStyle(
                            color: AppColors.textPrimary,
                            fontWeight: FontWeight.w700,
                            fontSize: 14,
                          ),
                        ),
                        const SizedBox(height: 8),
                        ...AppConstants.demoVolunteers.map((v) => Padding(
                              padding: const EdgeInsets.only(bottom: 6),
                              child: Row(
                                children: [
                                  Container(
                                    width: 28,
                                    height: 28,
                                    decoration: BoxDecoration(
                                      color: AppColors.info.withOpacity(0.2),
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Icon(
                                        Icons.volunteer_activism_outlined,
                                        color: AppColors.info,
                                        size: 14),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Text(v['name'] as String,
                                        style: const TextStyle(
                                            color: AppColors.textPrimary,
                                            fontSize: 13)),
                                  ),
                                  Text(
                                    Helpers.formatDistance(
                                        (v['distance'] as int).toDouble()),
                                    style: const TextStyle(
                                        color: AppColors.textSecondary,
                                        fontSize: 12),
                                  ),
                                ],
                              ),
                            )),

                        const SizedBox(height: 16),
                        // Stop button
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            onPressed: emergencyProvider.status ==
                                    EmergencyStatus.resolving
                                ? null
                                : _stopEmergency,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.success,
                            ),
                            icon: const Icon(Icons.check_circle_outline),
                            label: const Text('I am Safe — Stop Emergency'),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
