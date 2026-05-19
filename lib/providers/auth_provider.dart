import 'package:flutter/material.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';

/// Auth state — current user and login flow status
class AuthProvider extends ChangeNotifier {
  final AuthService _authService = AuthService();

  UserModel? _user;
  bool _isLoading = false;
  String? _error;
  String? _verificationId;

  UserModel? get user => _user;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isLoggedIn => _authService.isLoggedIn && _user != null;

  /// Load current user data from Firestore
  Future<void> loadUser() async {
    _setLoading(true);
    try {
      _user = await _authService.getCurrentUserData();
      _error = null;
    } catch (e) {
      _error = e.toString();
    } finally {
      _setLoading(false);
    }
  }

  /// Send OTP to phone number
  Future<void> sendOtp({
    required String phoneNumber,
    required VoidCallback onSuccess,
    required Function(String) onError,
  }) async {
    _setLoading(true);
    _error = null;
    await _authService.sendOtp(
      phoneNumber: phoneNumber,
      onCodeSent: (verificationId) {
        _verificationId = verificationId;
        _setLoading(false);
        onSuccess();
      },
      onError: (err) {
        _error = err;
        _setLoading(false);
        onError(err);
      },
    );
  }

  /// Verify OTP entered by user
  Future<bool> verifyOtp(String otp) async {
    if (_verificationId == null) return false;
    _setLoading(true);
    _error = null;
    try {
      final cred = await _authService.verifyOtp(
        verificationId: _verificationId!,
        otp: otp,
      );
      _setLoading(false);
      return cred != null;
    } catch (e) {
      _error = e.toString();
      _setLoading(false);
      return false;
    }
  }

  /// Check whether user has a profile in Firestore
  Future<bool> hasProfile() async => _authService.userProfileExists();

  /// Register new user profile
  Future<void> registerUser({
    required String name,
    required String phone,
    required String role,
    String? fcmToken,
  }) async {
    _setLoading(true);
    _error = null;
    try {
      await _authService.registerUser(
        name: name,
        phone: phone,
        role: role,
        fcmToken: fcmToken,
      );
      await loadUser();
    } catch (e) {
      _error = e.toString();
    } finally {
      _setLoading(false);
    }
  }

  /// Sign out
  Future<void> signOut() async {
    await _authService.signOut();
    _user = null;
    notifyListeners();
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}
