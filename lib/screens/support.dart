import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'top_header.dart';
import 'side_nav.dart';
import 'bottom_navbar.dart';

class CommunityForumPage extends StatefulWidget {
  const CommunityForumPage({super.key});

  @override
  State<CommunityForumPage> createState() => _CommunityForumPageState();
}

class _CommunityForumPageState extends State<CommunityForumPage> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final TextEditingController _postController = TextEditingController();
  String _selectedPage = 'Community Forum';
  final user = FirebaseAuth.instance.currentUser;

  Future<void> _submitPost() async {
    final content = _postController.text.trim();
    if (content.isEmpty) return;

    await FirebaseFirestore.instance.collection('forum_posts').add({
      'content': content,
      'timestamp': Timestamp.now(),
      'uid': user?.uid,
      'userName': user?.displayName ?? user?.email ?? 'Anonymous',
    });

    _postController.clear();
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
          const SizedBox(height: 16),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 20),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                '🌿 Community Forum & Support',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
            ),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            child: Text(
              'Share your eco-friendly experiences, ask questions, or simply support others in the journey towards sustainability.',
              style: TextStyle(fontSize: 14, color: Colors.black87),
            ),
          ),
          const Divider(height: 20, thickness: 1),
          if (user != null)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                children: [
                  TextField(
                    controller: _postController,
                    decoration: InputDecoration(
                      hintText: 'What would you like to share?',
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      filled: true,
                      fillColor: Colors.green.shade50,
                    ),
                    maxLines: null,
                  ),
                  const SizedBox(height: 8),
                  Align(
                    alignment: Alignment.centerRight,
                    child:ElevatedButton.icon(
  onPressed: _submitPost,
  icon: const Icon(Icons.send, color: Colors.white), // ✅ White icon
  label: const Text(
    "Post",
    style: TextStyle(color: Colors.white), // ✅ White text
  ),
  style: ElevatedButton.styleFrom(
    backgroundColor: Colors.green.shade700,
  ),
),

                  ),
                  const SizedBox(height: 12),
                ],
              ),
            )
          else
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.green.shade50,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: Colors.green.shade200),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.lock_outline, color: Colors.green),
                    SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Sign in to share your thoughts and join the conversation!',
                        style: TextStyle(fontWeight: FontWeight.w500),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                '📢 Recent Discussions',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
              ),
            ),
          ),
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('forum_posts')
                  .orderBy('timestamp', descending: true)
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                final docs = snapshot.data?.docs ?? [];
                if (docs.isEmpty) {
                  return const Center(child: Text('No posts yet. Be the first to share!'));
                }

                return ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  itemCount: docs.length,
                  itemBuilder: (context, index) {
                    final doc = docs[index];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      color: Colors.white,
                      elevation: 2,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                        side: BorderSide(color: Colors.green.shade100),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              doc['userName'] ?? 'Anonymous',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 15,
                                color: Colors.green,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              doc['content'],
                              style: const TextStyle(fontSize: 14),
                            ),
                            const SizedBox(height: 6),
                            Align(
                              alignment: Alignment.bottomRight,
                              child: Text(
                                _formatTimestamp(doc['timestamp']),
                                style: const TextStyle(fontSize: 12, color: Colors.grey),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  String _formatTimestamp(Timestamp timestamp) {
    final dt = timestamp.toDate();
    return '${dt.year}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')} '
        '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
  }

  String _getRouteForPage(String title) {
    switch (title) {
      case 'Home':
        return '/';
      case 'Carbon Tracker':
        return '/carbon_tracker_page';
      case 'Waste Tracker':
        return '/waste_tracker_page';
      case 'Eco-Lifestyle':
        return '/eco_lifestyle';
      case 'Sustainable Living':
        return '/sustainable_living_page';
      case 'Waste Tracker':
        return '/waste_tracker';
      case 'Forum & Support':
        return '/support';
      default:
        return '/';
    }
  }
}
