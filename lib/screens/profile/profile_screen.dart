import 'package:flutter/material.dart';
import 'package:sabitoo/Widgets/my_cards.dart';
import 'package:sabitoo/screens/market_place/widgets/mp_custom_app_bar.dart';
import 'package:sabitoo/screens/profile/user_posts_screen.dart';
import 'package:sabitoo/screens/home/widgets/post_content.dart';
import 'package:sabitoo/core/constants/app_colors.dart';
import 'package:provider/provider.dart';
import 'package:sabitoo/providers/post_provider.dart';
import 'package:sabitoo/models/post.dart';

class OtherUserProfileScreen extends StatefulWidget {
  final String userName;
  final String userRole;
  final String userSchool;
  final String userId;
  final int followerCount;
  final int followingCount;
  final int postCount;
  final int commentCount;

  const OtherUserProfileScreen({
    super.key,
    required this.userName,
    required this.userRole,
    required this.userSchool,
    required this.userId,
    required this.followerCount,
    required this.followingCount,
    required this.postCount,
    required this.commentCount,
  });

  @override
  State<OtherUserProfileScreen> createState() => _OtherUserProfileScreenState();
}

class _OtherUserProfileScreenState extends State<OtherUserProfileScreen> {
  List<Post> _userPosts = [];
  bool _isLoadingPosts = true;

  @override
  void initState() {
    super.initState();
    _fetchUserPosts();
  }

  Future<void> _fetchUserPosts() async {
    try {
      final postProvider = context.read<PostProvider>();
      final posts = await postProvider.fetchPostsByUser(widget.userId);
      setState(() {
        _userPosts = posts;
        _isLoadingPosts = false;
      });
    } catch (e) {
      setState(() {
        _isLoadingPosts = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: MpCustomAppBar(title: 'User Profile'),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // User Info Card
            MyCards.styledCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const CircleAvatar(
                    radius: 40,
                    backgroundColor: Color(0xFF4D63F5),
                    child: Icon(Icons.person, color: Colors.white, size: 40),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    widget.userName,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    widget.userRole,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Colors.grey,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    widget.userSchool,
                    style: const TextStyle(fontSize: 14, color: Colors.grey),
                  ),

                  // Show followers and following instead of member since date
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _UserInfoItem(
                        value: widget.followerCount.toString(),
                        label: 'Followers',
                      ),
                      _UserInfoItem(
                        value: widget.followingCount.toString(),
                        label: 'Following',
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      ElevatedButton.icon(
                        onPressed: () {
                          // TODO: Implement follow functionality
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primaryBlue,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                          ),
                        ),
                        icon: const Icon(
                          Icons.person_add_alt_outlined,
                          color: Colors.white,
                        ),
                        label: const Text(
                          'Follow',
                          style: TextStyle(color: Colors.white, fontSize: 14),
                        ),
                      ),
                      ElevatedButton.icon(
                        onPressed: () {
                          // TODO: Implement message functionality
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white,
                          side: const BorderSide(color: AppColors.primaryBlue),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                          ),
                        ),
                        icon: const Icon(
                          Icons.chat_bubble_outline,
                          color: AppColors.primaryBlue,
                        ),
                        label: const Text(
                          'Message',
                          style: TextStyle(
                            color: AppColors.primaryBlue,
                            fontSize: 14,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // Role base Card
            if (widget.userRole == 'Student')
              MyCards.styledCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Academic Information',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _StatItem(
                          value: widget.postCount.toString(),
                          label: 'Posts',
                        ),
                        _StatItem(
                          value: widget.commentCount.toString(),
                          label: 'Comments',
                        ),
                      ],
                    ),
                  ],
                ),
              ),

            if (widget.userRole == 'Teacher')
              MyCards.styledCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Academic Information',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _StatItem(
                          value: widget.postCount.toString(),
                          label: 'Posts',
                        ),
                        _StatItem(
                          value: widget.commentCount.toString(),
                          label: 'Comments',
                        ),
                      ],
                    ),
                  ],
                ),
              ),

            if (widget.userRole == 'PTA')
              MyCards.styledCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Academic Information',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _StatItem(
                          value: widget.postCount.toString(),
                          label: 'Posts',
                        ),
                        _StatItem(
                          value: widget.commentCount.toString(),
                          label: 'Comments',
                        ),
                      ],
                    ),
                  ],
                ),
              ),

            const SizedBox(height: 16),

            // Recent Posts Card - All posts in a single styled card
            MyCards.styledCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Recent Posts',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  if (_isLoadingPosts)
                    const Center(child: CircularProgressIndicator())
                  else if (_userPosts.isEmpty)
                    const Center(
                      child: Text(
                        'No posts yet',
                        style: TextStyle(fontSize: 16, color: Colors.grey),
                      ),
                    )
                  else ...[
                    // Display actual posts from Firebase
                    ..._userPosts.take(2).map((post) {
                      return Column(
                        children: [
                          PostContent(
                            authorName: post.authorName ?? widget.userName,
                            subjectChip: post.subject,
                            content: post.content,
                            timestamp: _formatTimestamp(post.createdAt),
                            postId: post.id,
                            authorId: post.authorId,
                            showProfileElements:
                                false, // Hide profile elements for profile screen
                          ),
                          if (post != _userPosts.take(2).last) ...[
                            const SizedBox(height: 12),
                            const Divider(
                              height: 1,
                              color: AppColors.borderGray,
                            ),
                            const SizedBox(height: 12),
                          ],
                        ],
                      );
                    }).toList(),
                    const SizedBox(height: 16),
                    // Show "View All Posts" button if user has more than 2 posts
                    if (widget.postCount > 2)
                      Center(
                        child: OutlinedButton(
                          onPressed: () {
                            // Navigate to full posts listing page
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => UserPostsScreen(
                                  userName: widget.userName,
                                  posts: _userPosts, // Pass actual posts
                                ),
                              ),
                            );
                          },
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(
                              color: AppColors.primaryBlue,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20),
                            ),
                          ),
                          child: const Text(
                            'View All Posts',
                            style: TextStyle(
                              color: AppColors.primaryBlue,
                              fontSize: 14,
                            ),
                          ),
                        ),
                      ),
                  ],
                ],
              ),
            ),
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

class _UserInfoItem extends StatelessWidget {
  final String value;
  final String label;

  const _UserInfoItem({required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 4),
        Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
      ],
    );
  }
}

class _StatItem extends StatelessWidget {
  final String value;
  final String label;

  const _StatItem({required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 4),
        Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
      ],
    );
  }
}
