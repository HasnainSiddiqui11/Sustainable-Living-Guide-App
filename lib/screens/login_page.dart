import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'top_header.dart';
import 'side_nav.dart';
import 'bottom_navbar.dart';
import 'signup_page.dart'; // Full-page signup

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final _formKey = GlobalKey<FormState>();

  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  String _selectedPage = 'Login';

  Future<void> _submitLogin() async {
    if (!_formKey.currentState!.validate()) return;

    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();

    // ✅ Hardcoded admin login
    if (email == 'admin' && password == '123456') {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('isLoggedIn', true);
      await prefs.setString('role', 'admin');
      await prefs.setString('adminName', 'Admin');

      if (mounted) {
        Navigator.pushReplacementNamed(context, '/admin_dashboard');
      }
      return;
    }

    // ✅ Firebase login for registered users
    try {
      final userCredential = await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      final uid = userCredential.user?.uid;
      final doc = await FirebaseFirestore.instance.collection('users').doc(uid).get();

      // ✅ If user document doesn't exist (e.g., deleted by admin)
      if (!doc.exists) {
        await FirebaseAuth.instance.signOut(); // logout from auth too
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Your account no longer exists. Please contact admin.')),
        );
        return;
      }

      final role = doc.data()?['role'] ?? 'user';
      final name = doc.data()?['name'] ?? 'User';

      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('isLoggedIn', true);
      await prefs.setString('role', role);
      await prefs.setString('userName', name);

      if (!mounted) return;

      if (role == 'admin') {
        Navigator.pushReplacementNamed(context, '/admin_dashboard');
      } else {
        Navigator.pushReplacementNamed(context, '/uhome');
      }
    } on FirebaseAuthException catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message ?? 'Login failed')),
      );
    }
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
      bottomNavigationBar: BottomNavbar(),
      body: Column(
        children: [
          TopHeader(onMenuPressed: () => _scaffoldKey.currentState?.openDrawer()),
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  _buildBanner(),
                  const SizedBox(height: 40),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 500),
                        child: _buildLoginForm(),
                      ),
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

  Widget _buildBanner() {
    return Stack(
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
          child: const Text(
            'Login',
            style: TextStyle(
              fontSize: 34,
              fontWeight: FontWeight.bold,
              color: Colors.white,
              letterSpacing: 1.2,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildLoginForm() {
    return Form(
      key: _formKey,
      child: Column(
        children: [
          _inputField('Email', _emailController, TextInputType.emailAddress),
          const SizedBox(height: 20),
          _inputField(
            'Password',
            _passwordController,
            TextInputType.visiblePassword,
            obscureText: true,
          ),
          const SizedBox(height: 30),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _submitLogin,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green.shade600,
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
              child: const Text('LOGIN', style: TextStyle(color: Colors.white)),
            ),
          ),
          TextButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const SignupPage()),
              );
            },
            child: const Text(
              "Don't have an account? Sign Up",
              style: TextStyle(color: Colors.green),
            ),
          ),
        ],
      ),
    );
  }

  Widget _inputField(String label, TextEditingController controller, TextInputType type,
      {bool obscureText = false}) {
    return TextFormField(
      controller: controller,
      keyboardType: type,
      obscureText: obscureText,
      validator: (value) => value!.isEmpty ? 'Enter $label' : null,
      decoration: InputDecoration(
        labelText: label,
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
    );
  }

  String _getRouteForPage(String title) {
    switch (title) {
      case 'Home':
        return '/';
      case 'Contact Us':
        return '/contact_us';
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
      case 'Login':
        return '/login';
      default:
        return '/';
    }
  }
}