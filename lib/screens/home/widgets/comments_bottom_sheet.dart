import 'package:flutter/material.dart';
import 'package:sabitoo/core/constants/app_colors.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../../services/comment_service.dart';
import '../../../services/navigation_service.dart';
import '../../../Widgets/voice_recording_widget.dart';

class CommentsBottomSheet extends StatefulWidget {
  final String postId;

  const CommentsBottomSheet({super.key, required this.postId});

  static Future<void> show(BuildContext context) async {
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(24),
          topRight: Radius.circular(24),
        ),
      ),
      builder: (ctx) => const SizedBox.shrink(),
    );
  }

  static Future<void> showForPost(BuildContext context, String postId) async {
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(24),
          topRight: Radius.circular(24),
        ),
      ),
      builder: (ctx) => CommentsBottomSheet(postId: postId),
    );
  }

  @override
  State<CommentsBottomSheet> createState() => _CommentsBottomSheetState();
}

class _CommentsBottomSheetState extends State<CommentsBottomSheet> {
  late final CommentService _commentService;
  late final VoidCallback _stateListener;

  @override
  void initState() {
    super.initState();
    _commentService = CommentService(widget.postId);
    _stateListener = () => setState(() {});

    // Add listener to text controller to update UI when text changes
    _commentService.textController.addListener(_stateListener);

    // Add listener to update UI when recording state changes
    _commentService.addListener(_stateListener);
  }

  @override
  void dispose() {
    _commentService.textController.removeListener(_stateListener);
    _commentService.removeListener(_stateListener);
    _commentService.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.75,
      minChildSize: 0.4,
      maxChildSize: 0.95,
      expand: false,
      builder: (context, scrollController) {
        return Column(
          children: [
            const SizedBox(height: 8),
            Container(
              width: 60,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.2),
                borderRadius: BorderRadius.circular(100),
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'Comments',
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            const Divider(
              height: 1,
              color: AppColors.borderGray,
              thickness: 0.5,
            ),
            Expanded(
              child: CommentsList(
                postId: widget.postId,
                controller: scrollController,
                onReply: _commentService.setReply,
              ),
            ),
            const Divider(
              height: 1,
              color: AppColors.borderGray,
              thickness: 0.5,
            ),
            Container(
              color: AppColors.primaryBlue,
              child: Padding(
                padding: EdgeInsets.only(
                  left: 12,
                  right: 12,
                  top: 8,
                  bottom: 12 + MediaQuery.of(context).viewInsets.bottom,
                ),
                child: _buildInputSection(),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildInputSection() {
    // Show voice recording UI when recording or has recording
    if (_commentService.isRecording || _commentService.hasRecording) {
      return VoiceRecordingWidget(
        commentService: _commentService,
        onSendVoiceMessage: () => _commentService.sendVoiceMessage(context),
      );
    }

    // Show normal input or reply input
    return _buildNormalInputSection();
  }

  Widget _buildNormalInputSection() {
    return Row(
      children: [
        const CircleAvatar(
          radius: 16,
          backgroundColor: AppColors.primaryBlue,
          child: Icon(Icons.person, size: 18, color: Colors.white),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _commentService.replyToCommentId == null
              ? _buildNormalInput()
              : _buildReplyInput(),
        ),
        const SizedBox(width: 8),
        // Show voice button when text is empty, send button when text is not empty
        _commentService.textController.text.isEmpty
            ? VoiceButton(onTap: _commentService.startRecording)
            : SendButton(onTap: () => _commentService.submitComment(context)),
      ],
    );
  }

  Widget _buildNormalInput() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: const Color(0xFFF3F4F6),
        borderRadius: BorderRadius.circular(50),
      ),
      child: TextField(
        controller: _commentService.textController,
        decoration: const InputDecoration(
          hintText: 'Leave a comment...',
          border: InputBorder.none,
        ),
        minLines: 1,
        maxLines: 4,
      ),
    );
  }

  Widget _buildReplyInput() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(50),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 6),
            color: AppColors.primaryBlue,
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    'Replying to ${_commentService.replyToAuthor ?? ''}',
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                GestureDetector(
                  onTap: () => setState(() {
                    _commentService.clearReply();
                  }),
                  child: const Icon(Icons.close, color: Colors.white, size: 16),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: const BoxDecoration(color: Color(0xFFF3F4F6)),
            child: TextField(
              controller: _commentService.textController,
              decoration: const InputDecoration(
                hintText: 'Write a reply...',
                border: InputBorder.none,
              ),
              minLines: 1,
              maxLines: 4,
            ),
          ),
        ],
      ),
    );
  }
}

