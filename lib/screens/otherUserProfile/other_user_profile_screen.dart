import 'package:flutter/material.dart';
import 'package:sabitoo/Widgets/my_cards.dart';
import 'package:sabitoo/Widgets/custom_app_bar.dart';
import 'package:sabitoo/screens/home/widgets/post_content.dart';
import 'package:sabitoo/core/constants/app_colors.dart';
import 'package:provider/provider.dart';
import 'package:sabitoo/providers/post_provider.dart';
import 'package:sabitoo/models/post.dart';
import 'package:sabitoo/screens/otherUserProfile/user_posts_screen.dart';
import 'package:sabitoo/providers/follow_provider.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../Widgets/tags.dart';
import '../home/widgets/post_share_dialog.dart';
import '../../providers/other_user_profile_provider.dart';

class OtherUserProfileScreen extends StatefulWidget {
  final String userName;
  final String userRole;
  final String userSchool;
  final String userId;

  const OtherUserProfileScreen({
    super.key,
    required this.userName,
    required this.userRole,
    required this.userSchool,
    required this.userId,
  });

  @override
  State<OtherUserProfileScreen> createState() => _OtherUserProfileScreenState();
}

class _OtherUserProfileScreenState extends State<OtherUserProfileScreen> {
  List<Post> _userPosts = [];
  bool _isLoadingPosts = true;
  bool _isFollowing = false;
  int _followerCount = 0;
  int _followingCount = 0;

  @override
  void initState() {
    super.initState();
    _fetchUserPosts();
    _loadFollowData();
  }

  Future<void> _loadFollowData() async {
    final followProvider = context.read<FollowProvider>();

    // Load initial follow status
    final isFollowing = await followProvider.isFollowing(widget.userId);

    // Load follower and following counts for the profile user (not current user)
    final followerCount = await followProvider.getFollowerCount(widget.userId);
    final followingCount = await followProvider.getFollowingCount(
      widget.userId,
    );

    setState(() {
      _isFollowing = isFollowing;
      _followerCount = followerCount;
      _followingCount = followingCount;
    });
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

  Future<void> _toggleFollow() async {
    final followProvider = context.read<FollowProvider>();
    final currentUser = FirebaseAuth.instance.currentUser;

    if (currentUser == null) {
      // Handle unauthenticated user
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('You need to be logged in to follow users'),
        ),
      );
      return;
    }

