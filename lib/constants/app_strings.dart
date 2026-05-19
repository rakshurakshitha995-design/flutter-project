/// All user-facing strings in one place for easy localization
class AppStrings {
  AppStrings._();

  // App info
  static const String appName = 'Suraksha-Setu';
  static const String appTagline = 'Hyper Local Women Safety Network';

  // Auth
  static const String login = 'Login';
  static const String register = 'Register';
  static const String phoneNumber = 'Phone Number';
  static const String enterPhone = 'Enter your phone number';
  static const String sendOtp = 'Send OTP';
  static const String verifyOtp = 'Verify OTP';
  static const String enterOtp = 'Enter 6-digit OTP';
  static const String otpSent = 'OTP sent to ';
  static const String resendOtp = 'Resend OTP';
  static const String fullName = 'Full Name';
  static const String enterName = 'Enter your full name';
  static const String selectRole = 'Select Your Role';
  static const String roleUser = 'User (Need Help)';
  static const String roleVolunteer = 'Volunteer (Provide Help)';
  static const String continueText = 'Continue';
  static const String logout = 'Logout';

  // Home
  static const String sosBtnLabel = 'SOS';
  static const String sosBtnSub = 'Press for Emergency';
  static const String safeCircle = 'Safe Circle';
  static const String volunteerMode = 'Volunteer Mode';
  static const String locationStatus = 'Location Status';
  static const String emergencyHistory = 'Emergency History';
  static const String noHistory = 'No emergencies recorded';

  // SOS
  static const String sosActivating = 'Activating SOS...';
  static const String sosActive = 'EMERGENCY ACTIVE';
  static const String sosAlertSent = 'Alert sent to your Safe Circle';
  static const String sosNearbyNotified = 'Nearby volunteers notified';
  static const String sosRecording = 'Recording audio...';
  static const String stopEmergency = 'Stop Emergency';
  static const String countdown = 'Help is on the way';

  // Contacts
  static const String addContact = 'Add Contact';
  static const String editContact = 'Edit Contact';
  static const String deleteContact = 'Delete Contact';
  static const String contactName = 'Contact Name';
  static const String relationship = 'Relationship';
  static const String noContacts = 'No contacts in your Safe Circle';
  static const String addFirst = 'Add your first trusted contact';

  // Volunteer
  static const String volunteerActive = 'You are active as a Volunteer';
  static const String volunteerInactive = 'Volunteer mode is off';
  static const String nearbyEmergency = 'Emergency Nearby!';

  // Errors
  static const String errorGeneric = 'Something went wrong. Please try again.';
  static const String errorLocation = 'Unable to fetch location. Check permissions.';
  static const String errorPermission = 'Permission denied. Please allow in settings.';
  static const String errorNetwork = 'No internet connection.';

  // Permissions
  static const String permLocationTitle = 'Location Permission';
  static const String permLocationMsg = 'Suraksha-Setu needs location access to send your position during emergencies.';
  static const String permMicTitle = 'Microphone Permission';
  static const String permMicMsg = 'Audio recording during SOS requires microphone access.';
  static const String permNotifTitle = 'Notification Permission';
  static const String permNotifMsg = 'Allow notifications to receive emergency alerts.';

  // Emergency message
  static String emergencyMessage(String mapsLink) =>
      'Emergency Alert! I need help. My current location: $mapsLink';
}
