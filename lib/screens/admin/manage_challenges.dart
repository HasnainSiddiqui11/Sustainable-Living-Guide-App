import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../shared/top_header.dart';
import '../shared/side_nav.dart';
import '../shared/bottom_navbar.dart';
import '../middleware/admin_guard.dart';

class AdminSustainableLivingPage extends StatefulWidget {
  const AdminSustainableLivingPage({super.key});

  @override
  State<AdminSustainableLivingPage> createState() => _AdminSustainableLivingPageState();
}

class _AdminSustainableLivingPageState extends State<AdminSustainableLivingPage> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final FirebaseFirestore _fire = FirebaseFirestore.instance;
  String adminName = '';

  @override
  void initState() {
    super.initState();
    _loadAdminName();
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
      case 'Manage Users':
        Navigator.pushNamed(context, '/manage_users');
        break;
      case 'Add Product':
        Navigator.pushNamed(context, '/addproduct');
        break;
      case 'Show Products':
        Navigator.pushNamed(context, '/show_products');
        break;
      case 'Carbon Tracker':
        Navigator.pushNamed(context, '/admin_carbon_tracker');
        break;
      case 'Waste Tracker':
        Navigator.pushNamed(context, '/admin_waste_tracker');
        break;
      case 'Forum Details':
        Navigator.pushNamed(context, '/admin_forum_posts');
        break;
      case 'Manage Challenges':
        Navigator.pushNamed(context, '/manage_challenges');
        break;
      case 'Contact Detail':
        Navigator.pushNamed(context, '/admincontact');
        break;
    }
  }

  void _showAddOrEditDialog({DocumentSnapshot? doc}) {
    final titleController = TextEditingController(text: doc?['title'] ?? '');
    final descController = TextEditingController(text: doc?['description'] ?? '');
    final weekController = TextEditingController(text: doc?['week']?.toString() ?? '');

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(doc == null ? 'Add Challenge' : 'Edit Challenge'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: titleController, decoration: const InputDecoration(labelText: 'Title')),
              TextField(controller: descController, decoration: const InputDecoration(labelText: 'Description')),
              TextField(
                controller: weekController,
                decoration: const InputDecoration(labelText: 'Weekday (1-7)'),
                keyboardType: TextInputType.number,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
            onPressed: () async {
              final data = {
                'title': titleController.text.trim(),
                'description': descController.text.trim(),
                'week': int.tryParse(weekController.text.trim()) ?? 1,
              };

              if (doc == null) {
                await _fire.collection('challenges').add(data);
              } else {
                await _fire.collection('challenges').doc(doc.id).update(data);
              }

              if (mounted) Navigator.pop(context);
            },
            child: Text(doc == null ? 'Add' : 'Update'),
          ),
        ],
      ),
    );
  }

  Future<void> _deleteChallenge(String id) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Confirm Delete'),
        content: const Text('Are you sure you want to delete this challenge?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await _fire.collection('challenges').doc(id).delete();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 800;

    return AdminGuard(
      child: Scaffold(
        key: _scaffoldKey,
        drawer: isMobile
            ? SideNav(
                selected: 'Manage Challenges',
                onItemSelected: (value) async {
                  Navigator.pop(context);
                  await _handleNavigation(value);
                },
              )
            : null,
        bottomNavigationBar:  BottomNavbar(),
        body: Row(
          children: [
            if (!isMobile)
              Container(
                width: 220,
                color: const Color(0xFF2E7D32),
                child: SideNav(
                  selected: 'Manage Challenges',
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
                          Row(
                            children: [
                              const Expanded(
                                child: Text('Manage Weekly Challenges',
                                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                              ),
                              ElevatedButton.icon(
                                onPressed: () => _showAddOrEditDialog(),
                                icon: const Icon(Icons.add, color: Colors.white),
                                label: const Text('Add Challenge', style: TextStyle(color: Colors.white)),
                                style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                              ),
                            ],
                          ),
                          const SizedBox(height: 20),
                          Expanded(
                            child: StreamBuilder<QuerySnapshot>(
                              stream: _fire.collection('challenges').snapshots(),
                              builder: (context, snapshot) {
                                if (!snapshot.hasData) {
                                  return const Center(child: CircularProgressIndicator());
                                }

                                final docs = snapshot.data!.docs;
                                if (docs.isEmpty) {
                                  return const Center(child: Text('No challenges found.'));
                                }

                                return ListView.separated(
                                  itemCount: docs.length,
                                  separatorBuilder: (_, __) => const Divider(),
                                  itemBuilder: (_, i) {
                                    final ch = docs[i];
                                    return ListTile(
                                      title: Text(ch['title'] ?? ''),
                                      subtitle: Text('Week: ${ch['week']}  •  ${ch['description']}'),
                                      trailing: Wrap(
                                        spacing: 8,
                                        children: [
                                          IconButton(
                                            icon: const Icon(Icons.edit, color: Colors.green),
                                            onPressed: () => _showAddOrEditDialog(doc: ch),
                                          ),
                                          IconButton(
                                            icon: const Icon(Icons.delete, color: Colors.red),
                                            onPressed: () => _deleteChallenge(ch.id),
                                          ),
                                        ],
                                      ),
                                    );
                                  },
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
