import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:geolocator/geolocator.dart';
import '../models/emergency_model.dart';
import '../models/contact_model.dart';
import '../models/volunteer_model.dart';
import '../constants/app_constants.dart';
import 'location_service.dart';
import 'notification_service.dart';

/// Core SOS emergency flow — creates, notifies, and resolves emergencies
class EmergencyService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final LocationService _locationService = LocationService.instance;

  /// Trigger SOS: create Firestore record + notify everyone
  Future<EmergencyModel?> triggerSOS({
    required String userId,
    required String userName,
    required String userPhone,
    required List<ContactModel> contacts,
  }) async {
    try {
      // 1. Get current location
      final position = await _locationService.getCurrentPosition();
      if (position == null) return null;

      final geoPoint = GeoPoint(position.latitude, position.longitude);
      final mapsLink = _locationService.generateMapsLink(
          position.latitude, position.longitude);

      // 2. Find nearby volunteers (within 500m)
      final nearbyVolunteers = await _findNearbyVolunteers(geoPoint);

      // 3. Create emergency document in Firestore
      final docRef = _firestore.collection(AppConstants.emergenciesCollection).doc();
      final emergency = EmergencyModel(
        id: docRef.id,
        userId: userId,
        userName: userName,
        userPhone: userPhone,
        location: geoPoint,
        mapsLink: mapsLink,
        status: AppConstants.statusActive,
        triggeredAt: DateTime.now(),
        notifiedContacts: contacts.map((c) => c.phone).toList(),
        notifiedVolunteers: nearbyVolunteers.map((v) => v.uid).toList(),
      );
      await docRef.set(emergency.toFirestore());

      // 4. Send push notification to contacts' FCM tokens
      final alertMessage = AppStrings.emergencyMessage(mapsLink);
      await NotificationService.instance.sendEmergencyAlert(
        title: '🆘 Emergency Alert from $userName',
        body: alertMessage,
        emergencyId: docRef.id,
        contactPhones: contacts.map((c) => c.phone).toList(),
        volunteerUids: nearbyVolunteers.map((v) => v.uid).toList(),
      );

      return emergency;
    } catch (e) {
      rethrow;
    }
  }

  /// Resolve an active emergency
  Future<void> resolveEmergency(String emergencyId) async {
    await _firestore
        .collection(AppConstants.emergenciesCollection)
        .doc(emergencyId)
        .update({
      'status': AppConstants.statusResolved,
      'resolvedAt': Timestamp.fromDate(DateTime.now()),
    });
  }

  /// Update audio URL after recording upload
  Future<void> updateAudioUrl(String emergencyId, String audioUrl) async {
    await _firestore
        .collection(AppConstants.emergenciesCollection)
        .doc(emergencyId)
        .update({'audioUrl': audioUrl});
  }

  /// Fetch emergency history for a user (real-time stream)
  Stream<List<EmergencyModel>> getEmergencyHistory(String userId) {
    return _firestore
        .collection(AppConstants.emergenciesCollection)
        .where('userId', isEqualTo: userId)
        .orderBy('triggeredAt', descending: true)
        .limit(20)
        .snapshots()
        .map((s) => s.docs.map((d) => EmergencyModel.fromFirestore(d)).toList());
  }

  /// Get a single emergency document as a stream (for live tracking)
  Stream<EmergencyModel?> getEmergencyStream(String emergencyId) {
    return _firestore
        .collection(AppConstants.emergenciesCollection)
        .doc(emergencyId)
        .snapshots()
        .map((doc) => doc.exists ? EmergencyModel.fromFirestore(doc) : null);
  }

  /// Find volunteers within the defined radius from the emergency location
  Future<List<VolunteerModel>> _findNearbyVolunteers(GeoPoint location) async {
    try {
      final snapshot = await _firestore
          .collection(AppConstants.volunteersCollection)
          .where('isActive', isEqualTo: true)
          .get();

      final nearby = <VolunteerModel>[];
      for (final doc in snapshot.docs) {
        final volunteer = VolunteerModel.fromFirestore(doc);
        final distance = _locationService.distanceBetween(
            location, volunteer.location);
        if (distance <= AppConstants.volunteerRadiusMeters) {
          nearby.add(volunteer);
        }
      }
      return nearby;
    } catch (_) {
      return [];
    }
  }
}

// Avoids circular import — inline here for simplicity
class AppStrings {
  static String emergencyMessage(String mapsLink) =>
      'Emergency Alert! I need help. My current location: $mapsLink';
}
