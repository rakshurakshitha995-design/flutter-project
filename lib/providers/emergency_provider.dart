import 'package:flutter/material.dart';
import '../models/emergency_model.dart';
import '../models/contact_model.dart';
import '../services/emergency_service.dart';
import '../services/audio_service.dart';

enum EmergencyStatus { idle, activating, active, resolving }

/// SOS emergency state — active emergency, recording, history
class EmergencyProvider extends ChangeNotifier {
  final EmergencyService _emergencyService = EmergencyService();
  final AudioService _audioService = AudioService.instance;

  EmergencyStatus _status = EmergencyStatus.idle;
  EmergencyModel? _activeEmergency;
  List<EmergencyModel> _history = [];
  bool _isRecording = false;
  double _uploadProgress = 0.0;
  String? _error;

  EmergencyStatus get status => _status;
  EmergencyModel? get activeEmergency => _activeEmergency;
  List<EmergencyModel> get history => _history;
  bool get isRecording => _isRecording;
  double get uploadProgress => _uploadProgress;
  String? get error => _error;
  bool get isActive => _status == EmergencyStatus.active;

  /// Trigger SOS — the main emergency flow
  Future<void> triggerSOS({
    required String userId,
    required String userName,
    required String userPhone,
    required List<ContactModel> contacts,
  }) async {
    if (_status != EmergencyStatus.idle) return;
    _setStatus(EmergencyStatus.activating);
    _error = null;

    try {
      // 1. Create emergency in Firestore + notify contacts
      final emergency = await _emergencyService.triggerSOS(
        userId: userId,
        userName: userName,
        userPhone: userPhone,
        contacts: contacts,
      );

      if (emergency == null) {
        _error = 'Could not fetch location. Check GPS settings.';
        _setStatus(EmergencyStatus.idle);
        return;
      }

      _activeEmergency = emergency;
      _setStatus(EmergencyStatus.active);

      // 2. Start audio recording automatically
      _isRecording = true;
      notifyListeners();
      final audioPath = await _audioService.startRecording();

      // 3. Upload audio when recording completes (after 30s)
      if (audioPath != null) {
        final url = await _audioService.uploadRecording(
          userId: userId,
          emergencyId: emergency.id,
          filePath: audioPath,
          onProgress: (progress) {
            _uploadProgress = progress;
            notifyListeners();
          },
        );
        _isRecording = false;
        if (url != null) {
          await _emergencyService.updateAudioUrl(emergency.id, url);
        }
        notifyListeners();
      }
    } catch (e) {
      _error = e.toString();
      _setStatus(EmergencyStatus.idle);
    }
  }

  /// Stop the active emergency
  Future<void> stopEmergency() async {
    if (_activeEmergency == null) return;
    _setStatus(EmergencyStatus.resolving);

    try {
      // Stop any ongoing recording
      if (_audioService.isRecording) {
        await _audioService.stopRecording();
        _isRecording = false;
      }

      await _emergencyService.resolveEmergency(_activeEmergency!.id);
      _activeEmergency = null;
      _setStatus(EmergencyStatus.idle);
    } catch (e) {
      _error = e.toString();
      _setStatus(EmergencyStatus.active); // Revert
    }
  }

  /// Load emergency history for a user
  void listenToHistory(String userId) {
    _emergencyService.getEmergencyHistory(userId).listen((list) {
      _history = list;
      notifyListeners();
    });
  }

  void _setStatus(EmergencyStatus s) {
    _status = s;
    notifyListeners();
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}
