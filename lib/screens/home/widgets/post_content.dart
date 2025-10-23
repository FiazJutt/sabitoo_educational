import 'package:firebase_auth/firebase_auth.dart';
import 'package:sabitoo/core/constants/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:sabitoo/screens/home/widgets/comments_bottom_sheet.dart';
import 'package:sabitoo/screens/home/widgets/report_dialog.dart';
import 'package:provider/provider.dart';
import 'package:sabitoo/services/navigation_service.dart';
import 'package:sabitoo/providers/post_provider.dart';
import 'package:sabitoo/providers/follow_provider.dart';
import '../../../services/comment_service.dart';

class PostContent extends StatelessWidget {
  final String authorName;
  final String? authorSubtitle; // school name
  final String? authorRole;
  final String? authorSchool;
  final String subjectChip;
  final String content;
  final String? postId;
  final String? authorId; // Add authorId parameter
  final int? upvotes;
  final int? downvotes;
  final int? comments;
  final String? avatarUrl;
  final VoidCallback? onShare;
  final VoidCallback? onSave;
  final VoidCallback? onFollow;
  final String? timestamp; // For otherUserProfile screen display
  final bool
  showProfileElements; // Whether to show otherUserProfile image, name, and follow button

  const PostContent({
    super.key,
    required this.authorName,
    required this.subjectChip,
    required this.content,
    this.postId,
    this.authorId, // Add authorId parameter
    this.authorSubtitle,
    this.authorRole,
    this.authorSchool,
    this.upvotes,
    this.downvotes,
    this.comments,
    this.avatarUrl,
    this.onShare,
    this.onSave,
    this.onFollow,
    this.timestamp,
    this.showProfileElements =
    true, // Default to showing otherUserProfile elements
  });

