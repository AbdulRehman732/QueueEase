# QueueEase – Android (Flutter) Setup

This project is a minimal Android-only Flutter app that demonstrates a queue management system using Firebase Authentication and Cloud Firestore.

Quick steps to run locally:

1. Create a Firebase project at https://console.firebase.google.com/ and add an Android app.
2. Download `google-services.json` and place it into `android/app/`.
3. Make sure the `applicationId` in `android/app/build.gradle` matches the Firebase Android package name.
4. From the project root run:

```bash
flutter pub get
flutter run -d <android-device>
```

Notes:

- This repo includes minimal service wrappers in `lib/services/firebase_service.dart`.
- User accounts created via signup will have a `role` field in the `users` collection. Create staff users by signing up with role `staff` or manually adding `role: staff` in Firestore for that user.
- Add additional production configuration (security rules, validation) before deploying.

Notes about `google-services.json` and `firebase_options.dart`:

- The FlutterFire CLI already generated `lib/firebase_options.dart` for this project. That file contains the Firebase configuration and allows `Firebase.initializeApp(options: ...)` to work without `google-services.json`.
- Some Android native Gradle integrations (and certain plugins) expect `google-services.json`. The project is set to apply the Google Services Gradle plugin only if `android/app/google-services.json` exists, so you can run the app without it.
- To obtain `google-services.json`: open Firebase Console → Project settings → Your apps → Android app → download `google-services.json` and place it into `android/app/`.
- If you add `google-services.json` later, rebuild the app (`flutter clean`) so Gradle picks it up.

Seeding sample data (optional):

1. Create a service account JSON: Firebase Console → Project Settings → Service accounts → Generate new private key.
2. Save it as `scripts/service-account.json`.
3. Run:

```bash
cd scripts
npm install firebase-admin
node seed_sample.js
```

This will add a sample staff doc and several sample tokens to `queue` for testing.

# flutter_application_5

A new Flutter project.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Lab: Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Cookbook: Useful Flutter samples](https://docs.flutter.dev/cookbook)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.
