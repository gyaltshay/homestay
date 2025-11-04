import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:homestay/utils/constants.dart';
import 'package:homestay/screens/guest/guest_bookings_screen.dart';
import 'package:provider/provider.dart';
import 'package:homestay/providers/auth_provider.dart';

class GuestHomeScreen extends StatefulWidget {
  const GuestHomeScreen({super.key});

  @override
  State<GuestHomeScreen> createState() => _GuestHomeScreenState();
}

class _GuestHomeScreenState extends State<GuestHomeScreen> {
  int _index = 0;
  String _search = '';

  @override
  Widget build(BuildContext context) {
    final pages = [
      _HomeTab(
        search: _search,
        onSearch: (val) => setState(() => _search = val),
      ),
      const GuestBookingsScreen(),
    ];
    return Scaffold(
      appBar: AppBar(
        title: const Text('Homestay Bhutan'),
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
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.bookmark_border), label: 'Bookings'),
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

class _HomeTab extends StatelessWidget {
  final String search;
  final ValueChanged<String>? onSearch;
  _HomeTab({required this.search, this.onSearch});

  @override
  Widget build(BuildContext context) {
    final query = FirebaseFirestore.instance
        .collection('homestays')
        .where('approved', isEqualTo: true);
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        children: [
          TextField(
            decoration: InputDecoration(
              hintText: 'Search by name or location',
              prefixIcon: const Icon(Icons.search),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            ),
            onChanged: onSearch,
          ),
          const SizedBox(height: 16),
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: query.snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                final docs = snapshot.data?.docs ?? [];
                final items = docs
                    .where((doc) {
                      final data = doc.data() as Map<String, dynamic>;
                      final name = data['name']?.toString().toLowerCase() ?? '';
                      final loc = data['location']?.toString().toLowerCase() ?? '';
                      return search.isEmpty ||
                          name.contains(search.toLowerCase()) ||
                          loc.contains(search.toLowerCase());
                    })
                    .toList();
                if (items.isEmpty) {
                  return const Center(child: Text('No homestays found.'));
                }
                return GridView.builder(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    childAspectRatio: 0.75,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                  ),
                  itemCount: items.length,
                  itemBuilder: (context, i) => _HomestayCard(data: items[i].data() as Map<String, dynamic>),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _HomestayCard extends StatelessWidget {
  final Map<String, dynamic> data;
  const _HomestayCard({required this.data});

  @override
  Widget build(BuildContext context) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => Navigator.pushNamed(context, AppRoutes.guestDetails, arguments: data),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: data['imageUrl'] != null
                  ? Image.network(data['imageUrl'], width: double.infinity, fit: BoxFit.cover)
                  : Container(color: Colors.grey[300]),
            ),
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(data['name'] ?? ''),
                  const SizedBox(height: 4),
                  Text(data['location'] ?? ''),
                  const SizedBox(height: 6),
                  Text('Nu. ${data['price']?.toString() ?? ''}/night'),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}


