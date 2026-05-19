import 'dart:math';
import 'package:sensors_plus/sensors_plus.dart';
import '../constants/app_constants.dart';

/// Detects shake gestures using accelerometer and triggers SOS callback
class ShakeService {
  static ShakeService? _instance;
  ShakeService._();
  static ShakeService get instance => _instance ??= ShakeService._();

  bool _isListening = false;
  DateTime? _lastShakeTime;
  Function()? _onShakeDetected;

  double _sensitivity = AppConstants.shakeThreshold;

  bool get isListening => _isListening;

  /// Set custom shake sensitivity (lower = more sensitive)
  void setSensitivity(double value) => _sensitivity = value;

  /// Start listening for shake events
  void startListening(Function() onShakeDetected) {
    if (_isListening) return;
    _onShakeDetected = onShakeDetected;
    _isListening = true;

    accelerometerEventStream().listen((AccelerometerEvent event) {
      if (!_isListening) return;

      // Calculate combined acceleration magnitude
      final magnitude = sqrt(
        event.x * event.x + event.y * event.y + event.z * event.z,
      );

      // Shake detected if magnitude exceeds threshold
      if (magnitude > _sensitivity) {
        _handleShake();
      }
    });
  }

  /// Process shake event with cooldown check
  void _handleShake() {
    final now = DateTime.now();

    // Enforce cooldown to prevent accidental re-triggers
    if (_lastShakeTime != null) {
      final elapsed = now.difference(_lastShakeTime!).inSeconds;
      if (elapsed < AppConstants.shakeCooldownSeconds) return;
    }

    _lastShakeTime = now;
    _onShakeDetected?.call();
  }

  /// Stop listening for shakes
  void stopListening() {
    _isListening = false;
    _onShakeDetected = null;
  }

  /// Dispose resources
  void dispose() {
    stopListening();
    _instance = null;
  }
}
