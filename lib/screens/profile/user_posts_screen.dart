import 'package:flutter/material.dart';
import 'package:sabitoo/Widgets/my_cards.dart';
import 'package:sabitoo/screens/market_place/widgets/mp_custom_app_bar.dart';
import 'package:sabitoo/screens/home/widgets/post_content.dart';
import 'package:sabitoo/models/post.dart';
import 'package:sabitoo/core/constants/app_colors.dart';

class UserPostsScreen extends StatelessWidget {
  final String userName;
  final List<Post> posts;

  const UserPostsScreen({
    super.key,
    required this.userName,
    required this.posts,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: MpCustomAppBar(title: '$userName\'s Posts'),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'All Posts by $userName',
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            if (posts.isEmpty)
              MyCards.styledCard(
                child: const Center(
                  child: Text(
                    'No posts yet',
                    style: TextStyle(fontSize: 16, color: Colors.grey),
                  ),
                ),
              )
            else
              ...posts.map((post) {
                return Column(
                  children: [
                    MyCards.styledCard(
                      child: Padding(
                        padding: const EdgeInsets.all(12.0),
                        child: PostContent(
                          authorName: post.authorName ?? userName,
                          authorSubtitle: post.authorRole,
                          subjectChip: post.subject,
                          content: post.content,
                          postId: post.id,
                          authorId: post.authorId,
                          timestamp: _formatTimestamp(post.createdAt),
                          showProfileElements:
                              true, // Show profile elements in the full posts screen
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],
                );
              }).toList(),
          ],
        ),
      ),
    );
  }

  String _formatTimestamp(int? timestamp) {
    if (timestamp == null) return 'Unknown time';

    final now = DateTime.now();
    final postTime = DateTime.fromMillisecondsSinceEpoch(timestamp);
    final difference = now.difference(postTime);

    if (difference.inMinutes < 1) {
      return 'Just now';
    } else if (difference.inHours < 1) {
      return '${difference.inMinutes} minutes ago';
    } else if (difference.inDays < 1) {
      return '${difference.inHours} hours ago';
    } else if (difference.inDays < 7) {
      return '${difference.inDays} days ago';
    } else {
      return '${(difference.inDays / 7).floor()} weeks ago';
    }
  }
}
