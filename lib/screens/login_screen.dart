import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/firebase_service.dart';
import 'user_home.dart';
import 'staff_home.dart';
import 'verification_screen.dart';

class LoginScreen extends StatefulWidget {
  static const routeName = '/';
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  bool _isSignUp = false;
  String _role = 'user';
  bool _loading = false;
  bool _awaitingVerification = false;

  void _showMessage(String m) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m)));

  Future<void> _submit() async {
    setState(() => _loading = true);
    try {
      if (_isSignUp) {
        final cred = await FirebaseService.instance.signUp(
          _emailCtrl.text.trim(),
          _passCtrl.text.trim(),
          _role,
        );
        final user = cred.user;
        if (user != null) {
          await user.sendEmailVerification();
          _showMessage('Verification email sent. Check your inbox.');
          if (!mounted) return;
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (_) => VerificationScreen(uid: user.uid, role: _role),
            ),
          );
        }
      } else {
        final cred = await FirebaseService.instance.signIn(
          _emailCtrl.text.trim(),
          _passCtrl.text.trim(),
        );
        final user = cred.user;
        if (user != null) {
          await user.reload();
          final verified = user.emailVerified;
          if (!verified) {
            if (!mounted) return;
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (_) => VerificationScreen(uid: user.uid, role: null),
              ),
            );
          } else {
            final doc = await FirebaseService.instance.getUserDoc(user.uid);
            final role = doc.get('role') as String? ?? 'user';
            if (!mounted) return;
            if (role == 'staff') {
              Navigator.pushReplacementNamed(context, StaffHome.routeName);
            } else {
              Navigator.pushReplacementNamed(context, UserHome.routeName);
            }
          }
        }
      }
    } on FirebaseAuthException catch (e) {
      _showMessage(e.message ?? 'Auth error');
    } catch (e) {
      _showMessage(e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('QueueEase - Login')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              controller: _emailCtrl,
              decoration: const InputDecoration(labelText: 'Email'),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _passCtrl,
              decoration: const InputDecoration(labelText: 'Password'),
              obscureText: true,
            ),
            if (_awaitingVerification) ...[
              const SizedBox(height: 12),
              const Text('Waiting for email verification...'),
            ],
            const SizedBox(height: 12),
            Row(
              children: [
                const Text('Sign up'),
                Switch(
                  value: _isSignUp,
                  onChanged: (v) => setState(() => _isSignUp = v),
                ),
                if (_isSignUp) ...[
                  const SizedBox(width: 12),
                  DropdownButton<String>(
                    value: _role,
                    items: const [
                      DropdownMenuItem(value: 'user', child: Text('User')),
                      DropdownMenuItem(value: 'staff', child: Text('Staff')),
                    ],
                    onChanged: (v) => setState(() => _role = v ?? 'user'),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _loading ? null : _submit,
              child: _loading
                  ? const CircularProgressIndicator()
                  : const Text('Continue'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }
}
