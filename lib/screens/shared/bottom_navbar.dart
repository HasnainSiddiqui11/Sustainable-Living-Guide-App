import 'package:flutter/material.dart';

class BottomNavbar extends StatelessWidget {
  const BottomNavbar({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 50,
      color: const Color(0xFF1B5E20),
      alignment: Alignment.center,
      child: const Text(
        '© 2025 Greenfinity Admin Panel',
        style: TextStyle(color: Colors.white, fontSize: 14),
      ),
    );
  }
}
