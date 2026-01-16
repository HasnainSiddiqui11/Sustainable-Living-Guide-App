import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ForumPostDetailPage extends StatefulWidget {
  final String postId;

  const ForumPostDetailPage({super.key, required this.postId});

  @override
  State<ForumPostDetailPage> createState() => _ForumPostDetailPageState();
}

class _ForumPostDetailPageState extends State<ForumPostDetailPage> {
  Future<void> _handleLogout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        Navigator.of(context).pushNamedAndRemoveUntil('/admin_login', (route) => false);
      }
    });
  }

  Future<void> _handleNavigation(String choice) async {
    switch (choice) {
      case 'Dashboard':
        Navigator.pushNamed(context, '/admin_dashboard');
        break;
      case 'Forum Posts':
        Navigator.pushNamed(context, '/admin_forum_posts');
        break;
      case 'Logout':
        await _handleLogout();
        break;
      case 'Delete':
        await _deletePost();
        break;
    }
  }

  Future<void> _deletePost() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Delete Post'),
        content: const Text('Are you sure you want to delete this post and all its comments?'),
        actions: [
          TextButton(
            child: const Text('Cancel', style: TextStyle(color: Colors.green)),
            onPressed: () => Navigator.pop(context, false),
          ),
          ElevatedButton(
            child: const Text('Delete'),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(context, true),
          ),
        ],
      ),
    );

    if (confirm == true) {
      final postRef = FirebaseFirestore.instance.collection('forum_posts').doc(widget.postId);

      // Delete comments first
      final commentsSnapshot = await postRef.collection('comments').get();
      for (var doc in commentsSnapshot.docs) {
        await doc.reference.delete();
      }

      // Then delete the post
      await postRef.delete();

      if (mounted) {
        Navigator.pop(context); // Back to list
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('✅ Post deleted successfully!')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final postRef = FirebaseFirestore.instance.collection('forum_posts').doc(widget.postId);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Forum Post Details'),
        backgroundColor: Colors.green.shade700,
        actions: [
          PopupMenuButton<String>(
            onSelected: _handleNavigation,
            itemBuilder: (context) => [
              const PopupMenuItem(value: 'Dashboard', child: Text('Dashboard')),
              const PopupMenuItem(value: 'Forum Posts', child: Text('Forum Posts')),
              const PopupMenuItem(value: 'Delete', child: Text('Delete Post')),
              const PopupMenuItem(value: 'Logout', child: Text('Logout')),
            ],
          ),
        ],
      ),
      body: FutureBuilder<DocumentSnapshot>(
        future: postRef.get(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
          if (!snapshot.data!.exists) return const Center(child: Text('Post not found.'));

          final data = snapshot.data!.data() as Map<String, dynamic>;
          final userName = data['userName'] ?? 'Anonymous';
          final content = data['content'] ?? '';
          final timestamp = (data['timestamp'] as Timestamp?)?.toDate();
          final reactions = data['reactions'] ?? {};
          final likeCount = (reactions['like'] ?? []).length;
          final loveCount = (reactions['love'] ?? []).length;

          return Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Posted by: $userName', style: const TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 10),
                Text(content, style: const TextStyle(fontSize: 16)),
                const SizedBox(height: 10),
                Text('👍 $likeCount  ❤️ $loveCount'),
                const SizedBox(height: 10),
                Text(
                  'Posted on: ${timestamp != null ? _formatTimestamp(timestamp) : "Unknown"}',
                  style: const TextStyle(color: Colors.grey),
                ),
                const Divider(height: 30),
                const Text('Comments', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Expanded(child: _buildCommentsList(postRef)),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildCommentsList(DocumentReference postRef) {
    return StreamBuilder<QuerySnapshot>(
      stream: postRef.collection('comments').orderBy('timestamp', descending: true).snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return const Text('No comments yet.');
        }

        return ListView.builder(
          itemCount: snapshot.data!.docs.length,
          itemBuilder: (context, index) {
            final comment = snapshot.data!.docs[index];
            final data = comment.data() as Map<String, dynamic>;
            final name = data['userName'] ?? 'User';
            final text = data['comment'] ?? '';
            final time = (data['timestamp'] as Timestamp).toDate();

            return ListTile(
              title: Text(name),
              subtitle: Text(text),
              trailing: Text(
                _formatTimestamp(time),
                style: const TextStyle(fontSize: 12, color: Colors.grey),
              ),
            );
          },
        );
      },
    );
  }

  String _formatTimestamp(DateTime dt) {
    return '${dt.year}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')} '
        '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
  }
}
