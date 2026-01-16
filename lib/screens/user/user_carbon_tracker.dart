import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../user/top_header.dart';
import '../user/bottom_navbar.dart';
import '../user/side_nav.dart';

class UserCarbonTrackerPage extends StatefulWidget {
  const UserCarbonTrackerPage({super.key});

  @override
  State<UserCarbonTrackerPage> createState() => _UserCarbonTrackerPageState();
}

class _UserCarbonTrackerPageState extends State<UserCarbonTrackerPage> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final _formKey = GlobalKey<FormState>();
  final _transportController = TextEditingController();
  final _energyController = TextEditingController();
  final _foodController = TextEditingController();

  double _carbonFootprint = 0.0;
  bool _showSaveButton = false;
  String _selectedPage = 'Carbon Tracker';

  @override
  void initState() {
    super.initState();
    _checkAuthStatus();
  }

  void _checkAuthStatus() {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        Navigator.of(context).pushNamedAndRemoveUntil('/login', (route) => false);
      });
    }
  }

  void _calculateCarbonFootprint() {
    final transport = double.tryParse(_transportController.text) ?? 0;
    final energy = double.tryParse(_energyController.text) ?? 0;
    final food = double.tryParse(_foodController.text) ?? 0;

    setState(() {
      _carbonFootprint = (transport * 0.21) + (energy * 0.5) + (food * 0.3);
      _showSaveButton = true;
    });
  }

  Future<void> _saveToFirestore() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    await FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .collection('carbon_history')
        .add({
      'timestamp': FieldValue.serverTimestamp(),
      'transport': double.tryParse(_transportController.text) ?? 0,
      'energy': double.tryParse(_energyController.text) ?? 0,
      'food': double.tryParse(_foodController.text) ?? 0,
      'total': _carbonFootprint,
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('History saved successfully!')),
    );
  }

  void _handleNavigation(String title) {
    setState(() => _selectedPage = title);
    switch (title) {
      case 'Home':
        Navigator.pushReplacementNamed(context, '/uhome');
        break;
      case 'Carbon Tracker':
        Navigator.pushReplacementNamed(context, '/user_carbon_tracker');
        break;
      case 'Waste Tracker':
        Navigator.pushReplacementNamed(context, '/user_waste_tracker');
        break;
      case 'Eco-Lifestyle':
        Navigator.pushReplacementNamed(context, '/usereco_lifestyle');
        break;
      case 'Sustainable Living':
        Navigator.pushReplacementNamed(context, '/user_sustainable_living_page');
        break;
      case 'Forum & Support':
        Navigator.pushReplacementNamed(context, '/user_forum');
        break;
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
          _handleNavigation(title);
        },
      ),
      bottomNavigationBar: BottomNavbar(),
      body: Column(
        children: [
          TopHeader(onMenuPressed: () => _scaffoldKey.currentState?.openDrawer()),
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Stack(
                    alignment: Alignment.center,
                    children: [
                      Image.asset(
                        'assets/images/eco_banner.jpg',
                        width: double.infinity,
                        height: 200,
                        fit: BoxFit.cover,
                      ),
                      Container(
                        color: Colors.black.withOpacity(0.4),
                        width: double.infinity,
                        height: 200,
                        alignment: Alignment.center,
                        child: const Text(
                          'Carbon Footprint Tracker',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 32,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                  Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Calculate Your Carbon Impact',
                            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 10),
                        const Text(
                            'Enter your daily activity data below to estimate your emissions and track your sustainability.'),
                        const SizedBox(height: 30),
                        Form(
                          key: _formKey,
                          child: Column(
                            children: [
                              _buildInputField(label: '🚗 Transportation (km/day)', controller: _transportController),
                              const SizedBox(height: 15),
                              _buildInputField(label: '⚡ Energy Usage (kWh/day)', controller: _energyController),
                              const SizedBox(height: 15),
                              _buildInputField(label: '🍽️ Food Consumption (meals/day)', controller: _foodController),
                              const SizedBox(height: 25),
                              ElevatedButton.icon(
                                onPressed: () {
                                  if (_formKey.currentState!.validate()) {
                                    _calculateCarbonFootprint();
                                  }
                                },
                                icon: const Icon(Icons.calculate),
                                label: const Text('Calculate'),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.green.shade700,
                                  foregroundColor: Colors.white,
                                  padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 14),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(30),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 30),
                        if (_carbonFootprint > 0)
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                padding: const EdgeInsets.all(20),
                                decoration: BoxDecoration(
                                  color: Colors.green.shade50,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(color: Colors.green.shade300),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text('Your Daily Carbon Emission:',
                                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                                    const SizedBox(height: 8),
                                    Text('${_carbonFootprint.toStringAsFixed(2)} kg CO₂/day',
                                        style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                                    const SizedBox(height: 15),
                                    const Text('🌱 Tips to Reduce:\n'
                                        '• Use public transport or carpool.\n'
                                        '• Unplug electronics when not in use.\n'
                                        '• Eat more plant-based meals.'),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 20),
                              if (_showSaveButton)
                                ElevatedButton.icon(
                                  onPressed: _saveToFirestore,
                                  icon: const Icon(Icons.save),
                                  label: const Text('Save History'),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.green,
                                    foregroundColor: Colors.white,
                                    padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 14),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(30),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        const SizedBox(height: 40),
                        StreamBuilder<QuerySnapshot>(
                          stream: FirebaseFirestore.instance
                              .collection('users')
                              .doc(FirebaseAuth.instance.currentUser!.uid)
                              .collection('carbon_history')
                              .orderBy('timestamp', descending: true)
                              .snapshots(),
                          builder: (context, snapshot) {
                            if (snapshot.connectionState == ConnectionState.waiting) {
                              return const Center(child: CircularProgressIndicator());
                            }
                            if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                              return const Text("No history yet.");
                            }
                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: snapshot.data!.docs.map((doc) {
                                final data = doc.data() as Map<String, dynamic>;
                                final timestamp = (data['timestamp'] as Timestamp?)?.toDate();
                                final formattedDate = timestamp != null
                                    ? '${timestamp.day}/${timestamp.month}/${timestamp.year}'
                                    : 'Unknown Date';
                                return Card(
                                  margin: const EdgeInsets.symmetric(vertical: 8),
                                  child: ListTile(
                                    leading: const Icon(Icons.history, color: Colors.green),
                                    title: Text('Date: $formattedDate'),
                                    subtitle: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text('Transport: ${data['transport']} km'),
                                        Text('Energy: ${data['energy']} kWh'),
                                        Text('Food: ${data['food']} meals'),
                                        Text('Total: ${data['total'].toStringAsFixed(2)} kg CO₂'),
                                      ],
                                    ),
                                    trailing: IconButton(
                                      icon: const Icon(Icons.delete, color: Colors.red),
                                      onPressed: () {
                                        FirebaseFirestore.instance
                                            .collection('users')
                                            .doc(FirebaseAuth.instance.currentUser!.uid)
                                            .collection('carbon_history')
                                            .doc(doc.id)
                                            .delete();
                                      },
                                    ),
                                  ),
                                );
                              }).toList(),
                            );
                          },
                        )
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

  Widget _buildInputField({required String label, required TextEditingController controller}) {
    return TextFormField(
      controller: controller,
      keyboardType: TextInputType.number,
      validator: (value) => value!.isEmpty ? 'Please enter a value' : null,
      decoration: InputDecoration(
        labelText: label,
        filled: true,
        fillColor: Colors.white,
        prefixIcon: const Icon(Icons.edit),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }
}