    if (currentUser.uid == widget.userId) {
      // Prevent users from following themselves
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('You cannot follow yourself')),
      );
      return;
    }

    try {
      if (_isFollowing) {
        await followProvider.unfollowUser(widget.userId);
      } else {
        await followProvider.followUser(widget.userId);
      }

      // Refresh the follow data
      await _loadFollowData();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Failed to ${_isFollowing ? 'unfollow' : 'follow'} user: $e',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) =>
          OtherUserProfileProvider()..loadUserTags(widget.userId),
      child: Scaffold(
        appBar: CustomAppBar(title: 'User Profile'),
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
                    Column(
                      children: [
                        Material(
                          color: AppColors.subjectChipBg,
                          borderRadius: BorderRadius.circular(50),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 1,
                            ),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(50),
                              border: Border.all(
                                color: AppColors.subjectChipBorder,
                                width: 1,
                              ),
                            ),
                            child: Text(
                              widget.userRole,
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                color: Colors.grey,
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(height: 4),
                        Text(
                          widget.userSchool,
                          style: const TextStyle(
                            fontSize: 14,
                            color: Colors.grey,
                          ),
                        ),
                      ],
                    ),

                    // Show followers and following instead of member since date
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        _UserInfoItem(
                          value: _followerCount.toString(),
                          label: 'Followers',
                        ),
                        _UserInfoItem(
                          value: _followingCount.toString(),
                          label: 'Following',
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        ElevatedButton.icon(
                          onPressed: _toggleFollow,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: _isFollowing
                                ? Colors.grey
                                : AppColors.primaryBlue,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20),
                            ),
                          ),
                          icon: Icon(
                            _isFollowing
                                ? Icons.person_remove_outlined
                                : Icons.person_add_alt_outlined,
                            color: Colors.white,
                          ),
                          label: Text(
                            _isFollowing ? 'Unfollow' : 'Follow',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 14,
                            ),
                          ),
                        ),
                        ElevatedButton.icon(
                          onPressed: () {
                            // TODO: Implement message functionality
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.white,
                            side: const BorderSide(
                              color: AppColors.primaryBlue,
                            ),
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

              // Role based Card with dynamic tags
              Consumer<OtherUserProfileProvider>(
                builder: (context, otherUserProfileProvider, child) {
                  if (otherUserProfileProvider.isLoading) {
                    return MyCards.styledCard(
                      child: const Center(child: CircularProgressIndicator()),
                    );
                  }

                  if (otherUserProfileProvider.error != null) {
                    return MyCards.styledCard(
                      child: Center(
                        child: Text(
                          'Error loading tags: ${otherUserProfileProvider.error}',
                          style: const TextStyle(
                            fontSize: 16,
                            color: Colors.red,
                          ),
                        ),
                      ),
                    );
                  }

                  return _buildTagsSection(otherUserProfileProvider);
                },
              ),

              const SizedBox(height: 16),

              // Recent Posts Card - All posts in a single styled card
              MyCards.styledCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Recent Posts',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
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
                              authorRole: post.authorRole,
                              authorSchool: post.authorSchool,
                              subjectChip: post.subject,
                              content: post.content,
                              timestamp: _formatTimestamp(post.createdAt),
                              postId: post.id,
                              authorId: post.authorId,
                              upvotes: context.watch<PostProvider>().upvotesFor(
                                post.id,
                              ),
                              downvotes: context
                                  .watch<PostProvider>()
                                  .downvotesFor(post.id),
                              comments:
                                  0, // We'll let the widget fetch the actual comment count
                              onShare: () async {
                                // Fetch and show real user contacts
                                final selected = await PostShareDialog.show(
                                  context,
                                );
                                // TODO: handle sending the post to selected contacts
                              },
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
                      if (_userPosts.length > 2)
                        Center(
                          child: OutlinedButton(
                            onPressed: () {
                              // Navigate to full posts listing page
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => OtherUserPostsScreen(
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
      ),
    );
  }

  Widget _buildTagsSection(OtherUserProfileProvider provider) {
    switch (widget.userRole) {
      case 'Student':
        final hasGoodSubjects = provider.studentGoodSubjects.isNotEmpty;
        final hasHelpSubjects = provider.studentHelpSubjects.isNotEmpty;

        // If no tags at all, show empty state
        if (!hasGoodSubjects && !hasHelpSubjects) {
          return MyCards.styledCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Academic Information',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 16),
                const Center(
                  child: Text(
                    'No academic information available',
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.grey,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ),
              ],
            ),
          );
        }

        return MyCards.styledCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Academic Information',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              if (hasGoodSubjects) ...[
                const Text(
                  'Good at Subjects:',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
                ),
                const SizedBox(height: 8),
                buildTags(
                  provider.studentGoodSubjects,
                  const Color(0XFF008D34),
                  const Color(0XFF008D34),
                ),
                if (hasHelpSubjects) const SizedBox(height: 16),
              ],
              if (hasHelpSubjects) ...[
                const Text(
                  'Need Help in Subjects:',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
                ),
                const SizedBox(height: 8),
                buildTags(
                  provider.studentHelpSubjects,
                  const Color(0XFF9A3412),
                  const Color(0XFF9A3412),
                ),
              ],
            ],
          ),
        );

      case 'Teacher':
        if (provider.teacherSubjects.isEmpty) {
          return MyCards.styledCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Subjects Teaching',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 16),
                const Center(
                  child: Text(
                    'No subjects teaching information available',
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.grey,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ),
              ],
            ),
          );
        }

        return MyCards.styledCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Subjects Teaching',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),
              const SizedBox(height: 16),
              buildTags(
                provider.teacherSubjects,
                const Color(0XFF008D34),
                const Color(0XFF008D34),
              ),
            ],
          ),
        );

      case 'PTA':
        if (provider.ptaActivities.isEmpty) {
          return MyCards.styledCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'PTA Activities',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 16),
                const Center(
                  child: Text(
                    'No PTA activities information available',
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.grey,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ),
              ],
            ),
          );
        }

        return MyCards.styledCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'PTA Activities',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              buildTags(
                provider.ptaActivities,
                const Color(0XFF008D34),
                const Color(0XFF008D34),
              ),
            ],
          ),
        );

      default:
        return const SizedBox.shrink();
    }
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
