import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../shared/top_header.dart';
import '../shared/side_nav.dart';
import '../shared/bottom_navbar.dart';
import '../middleware/admin_guard.dart';

class EditProductPage extends StatefulWidget {
  final String productId;
  const EditProductPage({super.key, required this.productId});

  @override
  State<EditProductPage> createState() => _EditProductPageState();
}

class _EditProductPageState extends State<EditProductPage> {
  final _formKey = GlobalKey<FormState>();
  String? _name;
  String? _category;
  String? _description;
  String? _imageData;
  bool _isLoading = true;
  Uint8List? _previewImage;

  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  List<String> categories = [
    'Kitchen',
    'Travel',
    'Energy',
    'Fashion',
    'Cleaning',
    'Gardening',
    'Electronics'
  ];

  @override
  void initState() {
    super.initState();
    _fetchProductData();
  }

  Future<void> _fetchProductData() async {
    final doc = await FirebaseFirestore.instance
        .collection('products')
        .doc(widget.productId)
        .get();
    if (doc.exists) {
      final data = doc.data()!;
      setState(() {
        _name = data['name'];
        _category = data['categoryName'];
        _description = data['description'];
        _imageData = data['image'];
        if (_imageData != null && !_imageData!.startsWith('http')) {
          _previewImage = base64Decode(_imageData!);
        }
        _isLoading = false;
      });
    }
  }

  Future<void> _pickImage() async {
    final pickedFile = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      final bytes = await pickedFile.readAsBytes();
      setState(() {
        _previewImage = bytes;
        _imageData = base64Encode(bytes);
      });
    }
  }

  Future<void> _updateProduct() async {
    if (_formKey.currentState!.validate()) {
      _formKey.currentState!.save();
      await FirebaseFirestore.instance
          .collection('products')
          .doc(widget.productId)
          .update({
        'name': _name,
        'categoryName': _category,
        'description': _description,
        'image': _imageData,
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('✅ Product updated successfully!')),
      );
      Navigator.pop(context);
    }
  }

  Future<void> _handleLogout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        Navigator.of(context).pushNamedAndRemoveUntil('/admin_login', (route) => false);
      }
    });
  }

  Future<void> _handleNavigation(String value) async {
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
      case 'Show Products':
        Navigator.pushNamed(context, '/show_products');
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
                  Navigator.pop(context); // close drawer
                  await _handleNavigation(value);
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
                    child: _isLoading
                        ? const Center(child: CircularProgressIndicator())
                        : SingleChildScrollView(
                            padding: const EdgeInsets.all(24),
                            child: Form(
                              key: _formKey,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'Edit Product',
                                    style: TextStyle(
                                        fontSize: 24,
                                        fontWeight: FontWeight.bold),
                                  ),
                                  const SizedBox(height: 24),
                                  TextFormField(
                                    initialValue: _name,
                                    decoration: const InputDecoration(
                                      labelText: 'Product Name',
                                      border: OutlineInputBorder(),
                                    ),
                                    onSaved: (value) => _name = value!,
                                    validator: (value) =>
                                        value!.isEmpty ? 'Enter product name' : null,
                                  ),
                                  const SizedBox(height: 16),
                                  DropdownButtonFormField<String>(
                                    value: _category,
                                    decoration: const InputDecoration(
                                      labelText: 'Category',
                                      border: OutlineInputBorder(),
                                    ),
                                    items: categories
                                        .map((cat) => DropdownMenuItem(
                                              value: cat,
                                              child: Text(cat),
                                            ))
                                        .toList(),
                                    onChanged: (value) =>
                                        setState(() => _category = value),
                                    validator: (value) =>
                                        value == null ? 'Select a category' : null,
                                  ),
                                  const SizedBox(height: 16),
                                  TextFormField(
                                    initialValue: _description,
                                    maxLines: 4,
                                    decoration: const InputDecoration(
                                      labelText: 'Description',
                                      border: OutlineInputBorder(),
                                      alignLabelWithHint: true,
                                    ),
                                    onSaved: (value) => _description = value!,
                                    validator: (value) => value!.isEmpty
                                        ? 'Enter product description'
                                        : null,
                                  ),
                                  const SizedBox(height: 16),
                                  const Text(
                                    'Product Image',
                                    style: TextStyle(fontWeight: FontWeight.bold),
                                  ),
                                  const SizedBox(height: 8),
                                  Row(
                                    children: [
                                      _previewImage != null
                                          ? Container(
                                              width: 100,
                                              height: 100,
                                              decoration: BoxDecoration(
                                                borderRadius:
                                                    BorderRadius.circular(8),
                                                image: DecorationImage(
                                                  image: MemoryImage(_previewImage!),
                                                  fit: BoxFit.cover,
                                                ),
                                              ),
                                            )
                                          : const Icon(Icons.image,
                                              size: 80, color: Colors.grey),
                                      const SizedBox(width: 16),
                                      ElevatedButton(
                                        onPressed: _pickImage,
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: Colors.green,
                                          foregroundColor: Colors.white,
                                        ),
                                        child: const Text('Change Image'),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 30),
                                  Align(
                                    alignment: Alignment.centerRight,
                                    child: ElevatedButton.icon(
                                      icon: const Icon(Icons.save, color: Colors.white),
                                      label: const Text(
                                        'Save Changes',
                                        style: TextStyle(color: Colors.white),
                                      ),
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: Colors.green.shade800,
                                        foregroundColor: Colors.white,
                                      ),
                                      onPressed: _updateProduct,
                                    ),
                                  ),
                                ],
                              ),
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
