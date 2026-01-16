import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'top_header.dart';
import 'side_nav.dart';
import 'bottom_navbar.dart';

class WasteTrackerPage extends StatefulWidget {
  const WasteTrackerPage({super.key});

  @override
  State<WasteTrackerPage> createState() => _WasteTrackerPageState();
}

class _WasteTrackerPageState extends State<WasteTrackerPage> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final _formKey = GlobalKey<FormState>();

  final _plasticController = TextEditingController();
  final _foodController = TextEditingController();
  final _paperController = TextEditingController();

  double _totalWaste = 0.0;
  bool _calculated = false;
  String _selectedPage = 'Waste Tracker';

  void _calculateWaste() {
    final plastic = double.tryParse(_plasticController.text) ?? 0;
    final food = double.tryParse(_foodController.text) ?? 0;
    final paper = double.tryParse(_paperController.text) ?? 0;

    setState(() {
      _totalWaste = plastic + food + paper;
      _calculated = true;
    });
  }

  Future<void> _saveWasteHistory() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      Navigator.pushNamed(context, '/login');
      return;
    }

    await FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .collection('waste_history')
        .add({
      'plastic': double.tryParse(_plasticController.text) ?? 0,
      'food': double.tryParse(_foodController.text) ?? 0,
      'paper': double.tryParse(_paperController.text) ?? 0,
      'total': _totalWaste,
      'timestamp': FieldValue.serverTimestamp(),
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Waste history saved successfully!')),
    );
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
                  'Waste Tracker',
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
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Track Your Waste Generation',
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'Input your average daily waste to understand your impact and get tips to reduce it!',
                    style: TextStyle(fontSize: 16),
                  ),
                  const SizedBox(height: 30),
                  Form(
                    key: _formKey,
                    child: Column(
                      children: [
                        _buildInputField(label: '🧴 Plastic Waste (kg)', controller: _plasticController),
                        const SizedBox(height: 15),
                        _buildInputField(label: '🍲 Food Waste (kg)', controller: _foodController),
                        const SizedBox(height: 15),
                        _buildInputField(label: '📄 Paper Waste (kg)', controller: _paperController),
                        const SizedBox(height: 25),
                        ElevatedButton.icon(
                          onPressed: () {
                            if (_formKey.currentState!.validate()) {
                              _calculateWaste();
                            }
                          },
                          icon: const Icon(Icons.delete_sweep),
                          label: const Text('Calculate'),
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
                  ),
                  const SizedBox(height: 30),
                  if (_calculated)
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
                            'Your Total Daily Waste:',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.green.shade900,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            '${_totalWaste.toStringAsFixed(2)} kg/day',
                            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 15),
                          const Text(
                            '♻️ Reduction Tips:\n'
                            '• Reduce plastic packaging.\n'
                            '• Compost organic waste.\n'
                            '• Recycle used paper products.',
                            style: TextStyle(fontSize: 16),
                          ),
                          const SizedBox(height: 15),
                          ElevatedButton.icon(
                            onPressed: _saveWasteHistory,
                            icon: const Icon(Icons.save),
                            label: const Text('Save History'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.green,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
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
