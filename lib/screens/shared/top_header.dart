import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class TopHeader extends StatefulWidget {
  final VoidCallback onMenuPressed;
  final VoidCallback? onLogoutPressed;

  const TopHeader({
    super.key,
    required this.onMenuPressed,
    this.onLogoutPressed,
  });

  @override
  State<TopHeader> createState() => _TopHeaderState();
}

class _TopHeaderState extends State<TopHeader> {
  String adminName = 'Admin';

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

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 800;

    return Container(
      width: double.infinity,
      height: 60,
      color: const Color(0xFF1B5E20),
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          if (isMobile)
            IconButton(
              icon: const Icon(Icons.menu, color: Colors.white),
              onPressed: widget.onMenuPressed,
            ),

          const Spacer(),

          Row(
            children: [
              const Icon(Icons.account_circle, color: Colors.white),
              const SizedBox(width: 6),
              Text(
                'Welcome, $adminName',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: Colors.white,
                ),
              ),
             ElevatedButton.icon(
  onPressed: widget.onLogoutPressed,
  icon: Icon(Icons.logout, color: Colors.green.shade800), // ✅ Green icon
  label: Text(
    'Logout',
    style: TextStyle(color: Colors.green.shade800), // ✅ Green text
  ),
  style: ElevatedButton.styleFrom(
    backgroundColor: Colors.white, // ✅ White background
    elevation: 0,
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(6),
      side: BorderSide(color: Colors.green.shade800), // Optional green border
    ),
  ),
),

            ],
          ),
        ],
      ),
    );
  }
}
