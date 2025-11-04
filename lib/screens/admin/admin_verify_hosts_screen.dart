import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:provider/provider.dart';
import 'package:homestay/providers/auth_provider.dart';
import 'package:homestay/utils/constants.dart';

class AdminVerifyHostsScreen extends StatelessWidget {
  const AdminVerifyHostsScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final hostsQuery = FirebaseFirestore.instance
        .collection('users')
        .where('role', isEqualTo: 'host');

    return Scaffold(
      appBar: AppBar(title: const Text('Verify Hosts')),
      body: StreamBuilder<QuerySnapshot>(
        stream: hostsQuery.snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final all = snapshot.data?.docs ?? [];
          final docs = all.where((d) {
            final m = d.data() as Map<String, dynamic>;
            return m['verified'] != true; // include null or false
          }).toList();
          if (docs.isEmpty) return const Center(child: Text('No hosts to verify.'));
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: docs.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (context, i) {
              final data = docs[i].data() as Map<String, dynamic>;
              final id = docs[i].id;
              return Card(
                child: ListTile(
                  title: Text(data['email'] ?? ''),
                  subtitle: Text('License: ${data['licenseNumber'] ?? 'N/A'}'),
                  trailing: Wrap(
                    spacing: 8,
                    children: [
                      OutlinedButton(
                        onPressed: () => _rejectHost(context, id),
                        child: const Text('Reject'),
                      ),
                      ElevatedButton(
                        onPressed: () => _verifyHost(context, id),
                        child: const Text('Verify'),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  void _verifyHost(BuildContext context, String id) async {
    await FirebaseFirestore.instance
        .collection('users')
        .doc(id)
        .update({'verified': true});
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Host marked as verified')),);
  }
  void _rejectHost(BuildContext context, String id) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Reject Host?'),
        content: const Text('This will remove this host from the database.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          ElevatedButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Reject')),
        ],
      ),
    );
    if (confirm == true) {
      await FirebaseFirestore.instance.collection('users').doc(id).delete();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Host rejected (deleted)')),);
    }
  }
}


