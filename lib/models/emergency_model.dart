import 'package:cloud_firestore/cloud_firestore.dart';

/// Emergency event model stored in Firestore
class EmergencyModel {
  final String id;
  final String userId;
  final String userName;
  final String userPhone;
  final GeoPoint location;
  final String mapsLink;
  final String status; // 'active' or 'resolved'
  final DateTime triggeredAt;
  final DateTime? resolvedAt;
  final String? audioUrl; // Firebase Storage URL of recorded audio
  final List<String> notifiedContacts; // list of contact phone numbers
  final List<String> notifiedVolunteers; // list of volunteer UIDs

  const EmergencyModel({
    required this.id,
    required this.userId,
    required this.userName,
    required this.userPhone,
    required this.location,
    required this.mapsLink,
    required this.status,
    required this.triggeredAt,
    this.resolvedAt,
    this.audioUrl,
    this.notifiedContacts = const [],
    this.notifiedVolunteers = const [],
  });

  /// Create from Firestore document
  factory EmergencyModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return EmergencyModel(
      id: doc.id,
      userId: data['userId'] ?? '',
      userName: data['userName'] ?? '',
      userPhone: data['userPhone'] ?? '',
      location: data['location'] as GeoPoint,
      mapsLink: data['mapsLink'] ?? '',
      status: data['status'] ?? 'active',
      triggeredAt: (data['triggeredAt'] as Timestamp).toDate(),
      resolvedAt: (data['resolvedAt'] as Timestamp?)?.toDate(),
      audioUrl: data['audioUrl'],
      notifiedContacts: List<String>.from(data['notifiedContacts'] ?? []),
      notifiedVolunteers: List<String>.from(data['notifiedVolunteers'] ?? []),
    );
  }

  /// Convert to Firestore map
  Map<String, dynamic> toFirestore() {
    return {
      'userId': userId,
      'userName': userName,
      'userPhone': userPhone,
      'location': location,
      'mapsLink': mapsLink,
      'status': status,
      'triggeredAt': Timestamp.fromDate(triggeredAt),
      'resolvedAt': resolvedAt != null ? Timestamp.fromDate(resolvedAt!) : null,
      'audioUrl': audioUrl,
      'notifiedContacts': notifiedContacts,
      'notifiedVolunteers': notifiedVolunteers,
    };
  }

  EmergencyModel copyWith({
    String? status,
    DateTime? resolvedAt,
    String? audioUrl,
    List<String>? notifiedContacts,
    List<String>? notifiedVolunteers,
  }) {
    return EmergencyModel(
      id: id,
      userId: userId,
      userName: userName,
      userPhone: userPhone,
      location: location,
      mapsLink: mapsLink,
      status: status ?? this.status,
      triggeredAt: triggeredAt,
      resolvedAt: resolvedAt ?? this.resolvedAt,
      audioUrl: audioUrl ?? this.audioUrl,
      notifiedContacts: notifiedContacts ?? this.notifiedContacts,
      notifiedVolunteers: notifiedVolunteers ?? this.notifiedVolunteers,
    );
  }

  bool get isActive => status == 'active';

  @override
  String toString() => 'EmergencyModel(id: $id, userId: $userId, status: $status)';
}