class CommentsList extends StatelessWidget {
  final String postId;
  final ScrollController controller;
  final void Function(String commentId, String? authorName) onReply;

  const CommentsList({
    super.key,
    required this.postId,
    required this.controller,
    required this.onReply,
  });

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<CommentViewModel>>(
      stream: CommentsRepository.commentsStream(postId),
      builder: (context, snapshot) {
        final items = snapshot.data ?? const <CommentViewModel>[];

        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (items.isEmpty) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(16.0),
              child: Text('No comments yet'),
            ),
          );
        }

        return ListView.builder(
          controller: controller,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          itemCount: items.length,
          itemBuilder: (context, index) {
            final c = items[index];
            // Check if current user is the author of this comment
            final currentUser = FirebaseAuth.instance.currentUser;
            final isCommentAuthor =
                currentUser != null && c.authorId == currentUser.uid;

            return Padding(
              padding: const EdgeInsets.only(bottom: 16.0),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Row(
                                          children: [
                                            GestureDetector(
                                              onTap: () {
                                                // Navigate to user profile when avatar is tapped
                                                NavigationService.navigateToOtherUserProfile(
                                                  context,
                                                  userId: c.authorId ?? '',
                                                  userName:
                                                      c.authorName ?? 'Unknown',
                                                  userRole: c.authorRole ?? '',
                                                  userSchool:
                                                      c.authorSchool ?? '',
                                                );
                                              },
                                              child: const CircleAvatar(
                                                radius: 12,
                                                backgroundColor:
                                                    AppColors.primaryBlue,
                                                child: Icon(
                                                  Icons.person,
                                                  size: 14,
                                                  color: Colors.white,
                                                ),
                                              ),
                                            ),
                                            const SizedBox(width: 8),
                                            GestureDetector(
                                              onTap: () {
                                                // Navigate to user profile when name is tapped
                                                NavigationService.navigateToOtherUserProfile(
                                                  context,
                                                  userId: c.authorId ?? '',
                                                  userName:
                                                      c.authorName ?? 'Unknown',
                                                  userRole: c.authorRole ?? '',
                                                  userSchool:
                                                      c.authorSchool ?? '',
                                                );
                                              },
                                              child: Text(
                                                c.authorName ?? 'Unknown',
                                                style: const TextStyle(
                                                  fontSize: 12,
                                                  fontWeight: FontWeight.w600,
                                                  color: AppColors.textPrimary,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      // Delete button for comments (only show if user is the author)
                                      if (isCommentAuthor)
                                        IconButton(
                                          icon: const Icon(
                                            Icons.delete,
                                            size: 16,
                                            color: Colors.red,
                                          ),
                                          onPressed: () =>
                                              _confirmDeleteComment(
                                                context,
                                                c.id,
                                              ),
                                        ),
                                    ],
                                  ),
                                  const SizedBox(height: 4),
                                  Padding(
                                    padding: const EdgeInsets.only(left: 16.0),
                                    child: Text(
                                      c.text,
                                      style: const TextStyle(
                                        fontSize: 12,
                                        color: AppColors.textPrimary,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            TextButton(
                              onPressed: () => onReply(c.id, c.authorName),
                              child: const Text(
                                'Reply',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Padding(
                          padding: const EdgeInsets.only(left: 16.0),
                          child: RepliesSection(
                            postId: postId,
                            commentId: c.id,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  // Function to confirm and delete comment
  void _confirmDeleteComment(BuildContext context, String commentId) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Delete Comment'),
          content: const Text(
            'Are you sure you want to delete this comment? This action cannot be undone.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                _deleteComment(context, commentId);
              },
              child: const Text('Delete', style: TextStyle(color: Colors.red)),
            ),
          ],
        );
      },
    );
  }

  // Function to delete the comment
  void _deleteComment(BuildContext context, String commentId) {
    final commentService = CommentService(postId);
    try {
      commentService.deleteComment(commentId);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Comment deleted successfully')),
      );
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Failed to delete comment: $e')));
    }
  }
}

class RepliesSection extends StatefulWidget {
  final String postId;
  final String commentId;

  const RepliesSection({
    super.key,
    required this.postId,
    required this.commentId,
  });

  @override
  State<RepliesSection> createState() => _RepliesSectionState();
}

class _RepliesSectionState extends State<RepliesSection> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<CommentViewModel>>(
      stream: CommentsRepository.repliesStream(widget.postId, widget.commentId),
      builder: (context, snapshot) {
        final items = snapshot.data ?? const <CommentViewModel>[];
        if (items.isEmpty) return const SizedBox.shrink();

        final visible = _expanded ? items : const <CommentViewModel>[];

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(left: 26.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ...visible.map((r) {
                    // Check if current user is the author of this reply
                    final currentUser = FirebaseAuth.instance.currentUser;
                    final isReplyAuthor =
                        currentUser != null && r.authorId == currentUser.uid;

                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10.0),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // const CircleAvatar(
                          //   radius: 10,
                          //   backgroundColor: AppColors.primaryBlue,
                          //   child: Icon(
                          //     Icons.person,
                          //     size: 12,
                          //     color: Colors.white,
                          //   ),
                          // ),
                          // const SizedBox(width: 8),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Row(
                                        children: [
                                          const CircleAvatar(
                                            radius: 10,
                                            backgroundColor:
                                                AppColors.primaryBlue,
                                            child: Icon(
                                              Icons.person,
                                              size: 12,
                                              color: Colors.white,
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                          Text(
                                            r.authorName ?? 'Unknown',
                                            style: const TextStyle(
                                              fontSize: 11,
                                              fontWeight: FontWeight.w600,
                                              color: AppColors.textPrimary,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    // Delete button for replies (only show if user is the author)
                                    if (isReplyAuthor)
                                      IconButton(
                                        icon: const Icon(
                                          Icons.delete,
                                          size: 14,
                                          color: Colors.red,
                                        ),
                                        onPressed: () =>
                                            _confirmDeleteReply(context, r.id),
                                      ),
                                  ],
                                ),
                                const SizedBox(height: 2),
                                Padding(
                                  padding: const EdgeInsets.only(left: 8.0),
                                  child: Text(
                                    r.text,
                                    style: const TextStyle(
                                      fontSize: 11,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
                ],
              ),
            ),
            if (!_expanded && items.isNotEmpty)
              GestureDetector(
                onTap: () => setState(() => _expanded = true),
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 10.0),
                  child: Text(
                    'View ${items.length} replies',
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }

  // Function to confirm and delete reply
  void _confirmDeleteReply(BuildContext context, String replyId) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Delete Reply'),
          content: const Text(
            'Are you sure you want to delete this reply? This action cannot be undone.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                _deleteReply(context, replyId);
              },
              child: const Text('Delete', style: TextStyle(color: Colors.red)),
            ),
          ],
        );
      },
    );
  }

  // Function to delete the reply
  void _deleteReply(BuildContext context, String replyId) {
    final commentService = CommentService(widget.postId);
    try {
      commentService.deleteReply(widget.commentId, replyId);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Reply deleted successfully')),
      );
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Failed to delete reply: $e')));
    }
  }
}

class SendButton extends StatelessWidget {
  final VoidCallback? onTap;

  const SendButton({super.key, this.onTap});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 32,
      height: 32,
      decoration: const BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
      ),
      child: IconButton(
        padding: EdgeInsets.zero,
        onPressed: onTap,
        icon: const Icon(
          Icons.send_rounded,
          size: 18,
          color: AppColors.primaryBlue,
        ),
      ),
    );
  }
}

// New VoiceButton widget
class VoiceButton extends StatelessWidget {
  final VoidCallback? onTap;

  const VoiceButton({super.key, this.onTap});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 32,
      height: 32,
      decoration: const BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
      ),
      child: IconButton(
        padding: EdgeInsets.zero,
        onPressed: onTap,
        icon: const Icon(Icons.mic, size: 18, color: AppColors.primaryBlue),
      ),
    );
  }
}
