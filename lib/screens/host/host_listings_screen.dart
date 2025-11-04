import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart' hide AuthProvider;
import 'package:firebase_storage/firebase_storage.dart';
import 'package:provider/provider.dart';
import 'package:homestay/providers/auth_provider.dart';
import 'package:homestay/utils/constants.dart';

class HostListingsScreen extends StatelessWidget {
  const HostListingsScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return const Center(child: Text('Not logged in.'));
    final listingsQuery = FirebaseFirestore.instance.collection('homestays')
      .where('hostId', isEqualTo: user.uid);
    return Scaffold(
      appBar: AppBar(title: const Text('My Listings')),
      body: StreamBuilder<QuerySnapshot>(
        stream: listingsQuery.snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final docs = snapshot.data?.docs ?? [];
          if (docs.isEmpty) {
            return const Center(child: Text('You have no listings yet.'));
          }
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: docs.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (context, i) {
              final data = docs[i].data() as Map<String, dynamic>;
              final id = data['id'];
              return Card(
                child: ListTile(
                  leading: data['imageUrl'] != null
                      ? Image.network(data['imageUrl'], width: 56, height: 56, fit: BoxFit.cover)
                      : const Icon(Icons.home),
                  title: Text(data['name'] ?? ''),
                  subtitle: Text(data['location'] ?? ''),
                  trailing: Wrap(spacing: 8, children: [
                    IconButton(
                      onPressed: () => _showEditDialog(context, id, data),
                      icon: const Icon(Icons.edit),
                    ),
                    IconButton(
                      onPressed: () => _handleDelete(context, id, data['imageUrl']),
                      icon: const Icon(Icons.delete),
                    ),
                  ]),
                ),
              );
            },
          );
        },
      ),
    );
  }

  void _showEditDialog(BuildContext context, String id, Map data) {
    final nameCtrl = TextEditingController(text: data['name'] ?? '');
    final locCtrl = TextEditingController(text: data['location'] ?? '');
    final descCtrl = TextEditingController(text: data['description'] ?? '');
    final priceCtrl = TextEditingController(text: 
      data['price'] != null ? data['price'].toString() : '',
    );
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Edit Homestay'),
        content: SingleChildScrollView(
          child: Column(
            children: [
              TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Name')),
              TextField(controller: locCtrl, decoration: const InputDecoration(labelText: 'Location')),
              TextField(controller: descCtrl, decoration: const InputDecoration(labelText: 'Description'), minLines: 2, maxLines: 3),
              TextField(controller: priceCtrl, decoration: const InputDecoration(labelText: 'Price (Nu.)'), keyboardType: TextInputType.number),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () async {
              await FirebaseFirestore.instance.collection('homestays').doc(id).update({
                'name': nameCtrl.text.trim(),
                'location': locCtrl.text.trim(),
                'description': descCtrl.text.trim(),
                'price': int.tryParse(priceCtrl.text.trim()) ?? 0,
              });
              Navigator.pop(ctx);
            },
            child: const Text('Save changes'),
          ),
        ],
      ),
    );
  }

  void _handleDelete(BuildContext context, String id, String? imageUrl) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Listing?'),
        content: const Text('Are you sure you want to delete this homestay?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          ElevatedButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Delete')),
        ],
      ),
    );
    if (confirmed == true) {
      await FirebaseFirestore.instance.collection('homestays').doc(id).delete();
      if (imageUrl != null && imageUrl.isNotEmpty) {
        try {
          final ref = FirebaseStorage.instance.refFromURL(imageUrl);
          await ref.delete();
        } catch (_) {}
      }
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Listing deleted')),
      );
    }
  }
}
