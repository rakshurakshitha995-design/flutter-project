import 'package:cloud_firestore/cloud_firestore.dart';

/// Active volunteer location data stored in Firestore
class VolunteerModel {
  final String uid;
  final String name;
  final String phone;
  final GeoPoint location;
  final DateTime lastUpdated;
  final bool isActive;

  const VolunteerModel({
    required this.uid,
    required this.name,
    required this.phone,
    required this.location,
    required this.lastUpdated,
    this.isActive = true,
  });

  factory VolunteerModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return VolunteerModel(
      uid: doc.id,
      name: data['name'] ?? '',
      phone: data['phone'] ?? '',
      location: data['location'] as GeoPoint,
      lastUpdated: (data['lastUpdated'] as Timestamp).toDate(),
      isActive: data['isActive'] ?? true,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'name': name,
      'phone': phone,
      'location': location,
      'lastUpdated': Timestamp.fromDate(lastUpdated),
      'isActive': isActive,
    };
  }

  @override
  String toString() => 'VolunteerModel(uid: $uid, name: $name, isActive: $isActive)';
}
