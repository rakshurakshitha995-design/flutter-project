import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/contact_model.dart';
import '../constants/app_constants.dart';

/// CRUD operations for Safe Circle contacts in Firestore
class ContactService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Add a new trusted contact
  Future<ContactModel> addContact({
    required String userId,
    required String name,
    required String phone,
    required String relationship,
  }) async {
    final docRef = _firestore.collection(AppConstants.contactsCollection).doc();
    final contact = ContactModel(
      id: docRef.id,
      userId: userId,
      name: name,
      phone: phone,
      relationship: relationship,
      addedAt: DateTime.now(),
    );
    await docRef.set(contact.toFirestore());
    return contact;
  }

  /// Update an existing contact
  Future<void> updateContact(ContactModel contact) async {
    await _firestore
        .collection(AppConstants.contactsCollection)
        .doc(contact.id)
        .update({
      'name': contact.name,
      'phone': contact.phone,
      'relationship': contact.relationship,
    });
  }

  /// Delete a contact by ID
  Future<void> deleteContact(String contactId) async {
    await _firestore
        .collection(AppConstants.contactsCollection)
        .doc(contactId)
        .delete();
  }

  /// Fetch all contacts for a user as a real-time stream
  Stream<List<ContactModel>> getContactsStream(String userId) {
    return _firestore
        .collection(AppConstants.contactsCollection)
        .where('userId', isEqualTo: userId)
        .orderBy('addedAt', descending: false)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => ContactModel.fromFirestore(doc))
            .toList());
  }

  /// One-time fetch of all contacts
  Future<List<ContactModel>> getContacts(String userId) async {
    final snapshot = await _firestore
        .collection(AppConstants.contactsCollection)
        .where('userId', isEqualTo: userId)
        .get();
    return snapshot.docs.map((doc) => ContactModel.fromFirestore(doc)).toList();
  }
}
