import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../user/top_header.dart';
import '../user/bottom_navbar.dart';
import '../user/side_nav.dart';

class UContactUsPage extends StatefulWidget {
  const UContactUsPage({super.key});

  @override
  State<UContactUsPage> createState() => _UContactUsPageState();
}

class _UContactUsPageState extends State<UContactUsPage> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _subjectController = TextEditingController();
  final _messageController = TextEditingController();

  String _selectedPage = 'Contact Us';
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _checkUserAuth(); // ✅ check logout
    _loadUserData();
  }

  void _checkUserAuth() {
    FirebaseAuth.instance.authStateChanges().listen((User? user) {
      if (user == null) {
        Navigator.of(context).pushNamedAndRemoveUntil('/login', (route) => false);
      }
    });
  }

  Future<void> _loadUserData() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      _emailController.text = user.email ?? '';

      final userDoc = await FirebaseFirestore.instance.collection('users').doc(user.uid).get();
      if (userDoc.exists && userDoc.data()!.containsKey('name')) {
        _nameController.text = userDoc['name'];
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isMobile = MediaQuery.of(context).size.width < 800;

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
                children: [
                  Stack(
                    alignment: Alignment.center,
                    children: [
                      Image.asset(
                        'assets/images/contact_header.jpg',
                        width: double.infinity,
                        height: 220,
                        fit: BoxFit.cover,
                      ),
                      Container(
                        height: 220,
                        color: Colors.black.withOpacity(0.5),
                        alignment: Alignment.center,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: const [
                            Text(
                              'Contact Us',
                              style: TextStyle(
                                fontSize: 34,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                                letterSpacing: 1.2,
                              ),
                            ),
                            SizedBox(height: 8),
                            Text(
                              'Aenean eu leo quam. Pellentesque ornare sem.',
                              style: TextStyle(
                                fontSize: 18,
                                color: Colors.white70,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 40),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
                    child: isMobile
                        ? Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildLeftInfo(),
                              const SizedBox(height: 30),
                              _buildForm(),
                            ],
                          )
                        : Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(child: _buildLeftInfo()),
                              const SizedBox(width: 40),
                              Expanded(child: _buildForm()),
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

  Widget _buildLeftInfo() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _greenHeading('Before Contacting Us'),
        const SizedBox(height: 10),
        const Text(
          'Lorem ipsum dolor sit amet, consectetur adipiscing elit. '
          'Sed euismod imperdiet libero. Etiam ac mauris eu sapien tristique sodales.',
          style: TextStyle(fontSize: 15, height: 1.5),
        ),
        const SizedBox(height: 30),
        _greenHeading('Contact Information'),
        const SizedBox(height: 12),
        _infoRow(Icons.location_on, '184 Main Collins Street West Victoria 8007 Australia'),
        const SizedBox(height: 10),
        _infoRow(Icons.phone, '1800-222-222'),
        _infoRow(Icons.email, 'contact@greenfinity.com'),
        _infoRow(Icons.access_time, 'Everyday 9:00–17:00'),
        const SizedBox(height: 30),
        _greenHeading('Social Media'),
        const SizedBox(height: 12),
        Wrap(
          spacing: 12,
          children: [
            _socialIcon(Icons.facebook),
            _socialIcon(Icons.public),
            _socialIcon(Icons.share),
            _socialIcon(Icons.person),
            _socialIcon(Icons.email),
          ],
        ),
      ],
    );
  }

  Widget _greenHeading(String text) {
    return Text(
      text.toUpperCase(),
      style: TextStyle(
        fontWeight: FontWeight.bold,
        fontSize: 16,
        color: Colors.green.shade700,
        letterSpacing: 1.1,
      ),
    );
  }

  Widget _infoRow(IconData icon, String text) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 20, color: Colors.green.shade700),
        const SizedBox(width: 8),
        Expanded(child: Text(text, style: const TextStyle(fontSize: 15))),
      ],
    );
  }

  Widget _socialIcon(IconData icon) {
    return CircleAvatar(
      backgroundColor: Colors.green.shade100,
      child: Icon(icon, size: 20, color: Colors.green.shade800),
    );
  }

  Widget _buildForm() {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Please fill the form below.',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600)),
          const SizedBox(height: 20),
          _formInput('Your Name', _nameController, readOnly: true),
          const SizedBox(height: 15),
          _formInput('Your Email', _emailController, type: TextInputType.emailAddress, readOnly: true),
          const SizedBox(height: 15),
          _formInput('Subject', _subjectController),
          const SizedBox(height: 15),
          _formInput('Your Message', _messageController, maxLines: 5),
          const SizedBox(height: 25),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _isSubmitting ? null : _handleSubmit,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green.shade600,
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
              child: _isSubmitting
                  ? const CircularProgressIndicator(color: Colors.white)
                  : const Text('SEND', style: TextStyle(fontSize: 16, color: Colors.white)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _formInput(
    String label,
    TextEditingController controller, {
    TextInputType type = TextInputType.text,
    int maxLines = 1,
    bool readOnly = false,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: type,
      maxLines: maxLines,
      readOnly: readOnly,
      validator: (value) => (value == null || value.trim().isEmpty)
          ? 'Please enter $label'
          : null,
      decoration: InputDecoration(
        labelText: label,
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
      ),
    );
  }

  Future<void> _handleSubmit() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isSubmitting = true);
      try {
        await FirebaseFirestore.instance.collection('contact_messages').add({
          'name': _nameController.text.trim(),
          'email': _emailController.text.trim(),
          'subject': _subjectController.text.trim(),
          'message': _messageController.text.trim(),
          'userId': FirebaseAuth.instance.currentUser?.uid,
          'timestamp': FieldValue.serverTimestamp(),
        });

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Your message has been sent!")),
        );

        _subjectController.clear();
        _messageController.clear();
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Error sending message: $e")),
        );
      } finally {
        setState(() => _isSubmitting = false);
      }
    }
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
        return '/usereco_lifestyle';
      case 'Sustainable Living':
        return '/user_sustainable_living_page';
      case 'Forum & Support':
        return '/user_forum';
      case 'Contact Us':
        return '/ucontact';
        case 'Image Gallery':
        return '/user_gallery';
        case 'About Us':
        return '/uabout';
      default:
        return '/uhome';
    }
  }
}
