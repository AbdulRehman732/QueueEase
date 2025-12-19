import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/firebase_service.dart';

class StaffHome extends StatelessWidget {
  static const routeName = '/staff';
  const StaffHome({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('QueueEase - Staff'),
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
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Row(
              children: [
                ElevatedButton(
                  onPressed: () async {
                    final staffId = FirebaseAuth.instance.currentUser?.uid;
                    if (staffId == null) return;
                    final messenger = ScaffoldMessenger.of(context);
                    try {
                      await FirebaseService.instance.serveNext(staffId);
                      messenger.showSnackBar(
                        const SnackBar(content: Text('Served next token')),
                      );
                    } catch (e) {
                      messenger.showSnackBar(
                        SnackBar(content: Text(e.toString())),
                      );
                    }
                  },
                  child: const Text('Serve Next'),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: () async {
                    final confirmed = await showDialog<bool>(
                      context: context,
                      builder: (ctx) => AlertDialog(
                        title: const Text('Reset queue?'),
                        content: const Text(
                          'Mark all waiting tokens as served?',
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(ctx, false),
                            child: const Text('Cancel'),
                          ),
                          TextButton(
                            onPressed: () => Navigator.pop(ctx, true),
                            child: const Text('Confirm'),
                          ),
                        ],
                      ),
                    );
                    if (confirmed == true) {
                      final messenger = ScaffoldMessenger.of(context);
                      await FirebaseService.instance.resetQueue();
                      messenger.showSnackBar(
                        const SnackBar(content: Text('Queue reset')),
                      );
                    }
                  },
                  child: const Text('Reset Queue'),
                ),
                const SizedBox(width: 8),
                const Text('Waiting:'),
                const SizedBox(width: 6),
                StreamBuilder<QuerySnapshot>(
                  stream: FirebaseService.instance.queueStream(),
                  builder: (c, s) {
                    final count = s.data?.docs.length ?? 0;
                    return Text('$count');
                  },
                ),
              ],
            ),
          ),
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseService.instance.queueStream(),
              builder: (ctx, snap) {
                if (snap.connectionState == ConnectionState.waiting)
                  return const Center(child: CircularProgressIndicator());
                final docs = snap.data?.docs ?? [];
                if (docs.isEmpty)
                  return const Center(child: Text('No waiting tokens'));
                return ListView.builder(
                  itemCount: docs.length,
                  itemBuilder: (c, i) {
                    final d = docs[i];
                    final name = d.get('name') as String? ?? 'Guest';
                    final ts = d.get('timestamp') as Timestamp?;
                    final time = ts != null
                        ? ts.toDate().toLocal().toString()
                        : '—';
                    return ListTile(
                      title: Text(name),
                      subtitle: Text('Time: $time'),
                      trailing: ElevatedButton(
                        onPressed: () async {
                          final staffId =
                              FirebaseAuth.instance.currentUser?.uid;
                          if (staffId == null) return;
                          final messenger = ScaffoldMessenger.of(context);
                          await FirebaseService.instance.serveTokenByStaff(
                            d.id,
                            staffId,
                          );
                          messenger.showSnackBar(
                            const SnackBar(content: Text('Served')),
                          );
                        },
                        child: const Text('Serve'),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
