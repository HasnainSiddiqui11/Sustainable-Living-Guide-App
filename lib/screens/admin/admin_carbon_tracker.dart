import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../shared/top_header.dart';
import '../shared/side_nav.dart';
import '../shared/bottom_navbar.dart';
import '../middleware/admin_guard.dart';

class AdminCarbonTrackerPage extends StatefulWidget {
  const AdminCarbonTrackerPage({super.key});

  @override
  State<AdminCarbonTrackerPage> createState() => _AdminCarbonTrackerPageState();
}

class _AdminCarbonTrackerPageState extends State<AdminCarbonTrackerPage> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  String _searchQuery = '';
  String? currentAdminEmail;
  String adminName = '';

  @override
  void initState() {
    super.initState();
    _loadAdminName();
    currentAdminEmail = FirebaseAuth.instance.currentUser?.email;
  }

  Future<void> _loadAdminName() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      adminName = prefs.getString('adminName') ?? 'Admin';
    });
  }

  Future<void> _handleLogout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        Navigator.of(context).pushNamedAndRemoveUntil('/admin_login', (route) => false);
      }
    });
  }

  Future<void> _handleNavigation(String value) async {
    switch (value) {
      case 'Logout':
        await _handleLogout();
        break;
      case 'Dashboard':
        Navigator.pushNamed(context, '/admin_dashboard');
        break;
      case 'Add Product':
        Navigator.pushNamed(context, '/addproduct');
        break;
      case 'Show Products':
        Navigator.pushNamed(context, '/show_products');
        break;
      case 'Manage Users':
        Navigator.pushNamed(context, '/manage_users');
        break;
      case 'Forum Details':
        Navigator.pushNamed(context, '/admin_forum_posts');
        break;
      case 'Carbon Tracker':
        Navigator.pushNamed(context, '/admin_carbon_tracker');
        break;
      case 'Waste Tracker':
        Navigator.pushNamed(context, '/admin_waste_tracker');
        break;
      case 'Manage Challenges':
        Navigator.pushNamed(context, '/manage_challenges');
        break;
      case 'Contact Detail':
        Navigator.pushNamed(context, '/admincontact');
        break;
    }
  }

  Future<void> _deleteEntry(String userId, String docId) async {
    await FirebaseFirestore.instance
        .collection('users')
        .doc(userId)
        .collection('carbon_history')
        .doc(docId)
        .delete();

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('✅ Entry deleted')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 800;

    return AdminGuard(
      child: Scaffold(
        key: _scaffoldKey,
        drawer: isMobile
            ? SideNav(
                selected: 'Carbon Tracker',
                onItemSelected: (value) async {
                  Navigator.pop(context); // close drawer first
                  await _handleNavigation(value);
                },
              )
            : null,
        body: Row(
          children: [
            if (!isMobile)
              Container(
                width: 220,
                color: const Color(0xFF2E7D32),
                child: SideNav(
                  selected: 'Carbon Tracker',
                  onItemSelected: _handleNavigation,
                ),
              ),
            Expanded(
              child: Column(
                children: [
                  TopHeader(
                    onMenuPressed: () => _scaffoldKey.currentState?.openDrawer(),
                    onLogoutPressed: _handleLogout,
                  ),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'User Carbon Tracker History',
                            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 20),
                          TextField(
                            decoration: const InputDecoration(
                              labelText: 'Search by user email...',
                              border: OutlineInputBorder(),
                            ),
                            onChanged: (value) => setState(() => _searchQuery = value.toLowerCase()),
                          ),
                          const SizedBox(height: 20),
                          Expanded(
                            child: StreamBuilder<QuerySnapshot>(
                              stream: FirebaseFirestore.instance.collection('users').snapshots(),
                              builder: (context, userSnapshot) {
                                if (!userSnapshot.hasData) return const CircularProgressIndicator();

                                final users = userSnapshot.data!.docs;

                                final filteredUsers = users.where((doc) {
                                  final email = doc['email']?.toString().toLowerCase() ?? '';
                                  return email.contains(_searchQuery);
                                });

                                return ListView(
                                  children: filteredUsers.map((userDoc) {
                                    final userId = userDoc.id;
                                    final userEmail = userDoc['email'] ?? 'Unknown';

                                    return StreamBuilder<QuerySnapshot>(
                                      stream: FirebaseFirestore.instance
                                          .collection('users')
                                          .doc(userId)
                                          .collection('carbon_history')
                                          .orderBy('timestamp', descending: true)
                                          .snapshots(),
                                      builder: (context, historySnapshot) {
                                        if (!historySnapshot.hasData || historySnapshot.data!.docs.isEmpty) {
                                          return const SizedBox.shrink();
                                        }

                                        final history = historySnapshot.data!.docs;

                                        return Card(
                                          margin: const EdgeInsets.symmetric(vertical: 10),
                                          elevation: 2,
                                          child: Padding(
                                            padding: const EdgeInsets.all(12),
                                            child: Column(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  userEmail,
                                                  style: const TextStyle(
                                                      fontSize: 18, fontWeight: FontWeight.bold),
                                                ),
                                                const SizedBox(height: 10),
                                                Container(
                                                  padding: const EdgeInsets.symmetric(
                                                      vertical: 8, horizontal: 12),
                                                  color: Colors.grey.shade300,
                                                  child: Row(
                                                    children: const [
                                                      Expanded(flex: 2, child: Text('Date')),
                                                      Expanded(child: Text('Transport')),
                                                      Expanded(child: Text('Energy')),
                                                      Expanded(child: Text('Food')),
                                                      Expanded(child: Text('Total CO₂')),
                                                      SizedBox(width: 40), // Delete icon space
                                                    ],
                                                  ),
                                                ),
                                                const SizedBox(height: 6),
                                                ...history.map((doc) {
                                                  final data = doc.data() as Map<String, dynamic>;
                                                  final date = (data['timestamp'] as Timestamp?)
                                                      ?.toDate()
                                                      .toString()
                                                      .split('.')[0];

                                                  return Padding(
                                                    padding: const EdgeInsets.symmetric(vertical: 6.0),
                                                    child: Row(
                                                      children: [
                                                        Expanded(flex: 2, child: Text(date ?? 'Unknown')),
                                                        Expanded(child: Text('${data['transport']}')),
                                                        Expanded(child: Text('${data['energy']}')),
                                                        Expanded(child: Text('${data['food']}')),
                                                        Expanded(
                                                            child: Text('${data['total']?.toStringAsFixed(2)} kg')),
                                                        IconButton(
                                                          icon: const Icon(Icons.delete, color: Colors.red),
                                                          onPressed: () => _deleteEntry(userId, doc.id),
                                                        ),
                                                      ],
                                                    ),
                                                  );
                                                }).toList(),
                                              ],
                                            ),
                                          ),
                                        );
                                      },
                                    );
                                  }).toList(),
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        bottomNavigationBar: BottomNavbar(),
      ),
    );
  }
}
