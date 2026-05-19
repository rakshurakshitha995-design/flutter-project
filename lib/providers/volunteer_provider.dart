import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/volunteer_service.dart';
import '../constants/app_constants.dart';

/// Volunteer mode state management
class VolunteerProvider extends ChangeNotifier {
  final VolunteerService _volunteerService = VolunteerService();

  bool _isVolunteerActive = false;
  bool _isLoading = false;
  String? _error;

  bool get isVolunteerActive => _isVolunteerActive;
  bool get isLoading => _isLoading;
  String? get error => _error;

  /// Load saved volunteer mode state
  Future<void> loadVolunteerState() async {
    final prefs = await SharedPreferences.getInstance();
    _isVolunteerActive = prefs.getBool(AppConstants.prefVolunteerMode) ?? false;
    notifyListeners();
  }

  /// Toggle volunteer mode on/off
  Future<void> toggleVolunteerMode({
    required String uid,
    required String name,
    required String phone,
  }) async {
    _setLoading(true);
    _error = null;
    try {
      if (_isVolunteerActive) {
        await _volunteerService.disableVolunteerMode(uid);
        _isVolunteerActive = false;
      } else {
        await _volunteerService.enableVolunteerMode(
          uid: uid,
          name: name,
          phone: phone,
        );
        _isVolunteerActive = true;
      }
      // Persist preference
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(AppConstants.prefVolunteerMode, _isVolunteerActive);
    } catch (e) {
      _error = e.toString();
    } finally {
      _setLoading(false);
    }
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }
}
