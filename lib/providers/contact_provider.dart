import 'package:flutter/material.dart';
import '../models/contact_model.dart';
import '../services/contact_service.dart';

/// Safe Circle contacts state
class ContactProvider extends ChangeNotifier {
  final ContactService _contactService = ContactService();

  List<ContactModel> _contacts = [];
  bool _isLoading = false;
  String? _error;

  List<ContactModel> get contacts => _contacts;
  bool get isLoading => _isLoading;
  String? get error => _error;
  int get contactCount => _contacts.length;

  /// Subscribe to real-time contact updates
  void listenToContacts(String userId) {
    _contactService.getContactsStream(userId).listen(
      (contacts) {
        _contacts = contacts;
        notifyListeners();
      },
      onError: (e) {
        _error = e.toString();
        notifyListeners();
      },
    );
  }

  /// Add a new contact to Safe Circle
  Future<void> addContact({
    required String userId,
    required String name,
    required String phone,
    required String relationship,
  }) async {
    _setLoading(true);
    _error = null;
    try {
      await _contactService.addContact(
        userId: userId,
        name: name,
        phone: phone,
        relationship: relationship,
      );
    } catch (e) {
      _error = e.toString();
    } finally {
      _setLoading(false);
    }
  }

  /// Update an existing contact
  Future<void> updateContact(ContactModel contact) async {
    _setLoading(true);
    _error = null;
    try {
      await _contactService.updateContact(contact);
    } catch (e) {
      _error = e.toString();
    } finally {
      _setLoading(false);
    }
  }

  /// Delete a contact
  Future<void> deleteContact(String contactId) async {
    _error = null;
    try {
      await _contactService.deleteContact(contactId);
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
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
