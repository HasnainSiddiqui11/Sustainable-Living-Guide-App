import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../user/top_header.dart';
import '../user/side_nav.dart';
import '../user/bottom_navbar.dart';

class UserWasteTrackerPage extends StatefulWidget {
  const UserWasteTrackerPage({super.key});

  @override
  State<UserWasteTrackerPage> createState() => _UserWasteTrackerPageState();
}

class _UserWasteTrackerPageState extends State<UserWasteTrackerPage> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final _formKey = GlobalKey<FormState>();

  final _plasticController = TextEditingController();
  final _foodController = TextEditingController();
  final _paperController = TextEditingController();

  double _totalWaste = 0.0;
  bool _showSaveButton = false;
  String _selectedPage = 'Waste Tracker';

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

  void _calculateWaste() {
    final plastic = double.tryParse(_plasticController.text) ?? 0;
    final food = double.tryParse(_foodController.text) ?? 0;
    final paper = double.tryParse(_paperController.text) ?? 0;

    setState(() {
      _totalWaste = plastic + food + paper;
      _showSaveButton = true;
    });
  }

  Future<void> _saveToFirestore() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    await FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .collection('waste_history')
        .add({
      'timestamp': FieldValue.serverTimestamp(),
      'plastic': double.tryParse(_plasticController.text) ?? 0,
      'food': double.tryParse(_foodController.text) ?? 0,
      'paper': double.tryParse(_paperController.text) ?? 0,
      'total': _totalWaste,
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('History saved successfully!')),
    );
  }

  Future<void> _deleteEntry(String docId) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Entry'),
        content: const Text('Are you sure you want to delete this entry?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .collection('waste_history')
          .doc(docId)
          .delete();

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Entry deleted')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      key: _scaffoldKey,
      drawer: SideNav(
        selected: _selectedPage,
        onItemSelected: (title) {
          Navigator.pop(context);
          setState(() => _selectedPage = title);

          String getRoute(String title) {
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
              case 'Image Gallery':
                return '/user_gallery';
              case 'Contact Us':
                return '/ucontact';
              default:
                return '/uhome';
            }
          }

          Navigator.pushReplacementNamed(context, getRoute(title));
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
                          'Waste Tracker',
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
                        const Text(
                          'Calculate Your Daily Waste',
                          style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 10),
                        const Text('Enter your waste details to calculate and save your daily impact.'),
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
                                icon: const Icon(Icons.calculate),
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
                        if (_totalWaste > 0)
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
                                    const Text(
                                      'Your Daily Waste Total:',
                                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                                    ),
                                    const SizedBox(height: 8),
                                    Text('${_totalWaste.toStringAsFixed(2)} kg/day',
                                        style: const TextStyle(
                                            fontSize: 24, fontWeight: FontWeight.bold)),
                                    const SizedBox(height: 15),
                                    const Text('♻️ Tips to Reduce:\n'
                                        '• Reduce plastic use.\n'
                                        '• Compost organic waste.\n'
                                        '• Recycle paper properly.'),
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
                        const SizedBox(height: 30),
                        if (user != null)
                          StreamBuilder<QuerySnapshot>(
                            stream: FirebaseFirestore.instance
                                .collection('users')
                                .doc(user.uid)
                                .collection('waste_history')
                                .orderBy('timestamp', descending: true)
                                .snapshots(),
                            builder: (context, snapshot) {
                              if (!snapshot.hasData) return const CircularProgressIndicator();
                              final docs = snapshot.data!.docs;

                              if (docs.isEmpty) return const Text('No saved waste data yet.');

                              return Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    '🕘 Saved Waste History:',
                                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                                  ),
                                  const SizedBox(height: 10),
                                  ...docs.map((doc) {
                                    final data = doc.data() as Map<String, dynamic>;
                                    return Card(
                                      margin: const EdgeInsets.symmetric(vertical: 6),
                                      child: ListTile(
                                        title: Text("Total: ${data['total']} kg"),
                                        subtitle: Text(
                                          "Plastic: ${data['plastic']} • Food: ${data['food']} • Paper: ${data['paper']}",
                                        ),
                                        trailing: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Text(
                                              (data['timestamp'] as Timestamp?)?.toDate().toString().split('.')[0] ??
                                                  'No date',
                                              style: const TextStyle(fontSize: 12),
                                            ),
                                            IconButton(
                                              icon: const Icon(Icons.delete, color: Colors.red),
                                              tooltip: 'Delete Entry',
                                              onPressed: () => _deleteEntry(doc.id),
                                            ),
                                          ],
                                        ),
                                      ),
                                    );
                                  }).toList(),
                                ],
                              );
                            },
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
