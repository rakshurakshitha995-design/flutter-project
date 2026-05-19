import 'package:cloud_firestore/cloud_firestore.dart';

/// Trusted contact (Safe Circle member) model
class ContactModel {
  final String id;
  final String userId; // Owner's UID
  final String name;
  final String phone;
  final String relationship;
  final DateTime addedAt;

  const ContactModel({
    required this.id,
    required this.userId,
    required this.name,
    required this.phone,
    required this.relationship,
    required this.addedAt,
  });

  /// Create from Firestore document
  factory ContactModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return ContactModel(
      id: doc.id,
      userId: data['userId'] ?? '',
      name: data['name'] ?? '',
      phone: data['phone'] ?? '',
      relationship: data['relationship'] ?? '',
      addedAt: (data['addedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  /// Convert to Firestore map
  Map<String, dynamic> toFirestore() {
    return {
      'userId': userId,
      'name': name,
      'phone': phone,
      'relationship': relationship,
      'addedAt': Timestamp.fromDate(addedAt),
    };
  }

  ContactModel copyWith({
    String? name,
    String? phone,
    String? relationship,
  }) {
    return ContactModel(
      id: id,
      userId: userId,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      relationship: relationship ?? this.relationship,
      addedAt: addedAt,
    );
  }

  @override
  String toString() => 'ContactModel(id: $id, name: $name, phone: $phone)';
}
