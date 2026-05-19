/// Global constants used across the app
class AppConstants {
  AppConstants._();

  // Firestore collection names
  static const String usersCollection = 'users';
  static const String contactsCollection = 'contacts';
  static const String emergenciesCollection = 'emergencies';
  static const String volunteersCollection = 'volunteers';

  // Volunteer search radius in meters
  static const double volunteerRadiusMeters = 500.0;

  // SOS recording duration in seconds
  static const int recordingDurationSeconds = 30;

  // Shake detection threshold
  static const double shakeThreshold = 15.0;

  // Shake cooldown in seconds (prevent accidental re-triggers)
  static const int shakeCooldownSeconds = 10;

  // Google Maps link template
  static String googleMapsLink(double lat, double lng) =>
      'https://www.google.com/maps?q=$lat,$lng';

  // Firebase Storage path for audio recordings
  static String audioStoragePath(String userId, String emergencyId) =>
      'recordings/$userId/$emergencyId.m4a';

  // Shared preferences keys
  static const String prefUserId = 'user_id';
  static const String prefIsLoggedIn = 'is_logged_in';
  static const String prefVolunteerMode = 'volunteer_mode';
  static const String prefShakeSensitivity = 'shake_sensitivity';
  static const String prefDarkMode = 'dark_mode';

  // Roles
  static const String roleUser = 'user';
  static const String roleVolunteer = 'volunteer';

  // Emergency statuses
  static const String statusActive = 'active';
  static const String statusResolved = 'resolved';

  // Notification channel IDs
  static const String notifChannelId = 'suraksha_setu_emergency';
  static const String notifChannelName = 'Emergency Alerts';
  static const String notifChannelDesc = 'High priority emergency notifications';

  // FCM topics
  static const String topicEmergency = 'emergency_alerts';

  // Demo volunteer data (simulated nearby volunteers for demo)
  static const List<Map<String, dynamic>> demoVolunteers = [
    {'name': 'Priya Sharma', 'distance': 120, 'phone': '+919876543210'},
    {'name': 'Anita Verma', 'distance': 280, 'phone': '+919765432109'},
    {'name': 'Kavita Singh', 'distance': 450, 'phone': '+919654321098'},
  ];
}
