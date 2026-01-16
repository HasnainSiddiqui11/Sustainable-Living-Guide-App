import 'package:flutter/material.dart';

class LivingChallengesPage extends StatelessWidget {
  const LivingChallengesPage({super.key});

  final List<Map<String, String>> challenges = const [
    {
      "title": "Plastic-Free Week",
      "description": "Avoid using single-use plastics for a whole week."
    },
    {
      "title": "Zero-Waste Challenge",
      "description": "Try to generate no waste for 3 days."
    },
    {
      "title": "Car-Free Day",
      "description": "Use public transport, cycle or walk instead of using a car."
    },
    {
      "title": "Meatless Monday",
      "description": "Eat only plant-based meals on Mondays."
    },
    {
      "title": "Save Water Challenge",
      "description": "Reduce water use by 20% for the next 5 days."
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Sustainable Living Challenges"),
      ),
      body: ListView.builder(
        itemCount: challenges.length,
        itemBuilder: (context, index) {
          final challenge = challenges[index];
          return Card(
            margin: const EdgeInsets.all(10),
            child: ListTile(
              leading: const Icon(Icons.eco, color: Colors.green),
              title: Text(challenge["title"]!),
              subtitle: Text(challenge["description"]!),
              trailing: const Icon(Icons.arrow_forward_ios),
              onTap: () {
                // You can add detailed challenge page navigation here
              },
            ),
          );
        },
      ),
    );
  }
}
