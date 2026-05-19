import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/contact_provider.dart';
import '../../routes/app_routes.dart';
import '../../utils/helpers.dart';
import '../../constants/app_colors.dart';
import '../../constants/app_strings.dart';
import '../../widgets/contact_tile.dart';

/// Safe Circle management — list, add, edit, delete contacts
class ContactsScreen extends StatelessWidget {
  const ContactsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.safeCircle),
        actions: [
          IconButton(
            icon: const Icon(Icons.add, color: AppColors.primary),
            onPressed: () =>
                Navigator.pushNamed(context, AppRoutes.addContact),
            tooltip: 'Add Contact',
          ),
        ],
      ),
      body: Consumer2<AuthProvider, ContactProvider>(
        builder: (context, auth, contacts, _) {
          if (contacts.isLoading) {
            return const Center(
                child: CircularProgressIndicator(color: AppColors.primary));
          }

          if (contacts.contacts.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      color: AppColors.primary.withOpacity(0.1),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.people_outline,
                        color: AppColors.primary, size: 40),
                  ),
                  const SizedBox(height: 16),
                  const Text(AppStrings.noContacts,
                      style: TextStyle(
                          color: AppColors.textPrimary,
                          fontWeight: FontWeight.w600,
                          fontSize: 16)),
                  const SizedBox(height: 6),
                  const Text(AppStrings.addFirst,
                      style: TextStyle(
                          color: AppColors.textSecondary, fontSize: 13)),
                  const SizedBox(height: 24),
                  ElevatedButton.icon(
                    onPressed: () =>
                        Navigator.pushNamed(context, AppRoutes.addContact),
                    icon: const Icon(Icons.add),
                    label: const Text(AppStrings.addContact),
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(20),
            itemCount: contacts.contacts.length,
            itemBuilder: (context, i) {
              final contact = contacts.contacts[i];
              return ContactTile(
                contact: contact,
                onEdit: () => Navigator.pushNamed(
                  context,
                  AppRoutes.addContact,
                  arguments: contact,
                ),
                onDelete: () async {
                  final confirm = await Helpers.showConfirmDialog(
                    context,
                    title: AppStrings.deleteContact,
                    message:
                        'Remove ${contact.name} from your Safe Circle?',
                    confirmText: 'Delete',
                    isDestructive: true,
                  );
                  if (confirm) {
                    await contacts.deleteContact(contact.id);
                    if (context.mounted) {
                      Helpers.showSnackBar(
                          context, '${contact.name} removed from Safe Circle');
                    }
                  }
                },
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.pushNamed(context, AppRoutes.addContact),
        backgroundColor: AppColors.primary,
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text(AppStrings.addContact,
            style: TextStyle(color: Colors.white)),
      ),
    );
  }
}
