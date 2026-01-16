// File: user_sustainable_living_page.dart
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../user/top_header.dart';
import '../user/bottom_navbar.dart';
import '../user/side_nav.dart';

class UserSustainableLivingPage extends StatefulWidget {
  const UserSustainableLivingPage({super.key});

  @override
  State<UserSustainableLivingPage> createState() =>
      _UserSustainableLivingPageState();
}

class _UserSustainableLivingPageState extends State<UserSustainableLivingPage>
    with SingleTickerProviderStateMixin {
  final _auth = FirebaseAuth.instance;
  final _fire = FirebaseFirestore.instance;

  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  late TabController _tabController;
  List<Challenge> _weeklyChallenges = [];
  double _carbon = 0, _waste = 0;
  bool _loadingChallenges = true;

  @override
  void initState() {
    super.initState();
    _checkAuthStatus();
    _tabController = TabController(length: 3, vsync: this);
    _loadWeeklyChallenges();
    _loadUserEcoStats();
  }

  void _checkAuthStatus() {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        Navigator.of(context).pushNamedAndRemoveUntil('/login', (route) => false);
      });
    }
  }

  Future<void> _loadWeeklyChallenges() async {
    int weekday = DateTime.now().weekday;
    var qs = await _fire
        .collection('challenges')
        .where('week', isEqualTo: weekday)
        .get();
    setState(() {
      _weeklyChallenges = qs.docs.map((d) => Challenge.fromDoc(d)).toList();
      _loadingChallenges = false;
    });
  }

  Future<void> _loadUserEcoStats() async {
    var uid = _auth.currentUser!.uid;
    var doc = await _fire.collection('users').doc(uid).get();
    var data = doc.data();
    setState(() {
      _carbon = (data?['carbonSaved'] ?? 0).toDouble();
      _waste = (data?['wasteDiverted'] ?? 0).toDouble();
    });
  }

  Stream<QuerySnapshot> _userProgressStream() {
    return _fire
        .collection('users')
        .doc(_auth.currentUser!.uid)
        .collection('progress')
        .snapshots();
  }

  Future<void> _startChallenge(Challenge ch) async {
    var uid = _auth.currentUser!.uid;
    try {
      await _fire
          .collection('users')
          .doc(uid)
          .collection('progress')
          .doc(ch.id)
          .set({
        'status': 'in_progress',
        'startedAt': FieldValue.serverTimestamp()
      });

      if (mounted) {
        _tabController.animateTo(1);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Challenge "${ch.title}" started!')),
        );
      }
    } catch (e) {
      print('Start challenge error: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to start challenge: $e')),
        );
      }
    }
  }

  Future<void> _completeChallenge(Challenge ch) async {
    var uid = _auth.currentUser!.uid;
    await _fire
        .collection('users')
        .doc(uid)
        .collection('progress')
        .doc(ch.id)
        .update({
      'status': 'completed',
      'completedAt': FieldValue.serverTimestamp()
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      drawer: SideNav(
        selected: 'Sustainable Living',
        onItemSelected: (title) {
          Navigator.pop(context);
          Navigator.pushReplacementNamed(context, _getRouteForPage(title));
        },
      ),
      bottomNavigationBar: BottomNavbar(),
      body: SafeArea(
        child: Column(children: [
          TopHeader(
            onMenuPressed: () => _scaffoldKey.currentState?.openDrawer(),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                _buildHero(),
                _sectionTitle('Eco-Progress Dashboard'),
                _buildEcoDashboard(),
                _sectionTitle('Sustainable Recipes'),
                _buildRecipes(),
                _sectionTitle('Energy Conservation Tips'),
                _buildEnergyTips(),
                _sectionTitle('Challenges'),
                TabBar(
                  controller: _tabController,
                  labelColor: Colors.green,
                  unselectedLabelColor: Colors.grey,
                  tabs: const [
                    Tab(text: 'Available'),
                    Tab(text: 'In Progress'),
                    Tab(text: 'Completed'),
                  ],
                ),
                SizedBox(
                  height: 400,
                  child: TabBarView(
                    controller: _tabController,
                    children: [
                      _buildAvailableTab(),
                      _buildInProgressTab(),
                      _buildCompletedTab(),
                    ],
                  ),
                ),
              ]),
            ),
          ),
        ]),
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

  Widget _buildHero() => ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Stack(children: [
          Image.asset('assets/images/sustainable_banner.jpg',
              height: 200, width: double.infinity, fit: BoxFit.cover),
          Container(
            height: 200,
            color: Colors.black.withOpacity(0.4),
            alignment: Alignment.centerLeft,
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: const Text('Welcome Back!',
                style: TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.bold)),
          )
        ]),
      );

  Widget _sectionTitle(String t) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Text(t, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
      );

  Widget _buildEcoDashboard() => Row(children: [
        Expanded(child: _ecoCard('Carbon Saved', 'kg', _carbon / 100)),
        const SizedBox(width: 16),
        Expanded(child: _ecoCard('Waste Diverted', '%', _waste / 100)),
      ]);

  Widget _ecoCard(String label, String suffix, double pct) => Card(
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            LinearProgressIndicator(value: pct.clamp(0.0, 1.0), color: Colors.green.shade700),
            const SizedBox(height: 8),
            Text('${(pct * 100).toStringAsFixed(0)} $suffix',
                style: const TextStyle(fontWeight: FontWeight.w600)),
          ]),
        ),
      );

  Widget _buildRecipes() {
    final recipes = [
      {'title': 'Lentil Shepherd\'s Pie', 'asset': 'assets/images/recipe1.png'},
      {'title': 'Zero-Waste Veggie Broth', 'asset': 'assets/images/recipe2.png'},
      {'title': 'Seasonal Fruit Crumble', 'asset': 'assets/images/recipe3.png'},
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        int crossAxisCount = constraints.maxWidth > 800
            ? 3
            : constraints.maxWidth > 500
                ? 2
                : 1;
        double cardWidth = (constraints.maxWidth - (crossAxisCount - 1) * 16) / crossAxisCount;

        return Wrap(
          spacing: 16,
          runSpacing: 16,
          children: recipes.map((recipe) {
            return SizedBox(
              width: cardWidth,
              child: Card(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                clipBehavior: Clip.antiAlias,
                elevation: 3,
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Image.asset(recipe['asset']!,
                      height: 130, width: double.infinity, fit: BoxFit.cover),
                  Padding(
                    padding: const EdgeInsets.all(10),
                    child: Text(recipe['title']!,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis),
                  ),
                ]),
              ),
            );
          }).toList(),
        );
      },
    );
  }

  Widget _buildEnergyTips() {
    const tips = [
      "Unplug chargers when not in use.",
      "Switch to LED bulbs to save energy.",
      "Use natural sunlight during the day.",
    ];
    return Column(children: tips.map((tip) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(children: [
          const Icon(Icons.lightbulb_outline, color: Colors.green),
          const SizedBox(width: 8),
          Expanded(child: Text(tip)),
        ]),
      );
    }).toList());
  }

  Widget _buildAvailableTab() {
    if (_loadingChallenges) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_weeklyChallenges.isEmpty) {
      return const Center(child: Text('No challenges available for today.'));
    }
    return ListView.builder(
      padding: const EdgeInsets.all(8),
      itemCount: _weeklyChallenges.length,
      itemBuilder: (_, i) {
        final ch = _weeklyChallenges[i];
        return _challengeCard(ch, action: 'Start', onPressed: () => _startChallenge(ch));
      },
    );
  }

  Widget _buildInProgressTab() => StreamBuilder<QuerySnapshot>(
        stream: _userProgressStream(),
        builder: (_, snap) {
          if (!snap.hasData) return const Center(child: CircularProgressIndicator());
          final d = snap.data!.docs.where((e) => e['status'] == 'in_progress').toList();
          if (d.isEmpty) return const Center(child: Text('No in-progress challenges.'));
          return ListView(
              padding: const EdgeInsets.all(8),
              children: d.map((e) {
                final ch = _weeklyChallenges.firstWhere((w) => w.id == e.id,
                    orElse: () => Challenge(id: e.id, title: e.id, description: '', week: 0));
                return _challengeCard(ch, action: 'Complete', onPressed: () => _completeChallenge(ch));
              }).toList());
        },
      );

  Widget _buildCompletedTab() => StreamBuilder<QuerySnapshot>(
        stream: _userProgressStream(),
        builder: (_, snap) {
          if (!snap.hasData) return const Center(child: CircularProgressIndicator());
          final d = snap.data!.docs.where((e) => e['status'] == 'completed').toList();
          if (d.isEmpty) return const Center(child: Text('No completed challenges.'));
          return ListView(
              padding: const EdgeInsets.all(8),
              children: d.map((e) {
                var ch = _weeklyChallenges.firstWhere((w) => w.id == e.id,
                    orElse: () => Challenge(id: e.id, title: e.id, description: '', week: 0));
                return _challengeCard(ch, action: null);
              }).toList());
        },
      );

  Widget _challengeCard(Challenge c, {required String? action, VoidCallback? onPressed}) {
    return GestureDetector(
      onTap: () => _showChallengeDetails(c),
      child: Card(
        margin: const EdgeInsets.symmetric(vertical: 8),
        child: ListTile(
          title: Text(c.title),
          subtitle: Text(c.description),
          trailing: action == null
              ? const Icon(Icons.check, color: Colors.green)
              : ElevatedButton(
                  onPressed: onPressed,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    foregroundColor: Colors.white, // ✅ White text
                  ),
                  child: Text(action),
                ),
        ),
      ),
    );
  }

  void _showChallengeDetails(Challenge ch) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(ch.title, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              Text(ch.description),
              const SizedBox(height: 20),
              Text('This challenge is for week ${ch.week}.',
                  style: const TextStyle(color: Colors.grey)),
            ]),
      ),
    );
  }
}

class Challenge {
  final String id, title, description;
  final int week;

  Challenge({
    required this.id,
    required this.title,
    required this.description,
    required this.week,
  });

  factory Challenge.fromDoc(QueryDocumentSnapshot d) {
    var m = d.data() as Map<String, dynamic>;
    return Challenge(
      id: d.id,
      title: m['title'],
      description: m['description'],
      week: m['week'],
    );
  }
}