  @override
  Widget build(BuildContext context) {
    // Get vote state from provider
    final postProvider = context.watch<PostProvider>();
    final myReaction = postId != null
        ? postProvider.myReactionFor(postId!)
        : null;

    // Determine colors based on vote state and count
    final Color upvoteColor = (myReaction == 'up' && (upvotes ?? 0) > 0)
        ? AppColors.upvoteGreen
        : Colors.black;
    final Color downvoteColor = (myReaction == 'down' && (downvotes ?? 0) > 0)
        ? Colors.red
        : Colors.black;

    // Check if current user is the author of this post
    final currentUser = FirebaseAuth.instance.currentUser;
    final isPostAuthor = currentUser != null && authorId == currentUser.uid;

    return Container(
      // Use the specified container style when not showing otherUserProfile elements (for otherUserProfile screen)
      decoration: showProfileElements
          ? const BoxDecoration()
          : BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.borderGray),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            spreadRadius: 1,
            blurRadius: 5,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      padding: showProfileElements
          ? EdgeInsets.zero
          : const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (showProfileElements) ...[
            // Header row: avatar + name/subtitle + Follow
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                //# Profile image(pending) / Placehlder
                GestureDetector(
                  onTap: authorId != null
                      ? () {
                    // Navigate to user profile when avatar is tapped
                    NavigationService.navigateToOtherUserProfile(
                      context,
                      userId: authorId!,
                      userName: authorName,
                      userRole: authorRole ?? '',
                      userSchool: authorSchool ?? '',
                    );
                  }
                      : null,
                  child: Container(
                    child: CircleAvatar(
                      radius: 18,
                      backgroundColor: Colors.black,
                      child: CircleAvatar(
                        radius: 17,
                        backgroundColor: Colors.white,
                        child: CircleAvatar(
                          radius: 14,
                          backgroundColor: AppColors.primaryBlue,
                          child: const Icon(
                            Icons.person,
                            color: Colors.white,
                            size: 24,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          //# Name
                          Expanded(
                            child: GestureDetector(
                              onTap: authorId != null
                                  ? () {
                                // Navigate to user profile when name is tapped
                                NavigationService.navigateToOtherUserProfile(
                                  context,
                                  userId: authorId!,
                                  userName: authorName,
                                  userRole: authorRole ?? '',
                                  userSchool: authorSchool ?? '',
                                );
                              }
                                  : null,
                              child: Text(
                                authorName,
                                style: const TextStyle(
                                  color: AppColors.textPrimary,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),

                          //# Follow button
                          if (authorId != null &&
                              currentUser != null &&
                              authorId != currentUser.uid)
                            Consumer<FollowProvider>(
                              builder: (context, followProvider, child) {
                                return FutureBuilder<bool>(
                                  future: followProvider.isFollowing(authorId!),
                                  builder: (context, snapshot) {
                                    final isFollowing = snapshot.data ?? false;
                                    return GestureDetector(
                                      onTap: () =>
                                          _toggleFollow(
                                            context,
                                            followProvider,
                                            isFollowing,
                                          ),
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 10,
                                          vertical: 4,
                                        ),
                                        decoration: BoxDecoration(
                                          color: isFollowing
                                              ? Colors.grey
                                              : AppColors.primaryBlue,
                                          borderRadius: BorderRadius.circular(
                                            50,
                                          ),
                                        ),
                                        child: Text(
                                          isFollowing ? 'FOLLOWING' : 'FOLLOW',
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 10,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ),
                                    );
                                  },
                                );
                              },
                            ),
                        ],
                      ),

                      //# Subtitile
                      if (authorSubtitle != null)
                        Text(
                          authorSubtitle!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 10,
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                      const SizedBox(height: 8),

                      //# Subject chip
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
                            subjectChip,
                            style: const TextStyle(
                              color: AppColors.textPrimary,
                              fontSize: 9,
                              fontWeight: FontWeight.w400,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ] else
            ...[
              // Simplified header: Enhanced subject chip + timestamp
              Row(
                children: [
                  // Enhanced subject chip (bigger and more prominent)
                  Material(
                    color: AppColors.subjectChipBg,
                    borderRadius: BorderRadius.circular(50),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(50),
                        border: Border.all(
                          color: AppColors.subjectChipBorder,
                          width: 1,
                        ),
                      ),
                      child: Text(
                        subjectChip,
                        style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                  const Spacer(),
                  // Timestamp
                  if (timestamp != null)
                    Text(
                      timestamp!,
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 12,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 8),
            ],
          if (showProfileElements) const SizedBox(height: 12),
          // Content
          Text(
            content,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 13,
              fontWeight: FontWeight.w400,
            ),
          ),

          const SizedBox(height: 16),

          const Divider(height: 1, color: AppColors.borderGray, thickness: 0.5),

          const SizedBox(height: 8),

          // Bottom actions centered & constrained
          Row(
            children: [
              GestureDetector(
                onTap: postId == null ? null : () => _onUpvoteTap(context),
                child: _iconCount(
                  icon: Icons.arrow_upward,
                  count: upvotes,
                  color: upvoteColor,
                ),
              ),
              const SizedBox(width: 2),
              GestureDetector(
                onTap: postId == null ? null : () => _onDownvoteTap(context),
                child: _iconCount(
                  icon: Icons.arrow_downward,
                  count: downvotes,
                  color: downvoteColor,
                ),
              ),
              const SizedBox(width: 4),
              GestureDetector(
                onTap: () {
                  if ((postId ?? '').isNotEmpty) {
                    CommentsBottomSheet.showForPost(context, postId!);
                  }
                },
                child: FutureBuilder<int>(
                  future: _getTotalCommentCount(context, postId),
                  builder: (context, snapshot) {
                    int commentCount = 0;
                    if (snapshot.hasData) {
                      commentCount = snapshot.data!;
                    } else if (comments != null) {
                      commentCount = comments!;
                    }
                    return _iconCount(
                      icon: Icons.mode_comment_outlined,
                      count: commentCount,
                    );
                  },
                ),
              ),
              const Spacer(),

              GestureDetector(
                onTap: onShare,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 8, vertical: 4),
                  child: const Icon(
                      Icons.ios_share, size: 16, color: Colors.black),
                ),
              ),
              const SizedBox(width: 6),

              if (!isPostAuthor)
                GestureDetector(
                  onTap: () => _showReportDialog(context),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    child: const Icon(
                      Icons.flag_outlined,
                      size: 16,
                      color: Colors.black,
                    ),
                ),
              ),

              if (isPostAuthor && postId != null)
                GestureDetector(
                  onTap: () => _showMoreOptions(context, isPostAuthor),
                  child: const Icon(
                      Icons.more_vert, size: 18, color: Colors.black),
                ),


              // // Show delete button only if user is the post author
              // if (isPostAuthor && postId != null)
              //   IconButton(
              //     icon: const Icon(Icons.delete, color: Colors.red, size: 16),
              //     onPressed: () => _confirmDeletePost(context),
              //   ),
              // GestureDetector(
              //   onTap: onShare,
              //   child: Container(
              //     padding: const EdgeInsets.symmetric(
              //       horizontal: 8,
              //       vertical: 4,
              //     ),
              //     child: Icon(Icons.ios_share, size: 16, color: Colors.black),
              //   ),
              // ),
              // const SizedBox(width: 6),
              // GestureDetector(
              //   onTap: () => _showReportDialog(context),
              //   child: Container(
              //     padding: const EdgeInsets.symmetric(
              //       horizontal: 8,
              //       vertical: 4,
              //     ),
              //     child: Icon(
              //       Icons.flag_outlined,
              //       size: 16,
              //       color: Colors.black,
              //     ),
              //   ),
              // ),
            ],
          ),
        ],
      ),
    );
  }

  // Function to toggle follow status
  void _toggleFollow(BuildContext context,
      FollowProvider followProvider,
      bool isFollowing,) async {
    if (authorId == null) return;

    try {
      if (isFollowing) {
        await followProvider.unfollowUser(authorId!);
      } else {
        await followProvider.followUser(authorId!);
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Failed to ${isFollowing ? 'unfollow' : 'follow'} user: $e',
          ),
        ),
      );
    }
  }

  // Function to confirm and delete post
  void _confirmDeletePost(BuildContext context) {
    if (postId == null) return;

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Delete Post'),
          content: const Text(
            'Are you sure you want to delete this post? This action cannot be undone.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                _deletePost(context);
              },
              child: const Text('Delete', style: TextStyle(color: Colors.red)),
            ),
          ],
        );
      },
    );
  }

  // Function to delete the post
  void _deletePost(BuildContext context) {
    if (postId == null) return;

    final postProvider = context.read<PostProvider>();
    try {
      postProvider.deletePost(postId!);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Post deleted successfully')),
      );
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Failed to delete post: $e')));
    }
  }

  // Function to get total comment count including replies
  Future<int> _getTotalCommentCount(BuildContext context,
      String? postId,) async {
    if (postId == null) return 0;

    int totalCount = 0;

    try {
      // Get main comments
      final commentsSnapshot = await CommentsRepository
          .commentsStream(
        postId,
      )
          .first;
      totalCount += commentsSnapshot.length;

      // For each comment, get its replies and add to count
      for (var comment in commentsSnapshot) {
        final repliesSnapshot = await CommentsRepository
            .repliesStream(
          postId,
          comment.id,
        )
            .first;
        totalCount += repliesSnapshot.length;
      }
    } catch (e) {
      // If there's an error, return 0
      return 0;
    }

    return totalCount;
  }

  Widget _iconCount({
    required IconData icon,
    int? count,
    Color color = Colors.black,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      child: Row(
        children: [
          Icon(icon, size: 18, color: color),
          const SizedBox(width: 2),
          Text(
            (count ?? 0).toString(),
            style: TextStyle(
              color: color,
              fontSize: 10,
              fontWeight: FontWeight.w400,
            ),
          ),
        ],
      ),
    );
  }

  void _onUpvoteTap(BuildContext context) {
    final id = postId;
    if (id == null) return;
    context.read<PostProvider>().toggleUpvote(id);
  }

  void _onDownvoteTap(BuildContext context) {
    final id = postId;
    if (id == null) return;
    context.read<PostProvider>().toggleDownvote(id);
  }

  void _showReportDialog(BuildContext context) {
    if (postId == null) return;

    // Check if current user is the author of this post
    final currentUser = FirebaseAuth.instance.currentUser;
    final isPostAuthor = currentUser != null && authorId == currentUser.uid;

    if (isPostAuthor) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('You cannot report your own post'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    ReportDialog.show(context, postId!, authorName);
  }

// }


  void _showMoreOptions(BuildContext context, bool isPostAuthor) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (_) {
        return SafeArea(
          child: Wrap(
            children: [
              if (isPostAuthor)
                ListTile(
                  leading: const Icon(Icons.delete_outline, color: Colors.red),
                  title: const Text('Delete'),
                  onTap: () {
                    Navigator.pop(context);
                    _confirmDeletePost(context);
                  },
                ),
              ListTile(
                leading: const Icon(Icons.flag_outlined),
                title: const Text('Report'),
                onTap: () {
                  Navigator.pop(context);
                  _showReportDialog(context);
                },
              ),
            ],
          ),
        );
      },
    );
  }
}