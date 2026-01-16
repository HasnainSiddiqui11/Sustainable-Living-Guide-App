import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../shared/top_header.dart';
import '../shared/side_nav.dart';
import '../shared/bottom_navbar.dart';
import '../middleware/admin_guard.dart';

class AdminDashboard extends StatefulWidget {
  const AdminDashboard({super.key});

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  String selectedPage = 'Dashboard';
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
        Navigator.of(context)
            .pushNamedAndRemoveUntil('/admin_login', (route) => false);
      }
    });
  }

  Future<void> _handleNavigation(String value) async {
    switch (value) {
      case 'Logout':
        await _handleLogout();
        break;
      case 'Dashboard':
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
      case 'Manage Users':
        Navigator.pushNamed(context, '/manage_users');
        break;
      case 'Manage Challenges':
        Navigator.pushNamed(context, '/manage_challenges');
        break;
      case 'Forum Details':
        Navigator.pushNamed(context, '/admin_forum_posts');
        break;
      case 'Contact Detail':
        Navigator.pushNamed(context, '/admincontact');
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isMobile = MediaQuery.of(context).size.width < 800;

    return AdminGuard(
      child: Scaffold(
        key: _scaffoldKey,
        drawer: isMobile
            ? SideNav(
                selected: selectedPage,
                onItemSelected: (value) async {
                  Navigator.pop(context);
                  if (value == 'Dashboard') {
                    setState(() {
                      selectedPage = value;
                    });
                  } else {
                    await _handleNavigation(value);
                  }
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
                  selected: selectedPage,
                  onItemSelected: (value) async {
                    if (value == 'Dashboard') {
                      setState(() {
                        selectedPage = value;
                      });
                    } else {
                      await _handleNavigation(value);
                    }
                  },
                ),
              ),
            Expanded(
              child: Column(
                children: [
                  TopHeader(
                    onMenuPressed: () =>
                        _scaffoldKey.currentState?.openDrawer(),
                    onLogoutPressed: _handleLogout,
                  ),
                  Expanded(
                    child: Container(
                      color: const Color(0xFFF8F9FA),
                      child: _buildPageContent(),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        bottomNavigationBar: const BottomNavbar(),
      ),
    );
  }

  Widget _buildPageContent() {
    switch (selectedPage) {
      case 'Dashboard':
        return _buildDashboardContent();
      default:
        return const Center(child: Text('Page Not Found'));
    }
  }

  Widget _buildDashboardContent() {
    return FutureBuilder<Map<String, int>>(
      future: _fetchDashboardCounts(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError) {
          return Center(child: Text('Error: ${snapshot.error}'));
        }

        final data = snapshot.data!;
        return LayoutBuilder(
          builder: (context, constraints) {
            int columns = 1;
            if (constraints.maxWidth > 1200) {
              columns = 4;
            } else if (constraints.maxWidth > 800) {
              columns = 2;
            }

            return SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Wrap(
                spacing: 24,
                runSpacing: 24,
                children: [
                  _buildStatCard('Total Users', '${data['users']}', Icons.people, constraints, columns),
                  _buildStatCard('Total Products', '${data['products']}', Icons.eco, constraints, columns),
                  _buildStatCard('Forum Posts', '${data['forum_posts']}', Icons.forum, constraints, columns),
                  _buildStatCard('Challenges', '${data['challenges']}', Icons.flag, constraints, columns),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Future<Map<String, int>> _fetchDashboardCounts() async {
    final users = await FirebaseFirestore.instance.collection('users').get();
    final products = await FirebaseFirestore.instance.collection('products').get();
    final posts = await FirebaseFirestore.instance.collection('forum_posts').get();
    final challenges = await FirebaseFirestore.instance.collection('challenges').get();

    return {
      'users': users.size,
      'products': products.size,
      'forum_posts': posts.size,
      'challenges': challenges.size,
    };
  }

  Widget _buildStatCard(
    String title,
    String value,
    IconData icon,
    BoxConstraints constraints,
    int columns,
  ) {
    double width = (constraints.maxWidth - (columns - 1) * 24) / columns;

    return SizedBox(
      width: width,
      child: Card(
        color: Colors.white,
        elevation: 3,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              CircleAvatar(
                radius: 24,
                backgroundColor: Colors.green.shade100,
                child: Icon(icon, color: Colors.green.shade800, size: 28),
              ),
              const SizedBox(width: 16),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    value,
                    style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
