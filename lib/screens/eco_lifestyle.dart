import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'top_header.dart';
import 'side_nav.dart';
import 'bottom_navbar.dart';

enum Category {
  all,
  kitchen,
  travel,
  energy,
  fashion,
  cleaning,
  gardening,
  electronics,
}

class EcoLifestylePage extends StatefulWidget {
  const EcoLifestylePage({super.key});

  @override
  State<EcoLifestylePage> createState() => _EcoLifestylePageState();
}

class _EcoLifestylePageState extends State<EcoLifestylePage> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  String _selectedPage = 'Eco-Lifestyle';
  Category selectedCategory = Category.all;
  TextEditingController searchController = TextEditingController();

  int _getCrossAxisCount(double width) {
    if (width < 600) return 1;
    if (width < 1024) return 2;
    return 4;
  }

  Category categoryFromString(String category) {
    return Category.values.firstWhere(
      (e) => e.name.toLowerCase() == category.toLowerCase(),
      orElse: () => Category.all,
    );
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final isMobile = width < 600;

    return Scaffold(
      key: _scaffoldKey,
      drawer: SideNav(
        selected: _selectedPage,
        onItemSelected: (title) {
          Navigator.pop(context);
          setState(() => _selectedPage = title);
          switch (title) {
            case 'Home':
              Navigator.pushReplacementNamed(context, '/');
              break;
            case 'Carbon Tracker':
              Navigator.pushReplacementNamed(context, '/carbon_tracker_page');
              break;
            case 'Waste Tracker':
              Navigator.pushReplacementNamed(context, '/waste_tracker_page');
              break;
            case 'Eco-Lifestyle':
              Navigator.pushReplacementNamed(context, '/eco_lifestyle');
              break;
            case 'Sustainable Living':
              Navigator.pushReplacementNamed(context, '/sustainable_living_page');
              break;
            case 'Forum & Support':
              Navigator.pushReplacementNamed(context, '/support');
              break;
            default:
              Navigator.pushReplacementNamed(context, '/');
          }
        },
      ),
      bottomNavigationBar: BottomNavbar(),
      body: Column(
        children: [
          TopHeader(onMenuPressed: () => _scaffoldKey.currentState?.openDrawer()),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ✅ Scrollable Banner
                  Stack(
                    alignment: Alignment.center,
                    children: [
                      Image.asset('assets/images/eco_banner.jpg',
                          width: double.infinity, height: 200, fit: BoxFit.cover),
                      Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              Colors.green.withOpacity(0.6),
                              Colors.black.withOpacity(0.5)
                            ],
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                          ),
                        ),
                        width: double.infinity,
                        height: 200,
                        alignment: Alignment.center,
                        child: const Text(
                          'Eco-Friendly Lifestyle',
                          style: TextStyle(
                              color: Colors.white,
                              fontSize: 32,
                              fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 30),

                  const Text('Sustainable Choices for a Greener Tomorrow',
                      style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: Colors.black)),
                  const SizedBox(height: 10),
                  Text(
                    'Explore eco-products tailored to your lifestyle. Filter by category or search by name.',
                    style:
                        TextStyle(fontSize: 15, color: Colors.green.shade700),
                  ),
                  const SizedBox(height: 30),
                  isMobile
                      ? Column(children: [
                          _buildChips(),
                          const SizedBox(height: 16),
                          _buildSearchBar()
                        ])
                      : Row(children: [
                          Expanded(child: _buildChips()),
                          const SizedBox(width: 16),
                          SizedBox(width: 250, child: _buildSearchBar()),
                        ]),
                  const SizedBox(height: 30),
                  StreamBuilder<QuerySnapshot>(
                    stream: FirebaseFirestore.instance
                        .collection('products')
                        .snapshots(),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState ==
                          ConnectionState.waiting) {
                        return const Center(
                            child: CircularProgressIndicator());
                      }

                      if (!snapshot.hasData ||
                          snapshot.data!.docs.isEmpty) {
                        return const Center(
                            child: Text('No eco-products available.'));
                      }

                      final filteredProducts = snapshot.data!.docs.where((doc) {
                        final title =
                            doc['name'].toString().toLowerCase();
                        final catStr =
                            doc['categoryName'].toString().toLowerCase();
                        final matchesSearch = searchController.text.isEmpty ||
                            title.contains(
                                searchController.text.toLowerCase());
                        final matchesCategory =
                            selectedCategory == Category.all ||
                                categoryFromString(catStr) ==
                                    selectedCategory;
                        return matchesSearch && matchesCategory;
                      }).toList();

                      if (filteredProducts.isEmpty) {
                        return const Center(
                            child: Text('No matching products found.'));
                      }

                      return Column(
                        children: [
                          GridView.builder(
                            shrinkWrap: true,
                            physics:
                                const NeverScrollableScrollPhysics(),
                            gridDelegate:
                                SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount:
                                  _getCrossAxisCount(width),
                              childAspectRatio: 0.8,
                              mainAxisSpacing: 20,
                              crossAxisSpacing: 20,
                            ),
                            itemCount: filteredProducts.length,
                            itemBuilder: (context, index) {
                              final doc = filteredProducts[index];
                              final title = doc['name'] ?? 'Unnamed';
                              final imageData = doc['image'];
                              Widget imageWidget;
                              try {
                                if (imageData.toString().startsWith('http')) {
                                  imageWidget = Image.network(imageData,
                                      fit: BoxFit.contain);
                                } else {
                                  Uint8List bytes =
                                      base64Decode(imageData);
                                  imageWidget = Image.memory(bytes,
                                      fit: BoxFit.contain);
                                }
                              } catch (_) {
                                imageWidget = const Icon(Icons.broken_image,
                                    size: 50);
                              }
                              return _buildHoverableCard(
                                  title, imageWidget);
                            },
                          ),
                          const SizedBox(height: 40),
                          _ecoInfoCards()
                        ],
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChips() {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: Category.values.map((cat) {
        final String label = cat.name.toUpperCase();
        return ChoiceChip(
          label: Text(label),
          selected: selectedCategory == cat,
          shape: const StadiumBorder(),
          selectedColor: Colors.green.shade200,
          onSelected: (_) => setState(() => selectedCategory = cat),
        );
      }).toList(),
    );
  }

  Widget _buildSearchBar() {
    return TextField(
      controller: searchController,
      decoration: InputDecoration(
        contentPadding: const EdgeInsets.symmetric(vertical: 10),
        prefixIcon: const Icon(Icons.search),
        hintText: 'Search...',
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(30),
          borderSide: BorderSide(color: Colors.green.shade200),
        ),
      ),
      onChanged: (_) => setState(() {}),
    );
  }

  Widget _buildHoverableCard(String title, Widget image) {
    final ValueNotifier<bool> hoverNotifier = ValueNotifier(false);
    return MouseRegion(
      onEnter: (_) => hoverNotifier.value = true,
      onExit: (_) => hoverNotifier.value = false,
      child: ValueListenableBuilder<bool>(
        valueListenable: hoverNotifier,
        builder: (context, isHovered, _) {
          return AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            transform: isHovered
                ? Matrix4.translationValues(0, -5, 0)
                : Matrix4.identity(),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.green.shade300),
              boxShadow: [
                BoxShadow(
                  color: Colors.green.withOpacity(isHovered ? 0.4 : 0.15),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Expanded(child: image),
                const SizedBox(height: 10),
                Text(title,
                    style: const TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 16),
                    textAlign: TextAlign.center),
                const SizedBox(height: 5),
                Text('Eco-friendly, reusable & sustainable!',
                    style: TextStyle(
                        fontSize: 13, color: Colors.green.shade700),
                    textAlign: TextAlign.center),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _ecoInfoCards() {
    return Column(
      children: [
        _infoCard(
          icon: Icons.public,
          title: 'Eco-Travel Suggestions',
          description:
              'Make your journeys more sustainable by choosing eco-conscious options like public transport, eco-hotels, and reusable travel gear.',
          bullets: [
            'Use public transportation or carpool.',
            'Stay at eco-certified hotels.',
            'Carry a reusable bottle and cutlery.',
            'Pack light to reduce emissions.',
          ],
        ),
        const SizedBox(height: 30),
        _infoCard(
          icon: Icons.verified_user,
          title: 'Green Certifications & Labels',
          description:
              'Look for eco-labels like USDA Organic, Fair Trade, and Energy Star. These ensure the product meets environmental and ethical standards.',
          bullets: [
            'USDA Organic',
            'Fair Trade',
            'Energy Star',
            'FSC Certified',
          ],
        ),
        const SizedBox(height: 30),
        _infoCard(
          icon: Icons.lightbulb_outline,
          title: 'Daily Eco Habits',
          description:
              'Small changes in your routine can make a big environmental impact.',
          bullets: [
            'Turn off lights when not in use.',
            'Carry reusable bags while shopping.',
            'Buy local and seasonal food.',
            'Recycle and compost properly.',
          ],
        ),
        const SizedBox(height: 30),
        _infoCard(
          icon: Icons.eco,
          title: 'Did You Know?',
          description: 'Fun eco facts to inspire greener living.',
          bullets: [
            'Recycling 1 aluminum can saves enough energy to run a TV for 3 hours.',
            '1 reusable bag can replace 700+ plastic ones yearly.',
            'Fixing leaks can save 10,000+ liters of water annually.',
          ],
        ),
        const SizedBox(height: 40),
      ],
    );
  }

  Widget _infoCard({
    required IconData icon,
    required String title,
    required String description,
    required List<String> bullets,
  }) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.green.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.green.shade200),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: Colors.green, size: 30),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87)),
                const SizedBox(height: 8),
                Text(description,
                    style: TextStyle(
                        fontSize: 15, color: Colors.green.shade800)),
                const SizedBox(height: 10),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: bullets.map((b) => Text('• $b')).toList(),
                )
              ],
            ),
          ),
        ],
      ),
    );
  }
}
