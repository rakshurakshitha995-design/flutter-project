import 'package:geolocator/geolocator.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:permission_handler/permission_handler.dart';
import '../constants/app_constants.dart';

/// Handles GPS location fetching and permission management
class LocationService {
  static LocationService? _instance;
  LocationService._();
  static LocationService get instance => _instance ??= LocationService._();

  Position? _lastKnownPosition;
  Position? get lastKnownPosition => _lastKnownPosition;

  /// Request all required location permissions
  Future<bool> requestPermissions() async {
    // Check location permission
    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.deniedForever) {
      await openAppSettings();
      return false;
    }
    if (permission == LocationPermission.denied) return false;

    // Check if location services are enabled
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      await Geolocator.openLocationSettings();
      return false;
    }
    return true;
  }

  /// Get current GPS position with high accuracy
  Future<Position?> getCurrentPosition() async {
    try {
      final hasPermission = await requestPermissions();
      if (!hasPermission) return null;

      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
        timeLimit: const Duration(seconds: 10),
      );
      _lastKnownPosition = position;
      return position;
    } catch (e) {
      // Fallback to last known position
      return await Geolocator.getLastKnownPosition();
    }
  }

  /// Generate Google Maps link from coordinates
  String generateMapsLink(double lat, double lng) {
    return AppConstants.googleMapsLink(lat, lng);
  }

  /// Convert Position to Firestore GeoPoint
  GeoPoint toGeoPoint(Position position) {
    return GeoPoint(position.latitude, position.longitude);
  }

  /// Calculate distance between two GeoPoints in meters
  double distanceBetween(GeoPoint from, GeoPoint to) {
    return Geolocator.distanceBetween(
      from.latitude,
      from.longitude,
      to.latitude,
      to.longitude,
    );
  }

  /// Stream real-time location updates (for live tracking)
  Stream<Position> getLocationStream() {
    return Geolocator.getPositionStream(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: 10, // Update every 10 meters
      ),
    );
  }

  /// Start background location updates for volunteer mode
  Future<void> startVolunteerLocationUpdates({
    required String volunteerId,
    required Function(Position) onLocationUpdate,
  }) async {
    final hasPermission = await requestPermissions();
    if (!hasPermission) return;

    Geolocator.getPositionStream(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: 20,
      ),
    ).listen((position) {
      _lastKnownPosition = position;
      onLocationUpdate(position);
    });
  }
}
