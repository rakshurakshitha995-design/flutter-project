import 'package:cloud_firestore/cloud_firestore.dart';

/// Represents an app user stored in Firestore
class UserModel {
  final String uid;
  final String name;
  final String phone;
  final String role; // 'user' or 'volunteer'
  final bool isVolunteerActive;
  final GeoPoint? lastLocation;
  final DateTime createdAt;
  final String? fcmToken;

  const UserModel({
    required this.uid,
    required this.name,
    required this.phone,
    required this.role,
    this.isVolunteerActive = false,
    this.lastLocation,
    required this.createdAt,
    this.fcmToken,
  });

  /// Create UserModel from Firestore document snapshot
  factory UserModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return UserModel(
      uid: doc.id,
      name: data['name'] ?? '',
      phone: data['phone'] ?? '',
      role: data['role'] ?? 'user',
      isVolunteerActive: data['isVolunteerActive'] ?? false,
      lastLocation: data['lastLocation'] as GeoPoint?,
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      fcmToken: data['fcmToken'],
    );
  }

  /// Convert UserModel to Firestore-compatible map
  Map<String, dynamic> toFirestore() {
    return {
      'name': name,
      'phone': phone,
      'role': role,
      'isVolunteerActive': isVolunteerActive,
      'lastLocation': lastLocation,
      'createdAt': Timestamp.fromDate(createdAt),
      'fcmToken': fcmToken,
    };
  }

  /// Create a copy with updated fields
  UserModel copyWith({
    String? name,
    String? phone,
    String? role,
    bool? isVolunteerActive,
    GeoPoint? lastLocation,
    String? fcmToken,
  }) {
    return UserModel(
      uid: uid,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      role: role ?? this.role,
      isVolunteerActive: isVolunteerActive ?? this.isVolunteerActive,
      lastLocation: lastLocation ?? this.lastLocation,
      createdAt: createdAt,
      fcmToken: fcmToken ?? this.fcmToken,
    );
  }

  bool get isVolunteer => role == 'volunteer';

  @override
  String toString() => 'UserModel(uid: $uid, name: $name, phone: $phone, role: $role)';
}
