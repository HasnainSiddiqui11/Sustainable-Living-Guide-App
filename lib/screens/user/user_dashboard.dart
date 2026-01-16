import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'top_header.dart';
import 'side_nav.dart';
import 'bottom_navbar.dart';

class UserDashboard extends StatefulWidget {
  const UserDashboard({super.key});

  @override
  State<UserDashboard> createState() => _UserDashboardState();
}

class _UserDashboardState extends State<UserDashboard> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  String selectedPage = 'Dashboard';
  String userName = 'User';

  int points = 0;
  int challengesCompleted = 0;
  double carbonSaved = 0;
  double wasteDiverted = 0;

  @override
  void initState() {
    super.initState();
    _loadUserName();
    _loadUserStats();
  }

  Future<void> _loadUserName() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      userName = prefs.getString('userName') ?? 'User';
    });
  }

  Future<void> _loadUserStats() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;

    final doc = await FirebaseFirestore.instance.collection('users').doc(uid).get();
    final data = doc.data();

    if (data != null) {
      setState(() {
        points = data['points'] ?? 0;
        challengesCompleted = data['challengesCompleted'] ?? 0;
        carbonSaved = (data['carbonSaved'] ?? 0).toDouble();
        wasteDiverted = (data['wasteDiverted'] ?? 0).toDouble();
      });
    }
  }

  Future<void> _handleLogout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    Navigator.of(context).pushNamedAndRemoveUntil('/login', (route) => false);
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 800;

    return Scaffold(
      key: _scaffoldKey,
      drawer: isMobile
          ? SideNav(
              selected: selectedPage,
              onItemSelected: (value) => _handleNavigation(value, isMobile),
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
                onItemSelected: (value) => _handleNavigation(value, false),
              ),
            ),
          Expanded(
            child: Column(
              children: [
 TopHeader(onMenuPressed: () => _scaffoldKey.currentState?.openDrawer()),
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
    );
  }

  void _handleNavigation(String value, bool isMobile) {
    if (value == 'Logout') {
      _handleLogout();
    } else if (value == 'Dashboard') {
      setState(() => selectedPage = value);
    } else if (value == 'Carbon Tracker') {
      Navigator.pushNamed(context, '/user_carbon_tracker');
    } else if (value == 'Waste Tracker') {
      Navigator.pushNamed(context, '/user_waste_tracker');
    } else if (value == 'Sustainable Living') {
      Navigator.pushNamed(context, '/user_sustainable_living_page');
    } else if (value == 'Eco-Lifestyle') {
      Navigator.pushNamed(context, '/usereco_lifestyle');
    } else if (value == 'Forum & Support') {
      Navigator.pushNamed(context, '/user_forum');
    } else if (value == 'Image Gallery') {
      Navigator.pushNamed(context, '/user_gallery');
    } else if (value == 'Contact Us') {
      Navigator.pushNamed(context, '/ucontact');
    }

    if (isMobile) Navigator.pop(context);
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
              _buildStatCard('Points Earned', '$points', Icons.star, constraints, columns),
              _buildStatCard('Challenges Completed', '$challengesCompleted', Icons.emoji_events, constraints, columns),
              _buildStatCard('Carbon Saved (kg)', carbonSaved.toStringAsFixed(2), Icons.co2, constraints, columns),
              _buildStatCard('Waste Diverted (%)', '${wasteDiverted.toStringAsFixed(1)}%', Icons.recycling, constraints, columns),
            ],
          ),
        );
      },
    );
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
                backgroundColor: Colors.grey.shade200,
                child: Icon(icon, color: Colors.green[800], size: 28),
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
