import 'dart:io';
import 'package:record/record.dart';
import 'package:path_provider/path_provider.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:permission_handler/permission_handler.dart';
import '../constants/app_constants.dart';

/// Handles automatic audio recording during SOS and upload to Firebase Storage
class AudioService {
  static AudioService? _instance;
  AudioService._();
  static AudioService get instance => _instance ??= AudioService._();

  final AudioRecorder _recorder = AudioRecorder();
  bool _isRecording = false;
  String? _currentFilePath;

  bool get isRecording => _isRecording;

  /// Request microphone permission
  Future<bool> requestMicPermission() async {
    final status = await Permission.microphone.request();
    return status == PermissionStatus.granted;
  }

  /// Start a 30-second automatic recording
  Future<String?> startRecording() async {
    try {
      final hasPermission = await requestMicPermission();
      if (!hasPermission) return null;

      final dir = await getTemporaryDirectory();
      final path =
          '${dir.path}/sos_${DateTime.now().millisecondsSinceEpoch}.m4a';

      await _recorder.start(
        const RecordConfig(
          encoder: AudioEncoder.aacLc,
          bitRate: 128000,
          sampleRate: 44100,
        ),
        path: path,
      );

      _isRecording = true;
      _currentFilePath = path;

      // Auto-stop after 30 seconds
      Future.delayed(
          Duration(seconds: AppConstants.recordingDurationSeconds), () {
        if (_isRecording) stopRecording();
      });

      return path;
    } catch (e) {
      _isRecording = false;
      return null;
    }
  }

  /// Stop recording and return the file path
  Future<String?> stopRecording() async {
    if (!_isRecording) return _currentFilePath;
    try {
      final path = await _recorder.stop();
      _isRecording = false;
      return path;
    } catch (e) {
      _isRecording = false;
      return null;
    }
  }

  /// Upload recorded audio to Firebase Storage
  /// Returns the download URL on success
  Future<String?> uploadRecording({
    required String userId,
    required String emergencyId,
    required String filePath,
    Function(double progress)? onProgress,
  }) async {
    try {
      final file = File(filePath);
      if (!file.existsSync()) return null;

      final storagePath =
          AppConstants.audioStoragePath(userId, emergencyId);
      final ref = FirebaseStorage.instance.ref().child(storagePath);

      final uploadTask = ref.putFile(
        file,
        SettableMetadata(contentType: 'audio/m4a'),
      );

      // Track upload progress
      uploadTask.snapshotEvents.listen((snapshot) {
        if (onProgress != null && snapshot.totalBytes > 0) {
          onProgress(snapshot.bytesTransferred / snapshot.totalBytes);
        }
      });

      final snapshot = await uploadTask;
      return await snapshot.ref.getDownloadURL();
    } catch (e) {
      return null;
    }
  }

  /// Clean up resources
  Future<void> dispose() async {
    if (_isRecording) await stopRecording();
    await _recorder.dispose();
  }
}
