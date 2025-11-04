import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart' hide AuthProvider;
import 'package:provider/provider.dart';
import 'package:homestay/providers/auth_provider.dart';
import 'package:homestay/utils/constants.dart';

class GuestBookingsScreen extends StatelessWidget {
  const GuestBookingsScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      return const Center(child: Text('Not logged in.'));
    }
    final bookingsQuery = FirebaseFirestore.instance.collection('bookings')
      .where('guestId', isEqualTo: user.uid)
      .orderBy('createdAt', descending: true);
    return Scaffold(
      appBar: AppBar(title: const Text('My Bookings')),
      body: StreamBuilder<QuerySnapshot>(
        stream: bookingsQuery.snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final docs = snapshot.data?.docs ?? [];
          if (docs.isEmpty) {
            return const Center(child: Text('No bookings yet.'));
          }
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: docs.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (context, i) {
              final data = docs[i].data() as Map<String, dynamic>;
              return Card(
                child: ListTile(
                  title: Text('Homestay: ${data['homestayId'] ?? ''}'),
                  subtitle: Text('Status: ${data['status'] ?? ''}'),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
