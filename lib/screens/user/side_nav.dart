// side_nav.dart
import 'package:flutter/material.dart';
// import 'image_gallery.dart' hide BottomNavbar;
// import 'About_Us.dart';

class SideNav extends StatelessWidget {
  final ValueChanged<String> onItemSelected;
  final String selected;

  const SideNav({super.key, required this.onItemSelected, required this.selected});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 220,
      color: Colors.green.shade800,
      child: Column(
        children: [
          const SizedBox(height: 30),
          // const Text('Carbon Tracker', style: TextStyle(fontSize: 20, color: Colors.white)),
          const SizedBox(height: 20),
          _buildNavItem('Home', Icons.dashboard),
          _buildNavItem('Carbon Tracker', Icons.track_changes),
          _buildNavItem('Waste Tracker',Icons.recycling),
          _buildNavItem('Eco-Lifestyle', Icons.shopping_bag),
          _buildNavItem('Sustainable Living', 	Icons.eco),
          _buildNavItem('Forum & Support', 	Icons.commute_rounded),
        ],
      ),
    );
  }

  Widget _buildNavItem(String title, IconData icon) {
    final isSelected = selected == title;
    return ListTile(
      leading: Icon(icon, color: Colors.white),
      title: Text(title, style: TextStyle(color: Colors.white)),
      selected: isSelected,
      selectedTileColor: Colors.green.shade600,
      onTap: () => onItemSelected(title),
    );
  }
}
