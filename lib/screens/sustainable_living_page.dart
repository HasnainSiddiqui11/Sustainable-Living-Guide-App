import 'package:flutter/material.dart';
import 'top_header.dart';
import 'side_nav.dart';
import 'bottom_navbar.dart';

class SustainableLivingPage extends StatefulWidget {
  const SustainableLivingPage({super.key});

  @override
  State<SustainableLivingPage> createState() => _SustainableLivingPageState();
}

class _SustainableLivingPageState extends State<SustainableLivingPage> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  String _selectedPage = 'Sustainable Living';
  final bool _isLoggedIn = false;

  final List<Recipe> _recipes = [
    Recipe(title: 'Lentil Shepherd\'s Pie', imagePath: 'assets/images/recipe1.png', cookTime: '45 min', difficulty: 'Medium'),
    Recipe(title: 'Zero-Waste Veggie Broth', imagePath: 'assets/images/recipe2.png', cookTime: '1 hr', difficulty: 'Easy'),
    Recipe(title: 'Seasonal Fruit Crumble', imagePath: 'assets/images/recipe3.png', cookTime: '30 min', difficulty: 'Easy'),
  ];

  final List<Challenge> _challenges = [
    Challenge(title: 'Go Plastic-Free', description: 'Avoid all single-use plastics.', duration: '7 Days', difficulty: 'Medium', rewardPoints: '100'),
    Challenge(title: '30-Day Energy Saver', description: 'Reduce electricity usage daily.', duration: '30 Days', difficulty: 'Hard', rewardPoints: '250'),
    Challenge(title: 'Meatless Mondays', description: 'Plant-based meals every Monday.', duration: 'Ongoing', difficulty: 'Easy', rewardPoints: '15 / week'),
  ];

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
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isWideScreen = constraints.maxWidth > 800;

          return Column(
            children: [
              TopHeader(onMenuPressed: () => _scaffoldKey.currentState?.openDrawer()),
              Expanded(
                child: SingleChildScrollView(
                  padding: EdgeInsets.symmetric(horizontal: isWideScreen ? 32 : 16, vertical: 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildHeroBanner(),
                      _sectionWithTitle('Eco Progress', _buildDashboardCards(isWideScreen)),
                      _sectionWithTitle('Sustainable Recipes', _buildSmallRecipeList()),
                      _sectionWithTitle('Energy Tips', _buildEnergyTips()),
                      _sectionWithTitle('Challenges', _isLoggedIn ? _buildChallengesContent() : _buildGuestPrompt('challenges')),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildHeroBanner() {
    return Stack(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: Image.asset('assets/images/sustainable_banner.jpg', height: 200, width: double.infinity, fit: BoxFit.cover),
        ),
        Container(
          height: 200,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            color: Colors.black.withOpacity(0.4),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 24),
          alignment: Alignment.centerLeft,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: const [
              Text('Your Guide to a Greener Lifestyle', style: TextStyle(fontSize: 26, color: Colors.white, fontWeight: FontWeight.bold)),
              SizedBox(height: 8),
              Text('Learn tips, take challenges, and track your eco journey.', style: TextStyle(color: Colors.white70)),
            ],
          ),
        ),
      ],
    );
  }

  Widget _sectionWithTitle(String title, Widget content) {
    return Padding(
      padding: const EdgeInsets.only(top: 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          content,
        ],
      ),
    );
  }

  Widget _buildDashboardCards(bool isWideScreen) {
    final items = [
      {'icon': Icons.eco, 'label': 'Carbon Savings', 'value': '75%', 'progress': 0.75},
      {'icon': Icons.delete_outline, 'label': 'Waste Diverted', 'value': '50%', 'progress': 0.5},
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: items.length,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: isWideScreen ? 2 : 1,
        mainAxisSpacing: 16,
        crossAxisSpacing: 16,
        childAspectRatio: 3.5,
      ),
      itemBuilder: (context, index) {
        final item = items[index];
        return Card(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          elevation: 2,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Icon(item['icon'] as IconData, size: 32, color: Colors.green),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(item['label'] as String, style: const TextStyle(fontWeight: FontWeight.w600)),
                      const SizedBox(height: 4),
                      LinearProgressIndicator(
                        value: item['progress'] as double,
                        backgroundColor: Colors.green.shade100,
                        color: Colors.green,
                        minHeight: 8,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Text(item['value'] as String, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.green)),
              ],
            ),
          ),
        );
      },
    );
  }

  // New smaller recipe list widget
  Widget _buildSmallRecipeList() {
    return Column(
      children: _recipes.map((recipe) {
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          elevation: 2,
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            leading: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.asset(recipe.imagePath, width: 60, height: 60, fit: BoxFit.cover),
            ),
            title: Text(recipe.title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14), maxLines: 1, overflow: TextOverflow.ellipsis),
            subtitle: Row(
              children: [
                const Icon(Icons.access_time, size: 14, color: Colors.green),
                const SizedBox(width: 4),
                Text(recipe.cookTime, style: const TextStyle(fontSize: 12)),
                const SizedBox(width: 12),
                const Icon(Icons.local_fire_department, size: 14, color: Colors.orange),
                const SizedBox(width: 4),
                Text(recipe.difficulty, style: const TextStyle(fontSize: 12)),
              ],
            ),
            onTap: () {
              // Add navigation or action on tap if needed
            },
          ),
        );
      }).toList(),
    );
  }

  Widget _buildEnergyTips() {
    final tips = [
      "Unplug chargers when not in use.",
      "Switch to LED bulbs to save energy.",
      "Use natural sunlight during the day.",
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: tips.map((tip) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          children: [
            const Icon(Icons.lightbulb_outline, size: 20, color: Colors.green),
            const SizedBox(width: 8),
            Expanded(child: Text(tip)),
          ],
        ),
      )).toList(),
    );
  }

  Widget _buildChallengesContent() {
    return Column(
      children: _challenges.map((challenge) {
        return Card(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          elevation: 3,
          margin: EdgeInsets.zero,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(challenge.title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Text(challenge.description),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _buildInfoChip(Icons.timer, challenge.duration),
                    _buildInfoChip(Icons.leaderboard, challenge.difficulty),
                    _buildInfoChip(Icons.star, "${challenge.rewardPoints} pts"),
                  ],
                ),
                const SizedBox(height: 16),
                ElevatedButton.icon(
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Started '${challenge.title}'")));
                  },
                  icon: const Icon(Icons.play_arrow),
                  label: const Text("Start Challenge"),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green.shade600,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildInfoChip(IconData icon, String label) {
    return Row(
      children: [
        Icon(icon, size: 16, color: Colors.grey[700]),
        const SizedBox(width: 4),
        Text(label, style: const TextStyle(fontSize: 13)),
      ],
    );
  }

  Widget _buildGuestPrompt(String feature) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.orange[50],
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            const Icon(Icons.lock_outline, color: Colors.orange),
            const SizedBox(width: 12),
            Expanded(child: Text('Log in to access personalized $feature.')),
          ],
        ),
      ),
    );
  }
}

class Recipe {
  final String title;
  final String imagePath;
  final String cookTime;
  final String difficulty;
  Recipe({required this.title, required this.imagePath, required this.cookTime, required this.difficulty});
}

class Challenge {
  final String title;
  final String description;
  final String duration;
  final String difficulty;
  final String rewardPoints;
  Challenge({required this.title, required this.description, required this.duration, required this.difficulty, required this.rewardPoints});
}
