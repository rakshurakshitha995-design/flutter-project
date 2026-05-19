import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/emergency_provider.dart';
import '../../providers/contact_provider.dart';
import '../../providers/volunteer_provider.dart';
import '../../services/shake_service.dart';
import '../../routes/app_routes.dart';
import '../../utils/helpers.dart';
import '../../constants/app_colors.dart';
import '../../constants/app_strings.dart';
import '../../widgets/sos_button.dart';
import '../../widgets/glass_card.dart';
import '../../widgets/emergency_history_tile.dart';
import '../../widgets/loading_overlay.dart';

/// Main dashboard — SOS button, quick actions, status cards
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _init());
  }

  void _init() {
    final auth = context.read<AuthProvider>();
    final contacts = context.read<ContactProvider>();
    final emergency = context.read<EmergencyProvider>();
    final volunteer = context.read<VolunteerProvider>();

    if (auth.user != null) {
      contacts.listenToContacts(auth.user!.uid);
      emergency.listenToHistory(auth.user!.uid);
      volunteer.loadVolunteerState();

      // Enable shake detection for SOS
      ShakeService.instance.startListening(() {
        if (!mounted) return;
        _triggerSOS();
      });
    }
  }

  Future<void> _triggerSOS() async {
    final auth = context.read<AuthProvider>();
    final contactProvider = context.read<ContactProvider>();
    final emergencyProvider = context.read<EmergencyProvider>();

    if (emergencyProvider.isActive) {
      Helpers.showSnackBar(context, 'Emergency is already active');
      return;
    }

    if (auth.user == null) return;

    await emergencyProvider.triggerSOS(
      userId: auth.user!.uid,
      userName: auth.user!.name,
      userPhone: auth.user!.phone,
      contacts: contactProvider.contacts,
    );

    if (!mounted) return;

    if (emergencyProvider.error != null) {
      Helpers.showSnackBar(context, emergencyProvider.error!, isError: true);
    } else if (emergencyProvider.activeEmergency != null) {
      Helpers.showSnackBar(context, AppStrings.sosAlertSent);
      Navigator.pushNamed(
        context,
        AppRoutes.emergency,
        arguments: {'emergencyId': emergencyProvider.activeEmergency!.id},
      );
    }
  }

  @override
  void dispose() {
    ShakeService.instance.stopListening();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer4<AuthProvider, EmergencyProvider, ContactProvider,
        VolunteerProvider>(
      builder: (context, auth, emergency, contacts, volunteer, _) {
        final user = auth.user;
        return Scaffold(
          body: LoadingWrapper(
            isLoading: emergency.status == EmergencyStatus.activating,
            loadingMessage: AppStrings.sosActivating,
            child: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0xFF1A0000), AppColors.background],
                  stops: [0.0, 0.35],
                ),
              ),
              child: SafeArea(
                child: CustomScrollView(
                  slivers: [
                    // App bar
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 20, vertical: 16),
                        child: Row(
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Hello, ${user?.name.split(' ').first ?? 'User'} 👋',
                                  style: const TextStyle(
                                    color: AppColors.textPrimary,
                                    fontSize: 20,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const Text(
                                  'Stay safe, we\'re watching over you',
                                  style: TextStyle(
                                      color: AppColors.textSecondary,
                                      fontSize: 12),
                                ),
                              ],
                            ),
                            const Spacer(),
                            IconButton(
                              onPressed: () => Navigator.pushNamed(
                                  context, AppRoutes.settings),
                              icon: const Icon(Icons.settings_outlined,
                                  color: AppColors.textSecondary),
                            ),
                          ],
                        ),
                      ),
                    ),

                    // SOS Button
                    SliverToBoxAdapter(
                      child: Center(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 24),
                          child: SosButton(
                            onPressed: _triggerSOS,
                            isActive: emergency.isActive,
                          ),
                        ),
                      ),
                    ),

                    SliverPadding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      sliver: SliverList(
                        delegate: SliverChildListDelegate([
                          // Status row
                          Row(
                            children: [
                              Expanded(
                                child: _StatusCard(
                                  icon: Icons.people_outline,
                                  label: 'Safe Circle',
                                  value: '${contacts.contactCount} contacts',
                                  color: AppColors.info,
                                  onTap: () => Navigator.pushNamed(
                                      context, AppRoutes.contacts),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: _StatusCard(
                                  icon: Icons.my_location,
                                  label: 'Location',
                                  value: 'GPS Active',
                                  color: AppColors.success,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),

                          // Volunteer mode card
                          GlassCard(
                            onTap: user == null
                                ? null
                                : () {
                                    context
                                        .read<VolunteerProvider>()
                                        .toggleVolunteerMode(
                                          uid: user.uid,
                                          name: user.name,
                                          phone: user.phone,
                                        );
                                  },
                            child: Row(
                              children: [
                                Container(
                                  width: 44,
                                  height: 44,
                                  decoration: BoxDecoration(
                                    color: (volunteer.isVolunteerActive
                                            ? AppColors.success
                                            : AppColors.textHint)
                                        .withOpacity(0.15),
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(
                                    Icons.volunteer_activism_outlined,
                                    color: volunteer.isVolunteerActive
                                        ? AppColors.success
                                        : AppColors.textHint,
                                    size: 22,
                                  ),
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      const Text(
                                        AppStrings.volunteerMode,
                                        style: TextStyle(
                                          color: AppColors.textPrimary,
                                          fontWeight: FontWeight.w600,
                                          fontSize: 14,
                                        ),
                                      ),
                                      Text(
                                        volunteer.isVolunteerActive
                                            ? AppStrings.volunteerActive
                                            : AppStrings.volunteerInactive,
                                        style: TextStyle(
                                          color: volunteer.isVolunteerActive
                                              ? AppColors.success
                                              : AppColors.textSecondary,
                                          fontSize: 12,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Switch(
                                  value: volunteer.isVolunteerActive,
                                  onChanged: user == null
                                      ? null
                                      : (_) {
                                          context
                                              .read<VolunteerProvider>()
                                              .toggleVolunteerMode(
                                                uid: user.uid,
                                                name: user.name,
                                                phone: user.phone,
                                              );
                                        },
                                  activeColor: AppColors.success,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 20),

                          // Emergency history section
                          const Text(
                            AppStrings.emergencyHistory,
                            style: TextStyle(
                              color: AppColors.textPrimary,
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 12),
                          if (emergency.history.isEmpty)
                            Center(
                              child: Padding(
                                padding: const EdgeInsets.all(24.0),
                                child: Column(
                                  children: [
                                    Icon(Icons.history,
                                        color: AppColors.textHint, size: 40),
                                    const SizedBox(height: 10),
                                    const Text(AppStrings.noHistory,
                                        style: TextStyle(
                                            color: AppColors.textHint)),
                                  ],
                                ),
                              ),
                            )
                          else
                            ...emergency.history
                                .take(5)
                                .map((e) => EmergencyHistoryTile(
                                      emergency: e,
                                      onTap: e.isActive
                                          ? () => Navigator.pushNamed(
                                                context,
                                                AppRoutes.emergency,
                                                arguments: {
                                                  'emergencyId': e.id
                                                },
                                              )
                                          : null,
                                    )),
                          const SizedBox(height: 32),
                        ]),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _StatusCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;
  final VoidCallback? onTap;

  const _StatusCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.glassBorder, width: 0.5),
        ),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: color.withOpacity(0.15),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: color, size: 18),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label,
                      style: const TextStyle(
                          color: AppColors.textHint, fontSize: 11)),
                  Text(value,
                      style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 13,
                          fontWeight: FontWeight.w600)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
