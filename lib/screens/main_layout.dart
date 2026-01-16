import 'package:flutter/material.dart';
import 'top_header.dart';
import 'side_nav.dart';

class MainLayout extends StatefulWidget {
  const MainLayout({super.key});

  @override
  State<MainLayout> createState() => _MainLayoutState();
}

class _MainLayoutState extends State<MainLayout> {
  String selectedItem = 'Dashboard';
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  void _onItemSelected(String item) {
    setState(() {
      selectedItem = item;
    });
    Navigator.pop(context); // Closes drawer on mobile
  }

  @override
  Widget build(BuildContext context) {
    final bool isMobile = MediaQuery.of(context).size.width < 800;

    return Scaffold(
      key: _scaffoldKey,
      drawer: isMobile
          ? Drawer(
              child: SideNav(
                selected: selectedItem,
                onItemSelected: _onItemSelected,
              ),
            )
          : null,
      body: SafeArea(
        child: Column(
          children: [
            TopHeader(
              onMenuPressed: () => _scaffoldKey.currentState?.openDrawer(),
            ),
            Expanded(
              child: Row(
                children: [
                  if (!isMobile)
                    SideNav(
                      selected: selectedItem,
                      onItemSelected: _onItemSelected,
                    ),
                  Expanded(
                    child: Center(
                      child: Text(
                        'Selected: $selectedItem',
                        style: const TextStyle(fontSize: 24),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
