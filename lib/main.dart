import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';
import 'constants/app_theme.dart';
import 'providers/auth_provider.dart';
import 'providers/emergency_provider.dart';
import 'providers/contact_provider.dart';
import 'providers/volunteer_provider.dart';
import 'routes/app_routes.dart';
import 'services/notification_service.dart';

/// Entry point — initializes Firebase + services before running the app
void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Lock orientation to portrait for safety-critical UI
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // Set system overlay style
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
  ));

  // Initialize Firebase
  await Firebase.initializeApp();

  // Initialize notification service
  await NotificationService.instance.initialize(
    onTap: (emergencyId) {
      // Navigation handled in route — open emergency screen on tap
    },
  );

  runApp(const SurakshaSetu());
}

/// Root widget — injects all providers and configures routing
class SurakshaSetu extends StatelessWidget {
  const SurakshaSetu({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => EmergencyProvider()),
        ChangeNotifierProvider(create: (_) => ContactProvider()),
        ChangeNotifierProvider(create: (_) => VolunteerProvider()),
      ],
      child: MaterialApp(
        title: 'Suraksha-Setu',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        themeMode: ThemeMode.dark, // Emergency app defaults to dark
        onGenerateRoute: AppRoutes.generateRoute,
        initialRoute: AppRoutes.splash,
      ),
    );
  }
}
