import 'dart:async';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/firebase_service.dart';
import 'user_home.dart';
import 'staff_home.dart';

class VerificationScreen extends StatefulWidget {
  final String uid;
  final String? role;
  const VerificationScreen({super.key, required this.uid, this.role});

  @override
  State<VerificationScreen> createState() => _VerificationScreenState();
}

class _VerificationScreenState extends State<VerificationScreen> {
  Timer? _timer;
  bool _sending = false;

  @override
  void initState() {
    super.initState();
    // start polling every 5 seconds
    _timer = Timer.periodic(const Duration(seconds: 5), (_) => _check());
  }

  Future<void> _check() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;
    await user.reload();
    if (user.emailVerified) {
      _timer?.cancel();
      final doc = await FirebaseService.instance.getUserDoc(widget.uid);
      final resolvedRole =
          widget.role ?? (doc.get('role') as String? ?? 'user');
      if (resolvedRole == 'staff') {
        if (mounted)
          Navigator.pushReplacementNamed(context, StaffHome.routeName);
      } else {
        if (mounted)
          Navigator.pushReplacementNamed(context, UserHome.routeName);
      }
    }
  }

  Future<void> _resend() async {
    try {
      setState(() => _sending = true);
      final user = FirebaseAuth.instance.currentUser;
      if (user != null) await user.sendEmailVerification();
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Verification email sent')));
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(e.toString())));
    } finally {
      setState(() => _sending = false);
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Verify your email')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('A verification email was sent. Check your inbox.'),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _sending ? null : _resend,
              child: _sending
                  ? const CircularProgressIndicator()
                  : const Text('Resend email'),
            ),
            const SizedBox(height: 8),
            ElevatedButton(
              onPressed: _check,
              child: const Text('I verified — Check now'),
            ),
            const SizedBox(height: 8),
            ElevatedButton(
              onPressed: () async {
                await FirebaseAuth.instance.signOut();
                Navigator.pushReplacementNamed(context, '/');
              },
              child: const Text('Cancel'),
            ),
          ],
        ),
      ),
    );
  }
}
