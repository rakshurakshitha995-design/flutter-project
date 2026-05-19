import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_model.dart';
import '../constants/app_constants.dart';

/// Handles all Firebase Authentication operations (Phone OTP login)
class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Current Firebase user
  User? get currentUser => _auth.currentUser;
  bool get isLoggedIn => _auth.currentUser != null;

  // Stream of auth state changes
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  /// Send OTP to phone number
  /// [onCodeSent] called with verificationId on success
  /// [onError] called with error message on failure
  Future<void> sendOtp({
    required String phoneNumber,
    required Function(String verificationId) onCodeSent,
    required Function(String error) onError,
    Function(PhoneAuthCredential)? onAutoVerified,
  }) async {
    try {
      await _auth.verifyPhoneNumber(
        phoneNumber: phoneNumber,
        verificationCompleted: (PhoneAuthCredential credential) async {
          // Auto-verification on Android (SMS retrieval API)
          if (onAutoVerified != null) onAutoVerified(credential);
          await _auth.signInWithCredential(credential);
        },
        verificationFailed: (FirebaseAuthException e) {
          onError(e.message ?? 'Verification failed');
        },
        codeSent: (String verificationId, int? resendToken) {
          onCodeSent(verificationId);
        },
        codeAutoRetrievalTimeout: (String verificationId) {
          // Timeout — user must manually enter OTP
        },
        timeout: const Duration(seconds: 60),
      );
    } catch (e) {
      onError(e.toString());
    }
  }

  /// Verify OTP and sign in the user
  Future<UserCredential?> verifyOtp({
    required String verificationId,
    required String otp,
  }) async {
    final credential = PhoneAuthProvider.credential(
      verificationId: verificationId,
      smsCode: otp,
    );
    return await _auth.signInWithCredential(credential);
  }

  /// Register a new user in Firestore after phone auth
  Future<void> registerUser({
    required String name,
    required String phone,
    required String role,
    String? fcmToken,
  }) async {
    final uid = _auth.currentUser!.uid;
    final user = UserModel(
      uid: uid,
      name: name,
      phone: phone,
      role: role,
      createdAt: DateTime.now(),
      fcmToken: fcmToken,
    );
    await _firestore
        .collection(AppConstants.usersCollection)
        .doc(uid)
        .set(user.toFirestore());

    // Persist login state
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(AppConstants.prefIsLoggedIn, true);
    await prefs.setString(AppConstants.prefUserId, uid);
  }

  /// Fetch current user data from Firestore
  Future<UserModel?> getCurrentUserData() async {
    if (_auth.currentUser == null) return null;
    final doc = await _firestore
        .collection(AppConstants.usersCollection)
        .doc(_auth.currentUser!.uid)
        .get();
    if (!doc.exists) return null;
    return UserModel.fromFirestore(doc);
  }

  /// Check if user profile exists in Firestore
  Future<bool> userProfileExists() async {
    if (_auth.currentUser == null) return false;
    final doc = await _firestore
        .collection(AppConstants.usersCollection)
        .doc(_auth.currentUser!.uid)
        .get();
    return doc.exists;
  }

  /// Sign out and clear local preferences
  Future<void> signOut() async {
    await _auth.signOut();
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }

  /// Update FCM token in Firestore
  Future<void> updateFcmToken(String token) async {
    if (_auth.currentUser == null) return;
    await _firestore
        .collection(AppConstants.usersCollection)
        .doc(_auth.currentUser!.uid)
        .update({'fcmToken': token});
  }
}
