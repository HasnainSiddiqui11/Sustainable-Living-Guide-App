// Your imports remain unchanged
import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../shared/top_header.dart';
import '../shared/side_nav.dart';
import '../shared/bottom_navbar.dart';
import '../middleware/admin_guard.dart';
import 'edit_product_page.dart';

class ShowProductsPage extends StatefulWidget {
  const ShowProductsPage({super.key});

  @override
  State<ShowProductsPage> createState() => _ShowProductsPageState();
}

class _ShowProductsPageState extends State<ShowProductsPage> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  String _selectedCategory = 'All';
  String _searchQuery = '';
  int _itemsPerPage = 10;
  int _currentPage = 0;

  List<String> categories = [
    'All', 'Kitchen', 'Travel', 'Energy', 'Fashion', 'Cleaning', 'Gardening', 'Electronics'
  ];

  Future<void> _handleLogout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    if (mounted) {
      Navigator.of(context).pushNamedAndRemoveUntil('/admin_login', (route) => false);
    }
  }

  Future<void> _handleNavigation(String value) async {
    Navigator.pop(context); // Close drawer first
    switch (value) {
      case 'Logout':
        await _handleLogout();
        break;
      case 'Dashboard':
        Navigator.pushNamed(context, '/admin_dashboard');
        break;
      case 'Add Product':
        Navigator.pushNamed(context, '/addproduct');
        break;
      case 'Manage Users':
        Navigator.pushNamed(context, '/manage_users');
        break;
      case 'Forum Details':
        Navigator.pushNamed(context, '/admin_forum_posts');
        break;
      case 'Carbon Tracker':
        Navigator.pushNamed(context, '/admin_carbon_tracker');
        break;
      case 'Waste Tracker':
        Navigator.pushNamed(context, '/admin_waste_tracker');
        break;
      case 'Manage Challenges':
        Navigator.pushNamed(context, '/manage_challenges');
        break;
      case 'Contact Detail':
        Navigator.pushNamed(context, '/admincontact');
        break;
    }
  }

  Future<void> _deleteProduct(String productId) async {
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirm Delete'),
        content: const Text('Are you sure you want to delete this product?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            style: TextButton.styleFrom(foregroundColor: Colors.green),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              foregroundColor: Colors.white,
              backgroundColor: Colors.red.shade700,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (shouldDelete == true) {
      await FirebaseFirestore.instance.collection('products').doc(productId).delete();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('✅ Product deleted successfully!')),
      );
    }
  }

  String cleanProductName(String name) {
    return name.replaceFirst(RegExp(r'\s+\d+$'), '');
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 800;

    return AdminGuard(
      child: Scaffold(
        key: _scaffoldKey,
        drawer: isMobile
            ? SideNav(
                selected: 'Show Products',
                onItemSelected: (value) async {
                  await _handleNavigation(value); // Close and Navigate
                },
              )
            : null,
        body: Row(
          children: [
            if (!isMobile)
              Container(
                width: 220,
                color: const Color(0xFF2E7D32),
                child: SideNav(
                  selected: 'Show Products',
                  onItemSelected: _handleNavigation,
                ),
              ),
            Expanded(
              child: Column(
                children: [
                  TopHeader(
                    onMenuPressed: () => _scaffoldKey.currentState?.openDrawer(),
                    onLogoutPressed: _handleLogout,
                  ),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Show Products', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                          const SizedBox(height: 20),
                          Row(
                            children: [
                              Expanded(
                                child: TextField(
                                  decoration: const InputDecoration(
                                    labelText: 'Search by name...',
                                    border: OutlineInputBorder(),
                                  ),
                                  onChanged: (value) => setState(() => _searchQuery = value.toLowerCase()),
                                ),
                              ),
                              const SizedBox(width: 16),
                              DropdownButton<String>(
                                value: _selectedCategory,
                                onChanged: (value) => setState(() {
                                  _selectedCategory = value!;
                                  _currentPage = 0;
                                }),
                                items: categories.map((cat) {
                                  return DropdownMenuItem(value: cat, child: Text(cat));
                                }).toList(),
                              ),
                            ],
                          ),
                          const SizedBox(height: 20),
                          Expanded(
                            child: StreamBuilder<QuerySnapshot>(
                              stream: FirebaseFirestore.instance
                                  .collection('products')
                                  .orderBy('timestamp', descending: true)
                                  .snapshots(),
                              builder: (context, snapshot) {
                                if (snapshot.connectionState == ConnectionState.waiting) {
                                  return const Center(child: CircularProgressIndicator());
                                }

                                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                                  return const Center(child: Text('No products found.'));
                                }

                                final allProducts = snapshot.data!.docs;

                                final filtered = allProducts.where((doc) {
                                  final name = doc['name'].toString().toLowerCase();
                                  final cat = doc['categoryName'].toString();
                                  return name.contains(_searchQuery) &&
                                      (_selectedCategory == 'All' || cat == _selectedCategory);
                                }).toList();

                                final totalPages = (filtered.length / _itemsPerPage).ceil();
                                final start = _currentPage * _itemsPerPage;
                                final end = (_currentPage + 1) * _itemsPerPage;
                                final currentPageProducts = filtered.sublist(
                                  start,
                                  end > filtered.length ? filtered.length : end,
                                );

                                return Column(
                                  children: [
                                    Expanded(
                                      child: ListView.builder(
                                        itemCount: currentPageProducts.length,
                                        itemBuilder: (context, index) {
                                          final product = currentPageProducts[index];
                                          final imageData = product['image'];

                                          Widget imageWidget;
                                          try {
                                            if (imageData.startsWith('http')) {
                                              imageWidget = Image.network(imageData, fit: BoxFit.cover);
                                            } else {
                                              Uint8List bytes = base64Decode(imageData);
                                              imageWidget = Image.memory(bytes, fit: BoxFit.cover);
                                            }
                                          } catch (_) {
                                            imageWidget = const Icon(Icons.broken_image, size: 40);
                                          }

                                          return Card(
                                            margin: const EdgeInsets.symmetric(vertical: 10),
                                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                            elevation: 3,
                                            child: Padding(
                                              padding: const EdgeInsets.all(16),
                                              child: Column(
                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                children: [
                                                  Row(
                                                    children: [
                                                      ClipRRect(
                                                        borderRadius: BorderRadius.circular(8),
                                                        child: SizedBox(
                                                          width: 100,
                                                          height: 100,
                                                          child: imageWidget,
                                                        ),
                                                      ),
                                                      const SizedBox(width: 16),
                                                      Expanded(
                                                        child: Column(
                                                          crossAxisAlignment: CrossAxisAlignment.start,
                                                          children: [
                                                            Text(
                                                              cleanProductName(product['name']),
                                                              style: const TextStyle(
                                                                  fontSize: 16, fontWeight: FontWeight.bold),
                                                            ),
                                                            const SizedBox(height: 8),
                                                            Text('Category: ${product['categoryName']}'),
                                                          ],
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                  const SizedBox(height: 12),
                                                  Row(
                                                    mainAxisAlignment: MainAxisAlignment.end,
                                                    children: [
                                                      ElevatedButton.icon(
                                                        onPressed: () {
                                                          Navigator.push(
                                                            context,
                                                            MaterialPageRoute(
                                                              builder: (context) =>
                                                                  EditProductPage(productId: product.id),
                                                            ),
                                                          );
                                                        },
                                                        icon: const Icon(Icons.edit, color: Colors.white, size: 16),
                                                        label: const Text('Edit', style: TextStyle(color: Colors.white)),
                                                        style: ElevatedButton.styleFrom(
                                                          backgroundColor: Colors.green.shade700,
                                                        ),
                                                      ),
                                                      const SizedBox(width: 10),
                                                      ElevatedButton.icon(
                                                        onPressed: () => _deleteProduct(product.id),
                                                        icon: const Icon(Icons.delete, color: Colors.white, size: 16),
                                                        label: const Text('Delete', style: TextStyle(color: Colors.white)),
                                                        style: ElevatedButton.styleFrom(
                                                          backgroundColor: Colors.red.shade700,
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ],
                                              ),
                                            ),
                                          );
                                        },
                                      ),
                                    ),
                                    const SizedBox(height: 10),
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: List.generate(totalPages, (index) {
                                        return Padding(
                                          padding: const EdgeInsets.symmetric(horizontal: 4),
                                          child: ElevatedButton(
                                            style: ElevatedButton.styleFrom(
                                              backgroundColor: _currentPage == index
                                                  ? Colors.green.shade800
                                                  : Colors.grey.shade300,
                                              foregroundColor: Colors.white,
                                            ),
                                            onPressed: () => setState(() => _currentPage = index),
                                            child: Text('${index + 1}'),
                                          ),
                                        );
                                      }),
                                    ),
                                  ],
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        bottomNavigationBar: BottomNavbar(),
      ),
    );
  }
}
