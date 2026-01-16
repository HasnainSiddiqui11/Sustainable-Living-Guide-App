import 'package:flutter/material.dart';

class TopHeader extends StatelessWidget {
  final VoidCallback? onMenuPressed;

  const TopHeader({super.key, this.onMenuPressed});

  @override
  Widget build(BuildContext context) {
    final bool isMobile = MediaQuery.of(context).size.width < 800;

    return Container(
      color: const Color(0xFF2E7D32),
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Left side: Menu + Title
          Row(
            children: [
              IconButton(
                icon: const Icon(Icons.menu, color: Colors.white),
                onPressed: onMenuPressed ?? () {
                  Scaffold.of(context).openDrawer();
                },
              ),
              const SizedBox(width: 8),
              const Text(
                'GreenFinity',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
              ),
            ],
          ),

          // Right side: Email and Sign In button (Sign In always visible)
          Row(
            children: [
              if (!isMobile) ...[
                const Icon(Icons.email, color: Colors.white60, size: 18),
                const SizedBox(width: 6),
                const Text('info@GreenFinity.com', style: TextStyle(color: Colors.white)),
                const SizedBox(width: 20),
              ],
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: Colors.green,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  textStyle: const TextStyle(fontWeight: FontWeight.bold),
                ),
                onPressed: () {
                  Navigator.pushNamed(context, '/login');
                },
                child: const Text('Sign In'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
