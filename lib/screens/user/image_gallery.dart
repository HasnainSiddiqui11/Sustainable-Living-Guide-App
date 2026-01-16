import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../user/top_header.dart';
import '../user/bottom_navbar.dart';
import '../user/side_nav.dart';

class UImageGalleryPage extends StatefulWidget {
  const UImageGalleryPage({super.key});

  @override
  State<UImageGalleryPage> createState() => _UImageGalleryPageState();
}

class _UImageGalleryPageState extends State<UImageGalleryPage> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  String _selectedPage = 'Image Gallery';

  static const List<Map<String, String>> eventData = [
    {
      'image': 'assets/images/event1.jpg',
      'title': 'Tree Plantation',
      'description': 'We planted over 500 trees across the city to promote green spaces.'
    },
    {
      'image': 'assets/images/event2.jpg',
      'title': 'Beach Cleanup',
      'description': 'Volunteers cleaned 3 tons of plastic waste from the shoreline.'
    },
    {
      'image': 'assets/images/event3.jpg',
      'title': 'Awareness Walk',
      'description': 'A walk to spread awareness on climate change and pollution.'
    },
    {
      'image': 'assets/images/event4.jpg',
      'title': 'Solar Camp',
      'description': 'Installed solar panels in rural schools to promote clean energy.'
    },
    {
      'image': 'assets/images/event5.jpg',
      'title': 'Eco Fest',
      'description': 'Hosted eco-friendly stalls and workshops for youth.'
    },
    {
      'image': 'assets/images/event6.jpg',
      'title': 'Water Conservation',
      'description': 'Educated locals on rainwater harvesting and water saving.'
    },
    {
      'image': 'assets/images/event7.png',
      'title': 'Animal Rescue',
      'description': 'Helped rescue and treat injured stray animals in the community.'
    },
    {
      'image': 'assets/images/event8.jpg',
      'title': 'Green Workshops',
      'description': 'Taught kids how to upcycle and reuse waste at home.'
    },
    {
      'image': 'assets/images/event9.jpg',
      'title': 'Cycling Rally',
      'description': 'Promoted eco-friendly transport with a city-wide cycling rally.'
    },
    {
      'image': 'assets/images/event10.jpg',
      'title': 'Composting Camp',
      'description': 'Trained people to compost kitchen waste and use as fertilizer.'
    },
    {
      'image': 'assets/images/event11.png',
      'title': 'Plastic-Free Drive',
      'description': 'Distributed cloth bags and banned plastic in local shops.'
    },
  ];

  @override
  void initState() {
    super.initState();
    _checkUserAuth();
  }

  void _checkUserAuth() {
    FirebaseAuth.instance.authStateChanges().listen((User? user) {
      if (user == null) {
        Navigator.of(context).pushNamedAndRemoveUntil('/login', (route) => false);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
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
      bottomNavigationBar: const BottomNavbar(),
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: TopHeader(onMenuPressed: () => _scaffoldKey.currentState?.openDrawer()),
          ),
          SliverToBoxAdapter(
            child: Container(
              height: 251,
              width: double.infinity,
              decoration: BoxDecoration(
                image: const DecorationImage(
                  image: AssetImage('assets/images/gallery_header.jpg'),
                  fit: BoxFit.cover,
                ),
                color: Colors.black.withOpacity(0.6),
                backgroundBlendMode: BlendMode.darken,
              ),
              child: const Center(
                child: Text(
                  'Image Gallery',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 30),
            sliver: SliverLayoutBuilder(
              builder: (context, constraints) {
                double width = constraints.crossAxisExtent;
                int crossAxisCount;

                // ✅ Improved logic: 2 cards/row for mobile, 3 or 4 for wider screens
                if (width < 900) {
                  crossAxisCount = 2;
                } else if (width < 1200) {
                  crossAxisCount = 3;
                } else {
                  crossAxisCount = 4;
                }

                return SliverGrid(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final event = eventData[index];
                      return Card(
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        elevation: 3,
                        clipBehavior: Clip.antiAlias,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Expanded(
                              flex: 5,
                              child: Image.asset(
                                event['image']!,
                                fit: BoxFit.cover,
                              ),
                            ),
                            Expanded(
                              flex: 3,
                              child: Padding(
                                padding: const EdgeInsets.all(10.0),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      event['title']!,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 14,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Expanded(
                                      child: Text(
                                        event['description']!,
                                        style: const TextStyle(fontSize: 12, height: 1.3),
                                        overflow: TextOverflow.ellipsis,
                                        maxLines: 3,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                    childCount: eventData.length,
                  ),
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: crossAxisCount,
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 16,
                    childAspectRatio: 0.9,
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  String _getRouteForPage(String title) {
    switch (title) {
      case 'Home':
        return '/uhome';
      case 'Carbon Tracker':
        return '/user_carbon_tracker';
      case 'Waste Tracker':
        return '/user_waste_tracker';
      case 'Eco-Lifestyle':
        return '/eco_lifestyle';
      case 'Sustainable Living':
        return '/sustainable_living_page';
      case 'Forum & Support':
        return '/user_forum';
      case 'Image Gallery':
        return '/ugallery';
      case 'Contact Us':
        return '/ucontact';
      case 'About Us':
        return '/uabout';
      default:
        return '/uhome';
    }
  }
}
