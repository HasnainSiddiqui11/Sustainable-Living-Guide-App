import 'package:flutter/material.dart';
import 'Home.dart';
import 'contact_us_page.dart';
import 'about_us.dart';
import 'image_gallery.dart';
 // 👈 Make sure this is the file that contains the AboutUs widget

class BottomNavbar extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return BottomNavigationBar(
      items: const [
        BottomNavigationBarItem(
          icon: Icon(Icons.home),
          label: 'Home',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.info),
          label: 'About Us',
        ),
          BottomNavigationBarItem(
          icon: Icon(Icons.image),
          label: 'Gallery Page',
        ),
          BottomNavigationBarItem(
          icon: Icon(Icons.contact_page),
          label: 'Contact Us',
        ),
      ],
      selectedItemColor: const Color.fromARGB(255, 11, 11, 11),
      unselectedItemColor: const Color.fromARGB(255, 69, 227, 80),
      backgroundColor: const Color.fromARGB(255, 255, 255, 255),
      elevation: 8,
      onTap: (index) {
        switch (index) {
          case 0:
             Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const Home()),
            );
            break;
          case 1:
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const AboutUs()),
            );
            break;
                case 2:
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const ImageGalleryPage()),
            );
             break;
              case 3:
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const ContactUsPage()),
            );
        }
      },
    );
  }
}
