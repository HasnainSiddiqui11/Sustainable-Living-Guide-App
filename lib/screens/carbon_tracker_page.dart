import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'top_header.dart';
import 'side_nav.dart';
import 'bottom_navbar.dart';

class CarbonTrackerPage extends StatefulWidget {
  const CarbonTrackerPage({super.key});

  @override
  State<CarbonTrackerPage> createState() => _CarbonTrackerPageState();
}

class _CarbonTrackerPageState extends State<CarbonTrackerPage> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  String _selectedPage = 'Carbon Tracker';

  final _formKey = GlobalKey<FormState>();
  final _transportController = TextEditingController();
  final _energyController = TextEditingController();
  final _foodController = TextEditingController();

  double _carbonFootprint = 0.0;

  void _calculateCarbonFootprint() {
    final transport = double.tryParse(_transportController.text) ?? 0;
    final energy = double.tryParse(_energyController.text) ?? 0;
    final food = double.tryParse(_foodController.text) ?? 0;

    setState(() {
      _carbonFootprint = (transport * 0.21) + (energy * 0.5) + (food * 0.3);
    });
  }

  Future<void> _handleSavePressed() async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      showDialog(
        context: context,
        builder: (_) => AlertDialog(
          title: const Text('Login Required'),
          content: const Text('You need to log in to save your carbon history.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                Navigator.pushNamed(context, '/login');
              },
              child: const Text('Login'),
            ),
          ],
        ),
      );
    } else {
      await FirebaseFirestore.instance.collection('carbon_history').add({
        'userId': user.uid,
        'timestamp': Timestamp.now(),
        'transport': double.tryParse(_transportController.text) ?? 0,
        'energy': double.tryParse(_energyController.text) ?? 0,
        'food': double.tryParse(_foodController.text) ?? 0,
        'totalCarbon': _carbonFootprint,
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('✅ Carbon history saved!')),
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
          }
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
                  // ✅ Banner moved inside scrollable content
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
                            letterSpacing: 1.2,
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
                        const Text(
                          'Calculate Your Carbon Impact',
                          style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 10),
                        const Text(
                          'Enter your daily activity data to estimate your carbon emissions.',
                          style: TextStyle(fontSize: 16),
                        ),
                        const SizedBox(height: 30),

                        Form(
                          key: _formKey,
                          child: Column(
                            children: [
                              _buildInputField(
                                label: '🚗 Transportation (km/day)',
                                controller: _transportController,
                              ),
                              const SizedBox(height: 15),
                              _buildInputField(
                                label: '⚡ Energy Usage (kWh/day)',
                                controller: _energyController,
                              ),
                              const SizedBox(height: 15),
                              _buildInputField(
                                label: '🍽️ Food Consumption (meals/day)',
                                controller: _foodController,
                              ),
                              const SizedBox(height: 25),
                              ElevatedButton.icon(
                                onPressed: () {
                                  if (_formKey.currentState!.validate()) {
                                    _calculateCarbonFootprint();
                                  }
                                },
                                style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.green.shade700,
                                  foregroundColor: Colors.white,
                                  padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 14),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(30),
                                  ),
                                ),
                                icon: const Icon(Icons.eco),
                                label: const Text('Calculate'),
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
                                    Text(
                                      'Your Daily Carbon Emission:',
                                      style: TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.green.shade900,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      '${_carbonFootprint.toStringAsFixed(2)} kg CO₂/day',
                                      style: const TextStyle(
                                        fontSize: 24,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.black,
                                      ),
                                    ),
                                    const SizedBox(height: 15),
                                    const Text(
                                      '🌱 Tips to Reduce:\n'
                                      '• Use public transport or carpool.\n'
                                      '• Unplug electronics when not in use.\n'
                                      '• Eat more plant-based meals.',
                                      style: TextStyle(fontSize: 16),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 20),
                              Center(
                                child: ElevatedButton.icon(
                                  icon: const Icon(Icons.save),
                                  label: const Text('Save History'),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.green,
                                
                                    foregroundColor: Colors.white,
                                    padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 14),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                  ),
                                  onPressed: _handleSavePressed,
                                ),
                              ),
                            ],
                          ),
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

  Widget _buildInputField({
    required String label,
    required TextEditingController controller,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: TextInputType.number,
      validator: (value) => value!.isEmpty ? 'Please enter a value' : null,
      decoration: InputDecoration(
        labelText: label,
        filled: true,
        fillColor: Colors.white,
        prefixIcon: const Icon(Icons.edit),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }
}
