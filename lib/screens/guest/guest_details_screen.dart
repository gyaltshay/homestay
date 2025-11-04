import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart' hide AuthProvider;
import 'package:provider/provider.dart';
import 'package:homestay/providers/auth_provider.dart';
import 'package:homestay/utils/constants.dart';

class GuestDetailsScreen extends StatefulWidget {
  const GuestDetailsScreen({super.key});
  @override
  State<GuestDetailsScreen> createState() => _GuestDetailsScreenState();
}

class _GuestDetailsScreenState extends State<GuestDetailsScreen> {
  bool _loading = false;
  bool _success = false;
  String? _error;

  Future<void> _requestBooking(Map data) async {
    setState(() { _loading = true; _error = null; });
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) throw Exception('Not logged in.');
      // You can collect additional info here (dates, etc.).
      await FirebaseFirestore.instance.collection('bookings').add({
        'guestId': user.uid,
        'guestEmail': user.email,
        'homestayId': data['id'],
        'status': 'pending',
        'createdAt': FieldValue.serverTimestamp(),
      });
      setState(() { _success = true; });
    } catch (e) {
      setState(() { _error = e.toString(); });
    } finally {
      setState(() { _loading = false; });
    }
  }

  @override
  Widget build(BuildContext context) {
    final data = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>? ?? {};
    return Scaffold(
      appBar: AppBar(title: Text(data['name'] ?? 'Details')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: ListView(
          children: [
            if (data['imageUrl'] != null)
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.network(data['imageUrl'], height: 200, fit: BoxFit.cover),
              ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(data['location'] ?? '', style: TextStyle(color: Colors.grey[700])),
                Text('Nu. ${data['price']?.toString() ?? ''}/night', style: const TextStyle(fontWeight: FontWeight.bold)),
              ],
            ),
            const SizedBox(height: 16),
            Text(data['description'] ?? 'No description', style: const TextStyle(fontSize: 16)),
            const SizedBox(height: 24),
            if (_error != null) ...[
              Text(_error!, style: const TextStyle(color: Colors.red), textAlign: TextAlign.center),
              const SizedBox(height: 12),
            ],
            if (_success)
              const Text('Booking requested!', style: TextStyle(color: Colors.green), textAlign: TextAlign.center)
            else
              ElevatedButton(
                onPressed: _loading ? null : () => _requestBooking(data),
                child: _loading ? const CircularProgressIndicator() : const Text('Request Booking'),
              ),
          ],
        ),
      ),
    );
  }
}
