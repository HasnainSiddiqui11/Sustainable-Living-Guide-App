import 'package:flutter/material.dart';

class SideNav extends StatefulWidget {
  final String selected;
  final Function(String) onItemSelected;

  const SideNav({
    super.key,
    required this.selected,
    required this.onItemSelected,
  });

  @override
  State<SideNav> createState() => _SideNavState();
}

class _SideNavState extends State<SideNav> {
  // Track expanded state for each expandable item
  final Map<String, bool> _expandedItems = {
    'Products': false,
    'Report': false,
    'Challenges': false,
  };

  @override
  Widget build(BuildContext context) {
    return Drawer(
      elevation: 0,
      child: Container(
        color: const Color(0xFF2E7D32),
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            DrawerHeader(
              decoration: const BoxDecoration(color: Color(0xFF1B5E20)),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: const [
                  Icon(Icons.admin_panel_settings, color: Colors.white, size: 48),
                  SizedBox(height: 8),
                  Text(
                    'Greenfinity Panel',
                    style: TextStyle(color: Colors.white, fontSize: 16),
                  ),
                ],
              ),
            ),
            _buildNavItem('Dashboard', Icons.dashboard),
            _buildNavItem('Manage Users', Icons.people),
            _buildExpandableNavItem(
              label: 'Products',
              icon: Icons.inventory,
              children: [
                _buildSubItem('Add Product'),
                _buildSubItem('Show Products'),
              ],
            ),
            _buildNavItem('Forum Details', Icons.commute_rounded),
            _buildExpandableNavItem(
              label: 'Report',
              icon: Icons.bar_chart,
              children: [
                _buildNavItem('Carbon Tracker', Icons.track_changes),
                _buildNavItem('Waste Tracker', Icons.recycling),
              ],
            ),
            _buildExpandableNavItem(
              label: 'Challenges',
              icon: Icons.flag,
              children: [
                _buildNavItem('Manage Challenges', Icons.flag),
              ],
            ),
            _buildNavItem('Contact Detail', Icons.phone),
          ],
        ),
      ),
    );
  }

  // Basic navigation tile
  Widget _buildNavItem(String label, IconData icon) {
    return ListTile(
      leading: Icon(icon, color: Colors.white),
      title: Text(label, style: const TextStyle(color: Colors.white)),
      tileColor: widget.selected == label ? Colors.green.shade800 : null,
      onTap: () {
        Navigator.of(context).pop(); // Close drawer on tap (mobile support)
        widget.onItemSelected(label);
      },
    );
  }

  // Expandable navigation section
  Widget _buildExpandableNavItem({
    required String label,
    required IconData icon,
    required List<Widget> children,
  }) {
    final isExpanded = _expandedItems[label] ?? false;

    return Theme(
      data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
      child: ExpansionTile(
        key: PageStorageKey(label),
        leading: Icon(icon, color: Colors.white),
        title: Text(label, style: const TextStyle(color: Colors.white)),
        collapsedIconColor: Colors.white,
        iconColor: Colors.white,
        initiallyExpanded: isExpanded,
        onExpansionChanged: (expanded) {
          setState(() {
            _expandedItems[label] = expanded;
          });
        },
        backgroundColor: isExpanded ? Colors.green.shade800 : Colors.transparent,
        children: children,
      ),
    );
  }

  // Sub-item inside expandable section
  Widget _buildSubItem(String label) {
    return ListTile(
      contentPadding: const EdgeInsets.only(left: 72),
      title: Text(label, style: const TextStyle(color: Colors.white70)),
      tileColor: widget.selected == label ? Colors.green.shade900 : null,
      onTap: () {
        Navigator.of(context).pop(); // Close drawer on tap (mobile support)
        widget.onItemSelected(label);
      },
    );
  }
}
