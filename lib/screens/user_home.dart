import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../services/firebase_service.dart';

class UserHome extends StatefulWidget {
  static const routeName = '/user';
  const UserHome({super.key});

  @override
  State<UserHome> createState() => _UserHomeState();
}

class _UserHomeState extends State<UserHome> {
  String? _myTokenId;

  Future<void> _takeToken() async {
    final user = FirebaseService.instance.currentUser;
    if (user == null) return;
    final messenger = ScaffoldMessenger.of(context);
    final ref = await FirebaseService.instance.takeToken(
      name: user.email ?? 'Guest',
      uid: user.uid,
    );
    if (!mounted) return;
    setState(() => _myTokenId = ref.id);
    messenger.showSnackBar(SnackBar(content: Text('Token taken: ${ref.id}')));
  }

  Widget _myTokenWidget() {
    if (_myTokenId == null) return const Text('No active token');

    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseService.instance.queueStream(),
      builder: (ctx, snap) {
        if (snap.connectionState == ConnectionState.waiting)
          return const Text('Loading token...');
        final docs = snap.data?.docs ?? [];

        final index = docs.indexWhere((d) => d.id == _myTokenId);

        return StreamBuilder<DocumentSnapshot>(
          stream: FirebaseFirestore.instance
              .collection('queue')
              .doc(_myTokenId)
              .snapshots(),
          builder: (c2, s2) {
            if (!s2.hasData) return const Text('Loading token...');
            final myDoc = s2.data!;
            final status = myDoc.get('status') as String? ?? 'waiting';
            final pos = (index >= 0) ? index + 1 : null;
            if (status == 'served') {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [Text('You have been served.')],
              );
            }
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Token: $_myTokenId — Status: $status'),
                const SizedBox(height: 8),
                if (pos != null)
                  Text('Current position: $pos')
                else
                  const Text('Position: calculating...'),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseService.instance.currentUser;
    return Scaffold(
      appBar: AppBar(
        title: const Text('QueueEase - User'),
        actions: [
          IconButton(
            onPressed: () async {
              await FirebaseService.instance.signOut();
              if (context.mounted) Navigator.pushReplacementNamed(context, '/');
            },
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Hello, ${user?.email ?? 'Guest'}'),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: _takeToken,
              child: const Text('Take Token'),
            ),
            const SizedBox(height: 16),
            const Text('My token:'),
            const SizedBox(height: 8),
            _myTokenWidget(),
            const SizedBox(height: 12),
            if (_myTokenId != null)
              ElevatedButton(
                onPressed: () async {
                  final messenger = ScaffoldMessenger.of(context);
                  try {
                    final uid = FirebaseService.instance.currentUser?.uid;
                    if (uid == null) return;
                    await FirebaseService.instance.cancelToken(
                      _myTokenId!,
                      uid,
                    );
                    if (!mounted) return;
                    messenger.showSnackBar(
                      const SnackBar(content: Text('Token cancelled')),
                    );
                    setState(() => _myTokenId = null);
                  } catch (e) {
                    messenger.showSnackBar(
                      SnackBar(content: Text(e.toString())),
                    );
                  }
                },
                child: const Text('Cancel Token'),
              ),
          ],
        ),
      ),
    );
  }
}
