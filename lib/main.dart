import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'firebase_options.dart';
import 'package:flutter/material.dart';
import 'screens/login_screen.dart';
import 'screens/user_home.dart';
import 'screens/staff_home.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  // Enable offline persistence for Firestore where supported.
  try {
    FirebaseFirestore.instance.settings = const Settings(
      persistenceEnabled: true,
    );
  } catch (_) {}
  runApp(const QueueEaseApp());
}

class QueueEaseApp extends StatelessWidget {
  const QueueEaseApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'QueueEase',
      theme: ThemeData(primarySwatch: Colors.blue),
      initialRoute: LoginScreen.routeName,
      routes: {
        LoginScreen.routeName: (ctx) => const LoginScreen(),
        UserHome.routeName: (ctx) => const UserHome(),
        StaffHome.routeName: (ctx) => const StaffHome(),
        '/verify': (ctx) => const SizedBox.shrink(),
      },
    );
  }
}
