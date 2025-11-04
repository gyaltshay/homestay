import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:provider/provider.dart';
import 'package:homestay/providers/auth_provider.dart';
import 'package:homestay/utils/constants.dart';

class AdminListingsScreen extends StatelessWidget {
  const AdminListingsScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final homestaysQuery = FirebaseFirestore.instance.collection('homestays');
    return Scaffold(
      appBar: AppBar(title: const Text('All Listings')),
      body: StreamBuilder<QuerySnapshot>(
        stream: homestaysQuery.snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final docs = snapshot.data?.docs ?? [];
          if (docs.isEmpty) return const Center(child: Text('No homestays found.'));
          return ListView.builder(
            itemCount: docs.length,
            itemBuilder: (context, i) {
              final data = docs[i].data() as Map<String, dynamic>;
              final id = docs[i].id;
              final approved = data['approved'] == true;
              return Card(
                child: ListTile(
                  title: Text(data['name'] ?? ''),
                  subtitle: Text(approved ? 'Approved' : 'Pending'),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Switch(
                        value: approved,
                        onChanged: (val) {
                          FirebaseFirestore.instance.collection('homestays').doc(id)
                            .update({'approved': val});
                        },
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete),
                        onPressed: () async {
                          final confirmed = await showDialog<bool>(
                            context: context,
                            builder: (ctx) => AlertDialog(
                              title: const Text('Delete Listing?'),
                              content: const Text('This will permanently delete the listing.'),
                              actions: [
                                TextButton(
                                    onPressed: () => Navigator.pop(ctx, false),
                                    child: const Text('Cancel')),
                                ElevatedButton(
                                    onPressed: () => Navigator.pop(ctx, true),
                                    child: const Text('Delete')),
                              ],
                            ),
                          );
                          if (confirmed == true) {
                            await FirebaseFirestore.instance.collection('homestays').doc(id).delete();
                            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Listing deleted')));
                          }
                        },
                      )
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
}


