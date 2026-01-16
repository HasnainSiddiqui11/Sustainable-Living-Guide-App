import 'package:flutter/material.dart';
import '../user/uhome.dart';
import '../user/uabout_us.dart';
import '../user/image_gallery.dart';
import '../user/ucontact_us_page.dart';

class BottomNavbar extends StatelessWidget {
  const BottomNavbar({super.key});

  int _getCurrentIndex(BuildContext context) {
    final widgetName = context.widget.runtimeType.toString();

    if (widgetName.contains('AboutUs')) return 1;
    if (widgetName.contains('ImageGallery')) return 2;
    if (widgetName.contains('ContactUs')) return 3;
    return 0;
  }

  void _onTap(BuildContext context, int index) {
    final widgetName = context.widget.runtimeType.toString();

    switch (index) {
      case 0:
        if (!widgetName.contains('HomeUser')) {
          Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const HomeUser()));
        }
        break;
      case 1:
        if (!widgetName.contains('AboutUs')) {
          Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const UAboutUsPage()));
        }
        break;
      case 2:
        if (!widgetName.contains('ImageGallery')) {
          Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const UImageGalleryPage()));
        }
        break;
      case 3:
        if (!widgetName.contains('ContactUs')) {
          Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const UContactUsPage()));
        }
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentIndex = _getCurrentIndex(context);

    return BottomNavigationBar(
      currentIndex: currentIndex,
      onTap: (index) => _onTap(context, index),
      selectedItemColor: Colors.black,
      unselectedItemColor: const Color(0xFF45E350),
      backgroundColor: Colors.white,
      type: BottomNavigationBarType.fixed,
      elevation: 8,
      items: const [
        BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
        BottomNavigationBarItem(icon: Icon(Icons.info), label: 'About Us'),
        BottomNavigationBarItem(icon: Icon(Icons.image), label: 'Gallery'),
        BottomNavigationBarItem(icon: Icon(Icons.contact_page), label: 'Contact Us'),
      ],
    );
  }
}
