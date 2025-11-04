import 'package:flutter/material.dart';
import 'package:homestay/utils/constants.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart' hide AuthProvider;
import 'package:homestay/screens/host/host_add_homestay_screen.dart';
import 'package:provider/provider.dart';
import 'package:homestay/providers/auth_provider.dart';

class HostDashboardScreen extends StatefulWidget {
  const HostDashboardScreen({super.key});

  @override
  State<HostDashboardScreen> createState() => _HostDashboardScreenState();
}

class _HostDashboardScreenState extends State<HostDashboardScreen> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final pages = [
      _DashboardTab(),
      const HostBookingRequestsScreen(),
      const HostAddHomestayScreen(),
    ];
    return Scaffold(
      appBar: AppBar(
        title: const Text('Host Dashboard'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => _handleLogout(context),
            tooltip: 'Logout',
          ),
        ],
      ),
      body: pages[_index],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _index,
        onTap: (i) => setState(() => _index = i),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.dashboard), label: 'Overview'),
          BottomNavigationBarItem(icon: Icon(Icons.book_online), label: 'Requests'),
          BottomNavigationBarItem(icon: Icon(Icons.add_home), label: 'Add'),
        ],
      ),
    );
  }

  Future<void> _handleLogout(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Logout'),
        content: const Text('Are you sure you want to logout?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Logout'),
          ),
        ],
      ),
    );
    if (confirmed == true && context.mounted) {
      await context.read<AuthProvider>().signOut();
      if (context.mounted) {
        Navigator.pushReplacementNamed(context, AppRoutes.login);
      }
    }
  }
}

class _DashboardTab extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: GridView.count(
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        children: const [
          _MetricCard(title: 'Listings', value: '3'),
          _MetricCard(title: 'Bookings', value: '5'),
        ],
      ),
    );
  }
}

class _MetricCard extends StatelessWidget {
  final String title;
  final String value;
  const _MetricCard({required this.title, required this.value});
  @override
  Widget build(BuildContext context) {
    return Card(
      child: Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Text(value, style: AppTextStyles.heading1),
          const SizedBox(height: 6),
          Text(title),
        ]),
      ),
    );
  }
}

class HostBookingRequestsScreen extends StatelessWidget {
  const HostBookingRequestsScreen({super.key});

  Future<List<String>> _getMyHomestayIds() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return [];
    final qs = await FirebaseFirestore.instance
        .collection('homestays')
        .where('hostId', isEqualTo: user.uid)
        .get();
    return qs.docs.map((d) => d['id'] as String).toList();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<String>>(
      future: _getMyHomestayIds(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        final ids = snapshot.data!;
        if (ids.isEmpty) {
          return const Center(child: Text('No listings, so no requests yet.'));
        }
        return StreamBuilder<QuerySnapshot>(
          stream: FirebaseFirestore.instance
              .collection('bookings')
              .where('homestayId', whereIn: ids)
              .snapshots(),
          builder: (context, snaps) {
            if (!snaps.hasData) {
              return const Center(child: CircularProgressIndicator());
            }
            final docs = snaps.data!.docs;
            if (docs.isEmpty) {
              return const Center(child: Text('No booking requests.'));
            }
            return ListView.builder(
              itemCount: docs.length,
              itemBuilder: (context, i) {
                final data = docs[i].data() as Map<String, dynamic>;
                final id = docs[i].id;
                return Card(
                  child: ListTile(
                    title: Text('Homestay: ${data['homestayId']}'),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Guest: ${data['guestEmail']}'),
                        Text('Status: ${data['status']}'),
                      ],
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (data['status'] == 'pending') ...[
                          OutlinedButton(
                            onPressed: () => _setStatus(id, 'rejected'),
                            child: const Text('Reject'),
                          ),
                          const SizedBox(width: 6),
                          ElevatedButton(
                            onPressed: () => _setStatus(id, 'approved'),
                            child: const Text('Approve'),
                          )
                        ] else
                          Text(data['status'].toString().toUpperCase()),
                      ],
                    ),
                  ),
                );
              },
            );
          },
        );
      },
    );
  }

  void _setStatus(String bookingId, String status) {
    FirebaseFirestore.instance
        .collection('bookings')
        .doc(bookingId)
        .update({'status': status});
  }
}


