import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:geolocator/geolocator.dart';
import '../models/volunteer_model.dart';
import '../constants/app_constants.dart';
import 'location_service.dart';

/// Manages volunteer mode — registration, location updates, and nearby search
class VolunteerService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final LocationService _locationService = LocationService.instance;

  /// Enable volunteer mode — start broadcasting location
  Future<void> enableVolunteerMode({
    required String uid,
    required String name,
    required String phone,
  }) async {
    final position = await _locationService.getCurrentPosition();
    if (position == null) return;

    final volunteer = VolunteerModel(
      uid: uid,
      name: name,
      phone: phone,
      location: GeoPoint(position.latitude, position.longitude),
      lastUpdated: DateTime.now(),
      isActive: true,
    );

    await _firestore
        .collection(AppConstants.volunteersCollection)
        .doc(uid)
        .set(volunteer.toFirestore());

    // Also update user document
    await _firestore
        .collection(AppConstants.usersCollection)
        .doc(uid)
        .update({'isVolunteerActive': true});

    // Start live location updates
    _locationService.startVolunteerLocationUpdates(
      volunteerId: uid,
      onLocationUpdate: (pos) => _updateVolunteerLocation(uid, pos),
    );
  }

  /// Disable volunteer mode — stop broadcasting
  Future<void> disableVolunteerMode(String uid) async {
    await _firestore
        .collection(AppConstants.volunteersCollection)
        .doc(uid)
        .update({'isActive': false});

    await _firestore
        .collection(AppConstants.usersCollection)
        .doc(uid)
        .update({'isVolunteerActive': false});
  }

  /// Update location document in Firestore
  Future<void> _updateVolunteerLocation(String uid, Position position) async {
    await _firestore
        .collection(AppConstants.volunteersCollection)
        .doc(uid)
        .update({
      'location': GeoPoint(position.latitude, position.longitude),
      'lastUpdated': Timestamp.fromDate(DateTime.now()),
    });
  }

  /// Get nearby volunteers as a stream (for live tracking)
  Stream<List<VolunteerModel>> getNearbyVolunteersStream(GeoPoint center) {
    return _firestore
        .collection(AppConstants.volunteersCollection)
        .where('isActive', isEqualTo: true)
        .snapshots()
        .map((snapshot) {
      final volunteers = <VolunteerModel>[];
      for (final doc in snapshot.docs) {
        final vol = VolunteerModel.fromFirestore(doc);
        final distance = _locationService.distanceBetween(center, vol.location);
        if (distance <= AppConstants.volunteerRadiusMeters) {
          volunteers.add(vol);
        }
      }
      return volunteers;
    });
  }

  /// One-time fetch of nearby volunteers (used during SOS trigger)
  Future<List<VolunteerModel>> getNearbyVolunteers(GeoPoint center) async {
    final snapshot = await _firestore
        .collection(AppConstants.volunteersCollection)
        .where('isActive', isEqualTo: true)
        .get();

    return snapshot.docs
        .map((doc) => VolunteerModel.fromFirestore(doc))
        .where((vol) {
      final dist = _locationService.distanceBetween(center, vol.location);
      return dist <= AppConstants.volunteerRadiusMeters;
    }).toList();
  }
}
