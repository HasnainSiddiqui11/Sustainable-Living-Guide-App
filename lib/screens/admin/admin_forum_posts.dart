import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../shared/top_header.dart';
import '../shared/side_nav.dart';
import '../shared/bottom_navbar.dart';
import '../middleware/admin_guard.dart';
import 'forum_post_detail.dart';

class AdminForumPostsPage extends StatefulWidget {
  const AdminForumPostsPage({super.key});

  @override
  State<AdminForumPostsPage> createState() => _AdminForumPostsPageState();
}

class _AdminForumPostsPageState extends State<AdminForumPostsPage> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  String adminName = '';

  @override
  void initState() {
    super.initState();
    _loadAdminName();
  }

  Future<void> _loadAdminName() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      adminName = prefs.getString('adminName') ?? 'Admin';
    });
  }

  Future<void> _handleLogout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    if (mounted) {
      Navigator.of(context).pushNamedAndRemoveUntil('/admin_login', (route) => false);
    }
  }

  Future<void> _handleNavigation(String value) async {
    Navigator.pop(context); // Ensure drawer closes
    switch (value) {
      case 'Logout':
        await _handleLogout();
        break;
      case 'Dashboard':
        Navigator.pushNamed(context, '/admin_dashboard');
        break;
      case 'Add Product':
        Navigator.pushNamed(context, '/addproduct');
        break;
      case 'Show Products':
        Navigator.pushNamed(context, '/show_products');
        break;
      case 'Manage Users':
        Navigator.pushNamed(context, '/manage_users');
        break;
      case 'Carbon Tracker':
        Navigator.pushNamed(context, '/admin_carbon_tracker');
        break;
      case 'Waste Tracker':
        Navigator.pushNamed(context, '/admin_waste_tracker');
        break;
      case 'Forum Details':
        Navigator.pushNamed(context, '/admin_forum_posts');
        break;
      case 'Manage Challenges':
        Navigator.pushNamed(context, '/manage_challenges');
        break;
      case 'Contact Detail':
        Navigator.pushNamed(context, '/admincontact');
        break;
    }
  }

  Future<void> _confirmDeletePost(String postId) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirm Delete'),
        content: const Text('Are you sure you want to delete this forum post and all its comments?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel', style: TextStyle(color: Colors.green)),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      final commentsRef = FirebaseFirestore.instance
          .collection('forum_posts')
          .doc(postId)
          .collection('comments');
      final commentSnapshots = await commentsRef.get();
      for (final doc in commentSnapshots.docs) {
        await doc.reference.delete();
      }

      await FirebaseFirestore.instance.collection('forum_posts').doc(postId).delete();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('✅ Post deleted successfully.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 800;

    return AdminGuard(
      child: Scaffold(
        key: _scaffoldKey,
        drawer: isMobile
            ? SideNav(
                selected: 'Forum Posts',
                onItemSelected: _handleNavigation,
              )
            : null,
        body: Row(
          children: [
            if (!isMobile)
              Container(
                width: 220,
                color: const Color(0xFF2E7D32),
                child: SideNav(
                  selected: 'Forum Posts',
                  onItemSelected: _handleNavigation,
                ),
              ),
            Expanded(
              child: Column(
                children: [
                  TopHeader(
                    onMenuPressed: () => _scaffoldKey.currentState?.openDrawer(),
                    onLogoutPressed: _handleLogout,
                  ),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Community Forum Posts',
                            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 16),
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

                                final posts = snapshot.data?.docs ?? [];

                                if (posts.isEmpty) {
                                  return const Center(child: Text('No forum posts found.'));
                                }

                                return ListView.separated(
                                  itemCount: posts.length,
                                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                                  itemBuilder: (context, index) {
                                    final data = posts[index].data() as Map<String, dynamic>;
                                    final postId = posts[index].id;
                                    final userName = data['userName'] ?? 'Anonymous';
                                    final content = data['content'] ?? '';
                                    final timestamp = data['timestamp'] as Timestamp?;
                                    final reactions = data['reactions'] ?? {};
                                    final likeCount = (reactions['like'] ?? []).length;
                                    final loveCount = (reactions['love'] ?? []).length;

                                    return FutureBuilder<QuerySnapshot>(
                                      future: FirebaseFirestore.instance
                                          .collection('forum_posts')
                                          .doc(postId)
                                          .collection('comments')
                                          .get(),
                                      builder: (context, commentSnapshot) {
                                        final commentCount = commentSnapshot.data?.docs.length ?? 0;

                                        return Card(
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(12),
                                          ),
                                          elevation: 2,
                                          child: Padding(
                                            padding: const EdgeInsets.all(16),
                                            child: Column(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                                                Row(
                                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                  children: [
                                                    Text(
                                                      userName,
                                                      style: const TextStyle(
                                                        fontWeight: FontWeight.bold,
                                                        fontSize: 16,
                                                      ),
                                                    ),
                                                    Text(
                                                      _formatTimestamp(timestamp),
                                                      style: const TextStyle(
                                                        fontSize: 12,
                                                        color: Colors.grey,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                                const SizedBox(height: 10),
                                                Text(
                                                  content,
                                                  style: const TextStyle(fontSize: 15),
                                                ),
                                                const SizedBox(height: 10),
                                                Text('👍 $likeCount | ❤️ $loveCount | 💬 $commentCount comment(s)',
                                                    style: const TextStyle(fontSize: 14)),
                                                const SizedBox(height: 10),
                                                Row(
                                                  mainAxisAlignment: MainAxisAlignment.end,
                                                  children: [
                                                    ElevatedButton.icon(
                                                      onPressed: () {
                                                        Navigator.push(
                                                          context,
                                                          MaterialPageRoute(
                                                            builder: (_) => ForumPostDetailPage(postId: postId),
                                                          ),
                                                        );
                                                      },
                                                      icon: const Icon(Icons.visibility, color: Colors.white),
                                                      label: const Text('View', style: TextStyle(color: Colors.white)),
                                                      style: ElevatedButton.styleFrom(
                                                        backgroundColor: Colors.green,
                                                      ),
                                                    ),
                                                    const SizedBox(width: 8),
                                                    ElevatedButton.icon(
                                                      onPressed: () => _confirmDeletePost(postId),
                                                      icon: const Icon(Icons.delete, color: Colors.white),
                                                      label: const Text('Delete', style: TextStyle(color: Colors.white)),
                                                      style: ElevatedButton.styleFrom(
                                                        backgroundColor: Colors.red,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ],
                                            ),
                                          ),
                                        );
                                      },
                                    );
                                  },
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        bottomNavigationBar: const BottomNavbar(),
      ),
    );
  }

  String _formatTimestamp(Timestamp? timestamp) {
    if (timestamp == null) return '';
    final dt = timestamp.toDate();
    return '${dt.year}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')}';
  }
}
