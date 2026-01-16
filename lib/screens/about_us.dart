import 'package:flutter/material.dart';
import 'top_header.dart';
import 'side_nav.dart';
import 'bottom_navbar.dart';

class AboutUs extends StatefulWidget {
  const AboutUs({super.key});

  @override
  State<AboutUs> createState() => _AboutUsState();
}

class _AboutUsState extends State<AboutUs> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  String _selectedPage = 'About';

  @override
  Widget build(BuildContext context) {
    final double width = MediaQuery.of(context).size.width;
    final bool isMobile = width < 800;

    return Scaffold(
      key: _scaffoldKey,
      drawer: SideNav(
        selected: _selectedPage,
        onItemSelected: (title) {
          Navigator.pop(context);
          setState(() => _selectedPage = title);
          Navigator.pushReplacementNamed(context, _getRouteForPage(title));
        },
      ),
   bottomNavigationBar: BottomNavbar(),

      body: Column(
        children: [
          TopHeader(onMenuPressed: () => _scaffoldKey.currentState?.openDrawer()),
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Stack(
                    alignment: Alignment.center,
                    children: [
                      Image.asset(
                        'assets/images/about_header.jpg',
                        width: double.infinity,
                        height: 280,
                        fit: BoxFit.cover,
                      ),
                      Container(
                        height: 280,
                        color: Colors.black.withOpacity(0.6),
                        alignment: Alignment.center,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: const [
                            Text(
                              'About Us',
                              style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 36,
                                  fontWeight: FontWeight.bold),
                            ),
                            SizedBox(height: 10),
                            Text(
                              '',
                              style:
                                  TextStyle(color: Colors.greenAccent, fontSize: 16),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 40),
                    child: isMobile
                        ? Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildTextContent(),
                              const SizedBox(height: 30),
                              _buildImage(isMobile),
                            ],
                          )
                        : Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(flex: 3, child: _buildTextContent()),
                              const SizedBox(width: 30),
                              Expanded(flex: 2, child: _buildImage(isMobile)),
                            ],
                          ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTextContent() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'ABOUT US',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: Colors.green,
            letterSpacing: 1.5,
          ),
        ),
        const SizedBox(height: 10),
        const Text(
          'We are Taking Small Steps\nto Make Earth Better Planet',
          style: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.bold,
            color: Colors.black,
            height: 1.3,
          ),
        ),
        const SizedBox(height: 20),
        const Text(
          'One of the serious issues faced by our modern world is environmental pollution, and it is one the most significant challenges that the world is facing in our day.',
          style: TextStyle(fontSize: 15, height: 1.6, color: Colors.black87),
        ),
        const SizedBox(height: 12),
        const Text(
          'Environmental pollution has existed for centuries. But, it began to be a severe issue following the industrial revolution in the 19th century. Pollution generally takes place when pollutants pollute the natural surroundings and it can bring about changes that affect our everyday lifestyles unfavorably.',
          style: TextStyle(fontSize: 15, height: 1.6, color: Colors.black87),
        ),
        const SizedBox(height: 20),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: const [
            Icon(Icons.add_circle, color: Colors.green),
            SizedBox(width: 8),
            Expanded(
              child: Text(
                'Protect and enhance environment for future generations.',
                style: TextStyle(fontSize: 15),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: const [
            Icon(Icons.add_circle, color: Colors.green),
            SizedBox(width: 8),
            Expanded(
              child: Text(
                'Ecosystems are imperative to maintaining a healthy planet.',
                style: TextStyle(fontSize: 15),
              ),
            ),
          ],
        ),
        const SizedBox(height: 25),
        // Row(
        //   children: [
        //     ElevatedButton(
        //       onPressed: () {},
        //       style: ElevatedButton.styleFrom(
        //         backgroundColor: Colors.green,
        //         padding:
        //             const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        //         shape: RoundedRectangleBorder(
        //             borderRadius: BorderRadius.circular(30)),
        //       ),
        //       child: const Text("MORE DETAILS"),
        //     ),
        //     const SizedBox(width: 16),
        //     OutlinedButton(
        //       onPressed: () {},
        //       style: OutlinedButton.styleFrom(
        //         side: const BorderSide(color: Colors.black),
        //         padding:
        //             const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        //         shape: RoundedRectangleBorder(
        //             borderRadius: BorderRadius.circular(30)),
        //       ),
        //       child:
        //           const Text("WATCH VIDEO", style: TextStyle(color: Colors.black)),
        //     ),
        //   ],
        // ),
      ],
    );
  }

  Widget _buildImage(bool isMobile) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: Image.asset(
        'assets/images/plant_office.jpg',
        height: isMobile ? 250 : 350,
        fit: BoxFit.cover,
      ),
    );
  }

  String _getRouteForPage(String title) {
    switch (title) {
      case 'Home':
        return '/';
      case 'Carbon Tracker':
        return '/carbon_tracker_page';
        case 'Waste Tracker':
        return '/waste_tracker_page';
      case 'Eco-Lifestyle':
        return '/eco_lifestyle';
      case 'Sustainable Living':
        return '/sustainable_living_page';
            case 'Forum & Support':
        return '/support';
      case 'Gallery Page':
        return '/gallery';
      case 'Contact Us':
        return '/contact_us';
      default:
        return '/about';
    }
  }
}
