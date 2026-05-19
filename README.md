# Suraksha-Setu 🛡️
## Hyper Local Women Safety Network

A complete, production-level Flutter application for women and elderly safety in rural and urban areas. Built with Flutter + Firebase.

---

## Project Overview

Suraksha-Setu provides a **one-tap SOS emergency system** that:
- Fetches live GPS location and generates a Google Maps link
- Sends emergency alerts to trusted contacts (Safe Circle)
- Notifies nearby volunteers within 500 meters
- Starts 30-second automatic audio recording
- Opens a live emergency tracking screen with a real-time map

---

## Features

| Feature | Status |
|---|---|
| Phone OTP Authentication | ✅ |
| SOS Button with Pulse Animation | ✅ |
| Shake to SOS | ✅ |
| Safe Circle (Trusted Contacts) | ✅ |
| Live GPS Tracking | ✅ |
| Google Maps Integration | ✅ |
| Volunteer Mode | ✅ |
| Nearby Volunteer Detection (500m) | ✅ |
| Push Notifications (FCM) | ✅ |
| Auto Audio Recording (30s) | ✅ |
| Firebase Storage Audio Upload | ✅ |
| Emergency History | ✅ |
| Dark Mode | ✅ |
| Glassmorphism UI | ✅ |

---

## Folder Structure

```
lib/
├── main.dart                    # App entry point, Firebase init, Provider setup
├── constants/
│   ├── app_colors.dart          # Color palette (emergency red theme)
│   ├── app_strings.dart         # All user-facing strings
│   ├── app_theme.dart           # Material 3 dark/light theme
│   └── app_constants.dart       # Global constants, collection names, Firestore paths
├── models/
│   ├── user_model.dart          # User Firestore model
│   ├── contact_model.dart       # Trusted contact model
│   ├── emergency_model.dart     # Emergency event model
│   └── volunteer_model.dart     # Active volunteer location model
├── services/
│   ├── auth_service.dart        # Firebase Phone Auth
│   ├── location_service.dart    # GPS + permission handling
│   ├── contact_service.dart     # Firestore CRUD for contacts
│   ├── emergency_service.dart   # SOS trigger, Firestore writes, notifications
│   ├── notification_service.dart# FCM + flutter_local_notifications
│   ├── audio_service.dart       # Record + Firebase Storage upload
│   ├── volunteer_service.dart   # Volunteer mode, live location broadcast
│   └── shake_service.dart       # Accelerometer shake detection
├── providers/
│   ├── auth_provider.dart       # Auth state (ChangeNotifier)
│   ├── emergency_provider.dart  # SOS state, recording status
│   ├── contact_provider.dart    # Safe Circle state
│   └── volunteer_provider.dart  # Volunteer toggle state
├── screens/
│   ├── splash_screen.dart       # Auth check + animated splash
│   ├── auth/
│   │   ├── login_screen.dart    # Phone number entry
│   │   ├── otp_screen.dart      # 6-digit OTP verification
│   │   └── register_screen.dart # Name, phone, role registration
│   ├── home/
│   │   └── home_screen.dart     # Dashboard: SOS button, cards, history
│   ├── contacts/
│   │   ├── contacts_screen.dart # Safe Circle list
│   │   └── add_contact_screen.dart # Add/edit contact form
│   ├── emergency/
│   │   └── emergency_screen.dart# Live map, countdown, volunteer list
│   └── settings/
│       └── settings_screen.dart # Profile, volunteer toggle, logout
├── widgets/
│   ├── sos_button.dart          # Animated pulsing SOS button
│   ├── glass_card.dart          # Reusable glassmorphism card
│   ├── contact_tile.dart        # Safe Circle contact list item
│   ├── emergency_history_tile.dart # Past emergency list item
│   └── loading_overlay.dart     # Full-screen loading overlay
├── routes/
│   └── app_routes.dart          # Named route constants + generator
└── utils/
    ├── validators.dart           # Form field validation
    └── helpers.dart              # SnackBar, dialog, date formatters
```

---

## Firebase Setup

### Step 1: Create Firebase Project
1. Go to [Firebase Console](https://console.firebase.google.com)
2. Create a new project named `suraksha-setu`
3. Enable Google Analytics (optional)

### Step 2: Add Android App
1. Register app with package name: `com.example.suraksha_setu`
2. Download `google-services.json`
3. Place it at: `android/app/google-services.json`
4. Delete the `.placeholder` file

### Step 3: Enable Firebase Services
In Firebase Console, enable:
- **Authentication** → Phone (enable Phone Auth provider)
- **Cloud Firestore** → Create database in production mode
- **Firebase Storage** → Default storage bucket
- **Cloud Messaging** → FCM is enabled by default

### Step 4: Firestore Security Rules
```
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /users/{userId} {
      allow read, write: if request.auth != null && request.auth.uid == userId;
    }
    match /contacts/{contactId} {
      allow read, write: if request.auth != null && 
        resource.data.userId == request.auth.uid;
      allow create: if request.auth != null;
    }
    match /emergencies/{emergencyId} {
      allow read: if request.auth != null;
      allow write: if request.auth != null && 
        resource.data.userId == request.auth.uid;
      allow create: if request.auth != null;
    }
    match /volunteers/{volunteerId} {
      allow read: if request.auth != null;
      allow write: if request.auth != null && 
        request.auth.uid == volunteerId;
    }
  }
}
```

### Step 5: Storage Rules
```
rules_version = '2';
service firebase.storage {
  match /b/{bucket}/o {
    match /recordings/{userId}/{allPaths=**} {
      allow read, write: if request.auth != null && request.auth.uid == userId;
    }
  }
}
```

---

## Google Maps Setup

1. Go to [Google Cloud Console](https://console.cloud.google.com)
2. Enable **Maps SDK for Android**
3. Create an API key with:
   - Application restriction: Android apps
   - API restriction: Maps SDK for Android
4. Add your key in `android/app/src/main/AndroidManifest.xml`:
   ```xml
   <meta-data
       android:name="com.google.android.geo.API_KEY"
       android:value="YOUR_ACTUAL_KEY_HERE" />
   ```

---

## How to Run

### Prerequisites
- Flutter SDK ≥ 3.0.0
- Android Studio / VS Code
- Android device or emulator (API 21+)
- Firebase project configured (see above)

### Steps
```bash
# 1. Clone / extract the project
cd suraksha_setu

# 2. Install dependencies
flutter pub get

# 3. Verify setup
flutter doctor

# 4. Run on connected device
flutter run

# 5. Build release APK
flutter build apk --release
```

---

## Demo Credentials

For demo mode (no SMS needed during review):
- Use Firebase Auth's **test phone numbers** in Firebase Console
- Add test number: `+91 9999999999` with OTP: `123456`

---

## Firestore Collections

| Collection | Description |
|---|---|
| `users` | User profiles (name, phone, role, volunteer status, FCM token) |
| `contacts` | Safe Circle contacts (linked to user by userId) |
| `emergencies` | Emergency events (location, status, audio URL, notified lists) |
| `volunteers` | Active volunteer locations (GeoPoint, isActive) |

---

## Future Enhancements

- [ ] Voice activation ("Help Me" trigger)
- [ ] Offline SMS alerts using native SMS API
- [ ] Multi-language support (Hindi, Bengali, Tamil)
- [ ] Web admin dashboard for NGO monitoring
- [ ] AI-based anomaly detection for false positives
- [ ] WhatsApp/Telegram integration for alerts
- [ ] Wearable device (smartwatch) SOS support
- [ ] Community safety heat maps
- [ ] Integration with local police/helpline numbers
