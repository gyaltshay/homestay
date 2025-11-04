import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:provider/provider.dart';
import 'package:homestay/providers/auth_provider.dart';
import 'package:homestay/utils/constants.dart';

class AdminUsersScreen extends StatelessWidget {
  const AdminUsersScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Manage Users')),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection('users').snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final users = snapshot.data?.docs ?? [];
          if (users.isEmpty) return const Center(child: Text('No users found.'));
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: users.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (context, i) {
              final data = users[i].data() as Map<String, dynamic>;
              final id = users[i].id;
              return Card(
                child: ListTile(
                  title: Text(data['email'] ?? ''),
                  subtitle: Text('Role: ${data['role'] ?? ''}'),
                  trailing: Wrap(
                    spacing: 8,
                    children: [
                      OutlinedButton(
                        onPressed: () => _blockUser(context, id, data),
                        child: Text(data['blocked'] == true ? 'Unblock' : 'Block'),
                      ),
                      ElevatedButton(
                        onPressed: () => _deleteUser(context, id),
                        child: const Text('Delete'),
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

  void _blockUser(BuildContext context, String id, Map data) async {
    final currentlyBlocked = data['blocked'] == true;
    await FirebaseFirestore.instance.collection('users').doc(id)
      .update({'blocked': !currentlyBlocked});
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(currentlyBlocked ? 'User unblocked' : 'User blocked')),
    );
  }

  void _deleteUser(BuildContext context, String id) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete User?'),
        content: const Text('Are you sure? This cannot be undone.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          ElevatedButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Delete')),
        ],
      ),
    );
    if (confirm == true) {
      await FirebaseFirestore.instance.collection('users').doc(id).delete();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('User deleted')),
      );
    }
  }
}


