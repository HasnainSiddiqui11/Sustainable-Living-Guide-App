import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../user/top_header.dart';
import '../user/bottom_navbar.dart';
import '../user/side_nav.dart';

class UserCommunityForumPage extends StatefulWidget {
  const UserCommunityForumPage({super.key});

  @override
  State<UserCommunityForumPage> createState() => _UserCommunityForumPageState();
}

class _UserCommunityForumPageState extends State<UserCommunityForumPage> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final TextEditingController _postController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _checkUserAuth();
  }

  void _checkUserAuth() {
    FirebaseAuth.instance.authStateChanges().listen((User? user) {
      if (user == null) {
        Navigator.of(context).pushNamedAndRemoveUntil('/login', (route) => false);
      }
    });
  }

  User? get user => FirebaseAuth.instance.currentUser;

  Future<void> _submitPost() async {
    final content = _postController.text.trim();
    if (content.isEmpty) return;

    await FirebaseFirestore.instance.collection('forum_posts').add({
      'content': content,
      'timestamp': Timestamp.now(),
      'uid': user?.uid,
      'userName': user?.displayName ?? user?.email ?? 'Anonymous',
      'reactions': {},
    });

    _postController.clear();
  }

  Future<void> _submitComment(String postId, String comment) async {
    if (comment.trim().isEmpty || user == null) return;
    await FirebaseFirestore.instance
        .collection('forum_posts')
        .doc(postId)
        .collection('comments')
        .add({
      'comment': comment.trim(),
      'uid': user!.uid,
      'userName': user!.displayName ?? user!.email ?? 'Anonymous',
      'timestamp': Timestamp.now(),
    });
  }

  Future<void> _toggleReaction(String postId, String type, bool hasReacted) async {
    final uid = user?.uid;
    if (uid == null) return;

    final postRef = FirebaseFirestore.instance.collection('forum_posts').doc(postId);
    final field = 'reactions.$type';

    if (hasReacted) {
      await postRef.update({field: FieldValue.arrayRemove([uid])});
    } else {
      await postRef.set({
        'reactions': {
          type: FieldValue.arrayUnion([uid])
        }
      }, SetOptions(merge: true));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      drawer: SideNav(
        selected: 'Forum & Support',
        onItemSelected: (title) {
          Navigator.pop(context);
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
                'Community Forum & Support',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
            ),
          ),
          const SizedBox(height: 12),
          if (user != null)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Card(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                elevation: 4,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      TextField(
                        controller: _postController,
                        decoration: InputDecoration(
                          labelText: 'Share your thoughts with the community...',
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        maxLines: null,
                      ),
                      const SizedBox(height: 10),
                      Align(
                        alignment: Alignment.centerRight,
                        child: ElevatedButton.icon(
                          onPressed: _submitPost,
                          icon: const Icon(Icons.send, color: Colors.white),
                          label: const Text("Post", style: TextStyle(color: Colors.white)),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.green.shade700,
                            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            )
          else
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.red.shade50,
                  border: Border.all(color: Colors.red.shade200),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Text(
                  '🔒 Please sign in to participate in the forum.',
                  style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          const SizedBox(height: 20),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 20),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text('Recent Discussions:',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
            ),
          ),
          const SizedBox(height: 10),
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
                    final data = doc.data() as Map<String, dynamic>;
                    final reactions = data['reactions'] ?? {};
                    final likeList = List<String>.from(reactions['like'] ?? []);
                    final loveList = List<String>.from(reactions['love'] ?? []);
                    final hasLiked = likeList.contains(user?.uid);
                    final hasLoved = loveList.contains(user?.uid);

                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      elevation: 3,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            ListTile(
                              contentPadding: EdgeInsets.zero,
                              title: Text(data['userName'] ?? 'Anonymous',
                                  style: const TextStyle(fontWeight: FontWeight.bold)),
                              subtitle: Padding(
                                padding: const EdgeInsets.only(top: 6),
                                child: Text(data['content'] ?? ''),
                              ),
                              trailing: Text(
                                _formatTimestamp(data['timestamp']),
                                style: const TextStyle(fontSize: 12, color: Colors.grey),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                _reactionButton("👍", likeList.length, hasLiked,
                                    () => _toggleReaction(doc.id, 'like', hasLiked)),
                                const SizedBox(width: 12),
                                _reactionButton("❤️", loveList.length, hasLoved,
                                    () => _toggleReaction(doc.id, 'love', hasLoved)),
                              ],
                            ),
                            const SizedBox(height: 8),
                            if (user != null)
                              CommentInput(postId: doc.id, onComment: _submitComment),
                            CommentList(postId: doc.id),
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

  Widget _reactionButton(String label, int count, bool isActive, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: isActive ? Colors.green.shade100 : Colors.grey.shade200,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          children: [Text(label), const SizedBox(width: 4), Text('$count')],
        ),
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
}

// Comment input widget
class CommentInput extends StatefulWidget {
  final String postId;
  final void Function(String, String) onComment;
  const CommentInput({super.key, required this.postId, required this.onComment});

  @override
  State<CommentInput> createState() => _CommentInputState();
}

class _CommentInputState extends State<CommentInput> {
  final TextEditingController _controller = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _controller,
              decoration: const InputDecoration(
                hintText: 'Write a comment...',
                border: OutlineInputBorder(),
              ),
            ),
          ),
          const SizedBox(width: 8),
          ElevatedButton(
            onPressed: () {
              widget.onComment(widget.postId, _controller.text);
              _controller.clear();
            },
            child: const Text("Comment"),
          ),
        ],
      ),
    );
  }
}

// Comment list widget
class CommentList extends StatelessWidget {
  final String postId;
  const CommentList({super.key, required this.postId});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('forum_posts')
          .doc(postId)
          .collection('comments')
          .orderBy('timestamp', descending: true)
          .snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return const SizedBox();
        }

        return Column(
          children: snapshot.data!.docs.map((doc) {
            final data = doc.data() as Map<String, dynamic>;
            return ListTile(
              contentPadding: const EdgeInsets.only(left: 0, right: 0),
              title: Text(
                data['userName'] ?? 'User',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              subtitle: Text(
                data['comment'] ?? '',
                style: const TextStyle(color: Colors.green),
              ),
              trailing: Text(
                _formatTimestamp(data['timestamp']),
                style: const TextStyle(fontSize: 10, color: Colors.grey),
              ),
            );
          }).toList(),
        );
      },
    );
  }

  String _formatTimestamp(Timestamp timestamp) {
    final dt = timestamp.toDate();
    return '${dt.year}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')} '
        '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
  }
}
