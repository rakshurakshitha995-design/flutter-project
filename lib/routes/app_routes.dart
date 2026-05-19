import 'package:flutter/material.dart';
import '../screens/splash_screen.dart';
import '../screens/auth/login_screen.dart';
import '../screens/auth/otp_screen.dart';
import '../screens/auth/register_screen.dart';
import '../screens/home/home_screen.dart';
import '../screens/contacts/contacts_screen.dart';
import '../screens/contacts/add_contact_screen.dart';
import '../screens/emergency/emergency_screen.dart';
import '../screens/settings/settings_screen.dart';

/// Named route constants and route generator
class AppRoutes {
  AppRoutes._();

  static const String splash = '/';
  static const String login = '/login';
  static const String otp = '/otp';
  static const String register = '/register';
  static const String home = '/home';
  static const String contacts = '/contacts';
  static const String addContact = '/contacts/add';
  static const String emergency = '/emergency';
  static const String settings = '/settings';

  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case splash:
        return _fade(const SplashScreen());
      case login:
        return _slide(const LoginScreen());
      case otp:
        final args = settings.arguments as Map<String, dynamic>?;
        return _slide(OtpScreen(
          phoneNumber: args?['phoneNumber'] ?? '',
          verificationId: args?['verificationId'] ?? '',
        ));
      case register:
        return _slide(const RegisterScreen());
      case home:
        return _fade(const HomeScreen());
      case contacts:
        return _slide(const ContactsScreen());
      case addContact:
        final contact = settings.arguments;
        return _slide(AddContactScreen(existingContact: contact as dynamic));
      case emergency:
        final args = settings.arguments as Map<String, dynamic>?;
        return _slide(EmergencyScreen(emergencyId: args?['emergencyId'] ?? ''));
      case AppRoutes.settings:
        return _slide(const SettingsScreen());
      default:
        return _fade(const SplashScreen());
    }
  }

  static PageRoute _fade(Widget page) => PageRouteBuilder(
        pageBuilder: (_, __, ___) => page,
        transitionsBuilder: (_, animation, __, child) =>
            FadeTransition(opacity: animation, child: child),
        transitionDuration: const Duration(milliseconds: 300),
      );

  static PageRoute _slide(Widget page) => PageRouteBuilder(
        pageBuilder: (_, __, ___) => page,
        transitionsBuilder: (_, animation, __, child) => SlideTransition(
          position:
              Tween<Offset>(begin: const Offset(1, 0), end: Offset.zero)
                  .animate(CurvedAnimation(
                      parent: animation, curve: Curves.easeOutCubic)),
          child: child,
        ),
        transitionDuration: const Duration(milliseconds: 350),
      );
}
