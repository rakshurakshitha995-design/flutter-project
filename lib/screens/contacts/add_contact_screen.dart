import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/contact_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/contact_provider.dart';
import '../../utils/validators.dart';
import '../../utils/helpers.dart';
import '../../constants/app_colors.dart';
import '../../constants/app_strings.dart';
import '../../widgets/loading_overlay.dart';

/// Add or edit a trusted contact
class AddContactScreen extends StatefulWidget {
  final ContactModel? existingContact;

  const AddContactScreen({super.key, this.existingContact});

  @override
  State<AddContactScreen> createState() => _AddContactScreenState();
}

class _AddContactScreenState extends State<AddContactScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _phoneController;
  late final TextEditingController _relationshipController;

  bool get _isEditing => widget.existingContact != null;

  @override
  void initState() {
    super.initState();
    _nameController =
        TextEditingController(text: widget.existingContact?.name ?? '');
    _phoneController =
        TextEditingController(text: widget.existingContact?.phone ?? '');
    _relationshipController = TextEditingController(
        text: widget.existingContact?.relationship ?? '');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _relationshipController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    final auth = context.read<AuthProvider>();
    final contacts = context.read<ContactProvider>();

    if (_isEditing) {
      final updated = widget.existingContact!.copyWith(
        name: _nameController.text.trim(),
        phone: Validators.formatPhone(_phoneController.text.trim()),
        relationship: _relationshipController.text.trim(),
      );
      await contacts.updateContact(updated);
    } else {
      await contacts.addContact(
        userId: auth.user!.uid,
        name: _nameController.text.trim(),
        phone: Validators.formatPhone(_phoneController.text.trim()),
        relationship: _relationshipController.text.trim(),
      );
    }

    if (!mounted) return;
    if (contacts.error != null) {
      Helpers.showSnackBar(context, contacts.error!, isError: true);
    } else {
      Helpers.showSnackBar(context,
          _isEditing ? 'Contact updated' : 'Contact added to Safe Circle');
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing
            ? AppStrings.editContact
            : AppStrings.addContact),
      ),
      body: Consumer<ContactProvider>(
        builder: (context, contacts, _) => LoadingWrapper(
          isLoading: contacts.isLoading,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Contact Details',
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'This person will be alerted in an emergency.',
                    style: TextStyle(
                        color: AppColors.textSecondary, fontSize: 13),
                  ),
                  const SizedBox(height: 28),
                  TextFormField(
                    controller: _nameController,
                    style: const TextStyle(color: AppColors.textPrimary),
                    decoration: const InputDecoration(
                      labelText: AppStrings.contactName,
                      prefixIcon: Icon(Icons.person_outline,
                          color: AppColors.textSecondary),
                    ),
                    validator: Validators.name,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _phoneController,
                    keyboardType: TextInputType.phone,
                    style: const TextStyle(color: AppColors.textPrimary),
                    decoration: const InputDecoration(
                      labelText: AppStrings.phoneNumber,
                      hintText: '+91 XXXXX XXXXX',
                      prefixIcon: Icon(Icons.phone_outlined,
                          color: AppColors.textSecondary),
                    ),
                    validator: Validators.phone,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _relationshipController,
                    style: const TextStyle(color: AppColors.textPrimary),
                    decoration: const InputDecoration(
                      labelText: AppStrings.relationship,
                      hintText: 'e.g. Mother, Sister, Friend',
                      prefixIcon: Icon(Icons.favorite_outline,
                          color: AppColors.textSecondary),
                    ),
                    validator: Validators.relationship,
                  ),
                  const SizedBox(height: 36),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: contacts.isLoading ? null : _save,
                      child: Text(_isEditing ? 'Save Changes' : 'Add Contact'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
