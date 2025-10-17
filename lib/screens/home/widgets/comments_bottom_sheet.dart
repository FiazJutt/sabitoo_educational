import 'package:flutter/material.dart';
import 'package:sabitoo/core/constants/app_colors.dart';
import '../../../services/comment_service.dart';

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
  late final CommentsController _controller;
  bool _isRecording = false;
  bool _isPlaying = false;
  bool _hasRecording = false;
  Duration _recordingDuration = Duration.zero;

  @override
  void initState() {
    super.initState();
    _controller = CommentsController(widget.postId);

    // Add listener to text controller to update UI when text changes
    _controller.textController.addListener(() {
      setState(() {});
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _startRecording() {
    setState(() {
      _isRecording = true;
      _recordingDuration = Duration.zero;
      // Simulate recording timer
      _startTimer();
    });
  }

  void _stopRecording() {
    setState(() {
      _isRecording = false;
      _hasRecording = true;
    });
  }

  void _playRecording() {
    setState(() {
      _isPlaying = !_isPlaying;
    });
  }

  void _sendVoiceMessage() {
    setState(() {
      _hasRecording = false;
      _isPlaying = false;
    });
  }

  void _discardRecording() {
    setState(() {
      _hasRecording = false;
      _isPlaying = false;
      _recordingDuration = Duration.zero;
    });
  }

  void _startTimer() {
    // This is a placeholder for actual timer implementation
    // In a real implementation, you would use a Timer to update the duration
  }

  String _formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    String twoDigitMinutes = twoDigits(duration.inMinutes.remainder(60));
    String twoDigitSeconds = twoDigits(duration.inSeconds.remainder(60));
    return "${twoDigits(duration.inHours)}:$twoDigitMinutes:$twoDigitSeconds";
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
                onReply: _controller.setReply,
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
    if (_isRecording || _hasRecording) {
      return _buildVoiceRecordingUI();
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
          child: _controller.replyToCommentId == null
              ? _buildNormalInput()
              : _buildReplyInput(),
        ),
        const SizedBox(width: 8),
        // Show voice button when text is empty, send button when text is not empty
        _controller.textController.text.isEmpty
            ? VoiceButton(onTap: _startRecording)
            : SendButton(onTap: () => _controller.submitComment(context)),
      ],
    );
  }

  Widget _buildVoiceRecordingUI() {
    return Column(
      children: [
        // Circular container with recording progress and time
        Container(
          height: 30,
          width: 300,

          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.2),
            borderRadius: BorderRadius.circular(30),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              Container(
                width: 80,
                height: 60,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(30),
                    bottomLeft: Radius.circular(30),
                  ),
                ),

                child: Center(
                  child: Text(
                    _formatDuration(_recordingDuration),
                    style: const TextStyle(
                      color: AppColors.primaryBlue,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              // Sound wave visualization
              _SoundWaveVisualization(isRecording: _isRecording),
            ],
          ),
        ),
        const SizedBox(height: 16),
        // Voice control buttons
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            // Delete/Discard button (white icon)
            IconButton(
              padding: EdgeInsets.zero,
              onPressed: _discardRecording,
              icon: const Icon(
                Icons.delete,
                size: 20,
                color: Colors.white, // White icon
              ),
            ),
            const SizedBox(width: 30), // Increased spacing
            // Pause/Resume button (red for pause, green for play)
            IconButton(
              padding: EdgeInsets.zero,
              onPressed: _isRecording ? _stopRecording : _playRecording,
              icon: Icon(
                _isRecording
                    ? Icons.pause
                    : (_isPlaying ? Icons.pause : Icons.play_arrow),
                size: 24,
                color: _isRecording
                    ? Colors
                          .red // Red for pause during recording
                    : (_isPlaying
                          ? Colors.red
                          : Colors.green), // Red for pause, green for play
              ),
            ),
            const SizedBox(width: 30), // Increased spacing
            // Send button (white icon)
            IconButton(
              padding: EdgeInsets.zero,
              onPressed: _hasRecording ? _sendVoiceMessage : null,
              icon: const Icon(
                Icons.send_rounded,
                size: 20,
                color: Colors.white, // White icon
              ),
            ),
          ],
        ),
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
        controller: _controller.textController,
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
                    'Replying to ${_controller.replyToAuthor ?? ''}',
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
                    _controller.clearReply();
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
              controller: _controller.textController,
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

// Sound wave visualization widget
class _SoundWaveVisualization extends StatefulWidget {
  final bool isRecording;

  const _SoundWaveVisualization({required this.isRecording});

  @override
  State<_SoundWaveVisualization> createState() =>
      _SoundWaveVisualizationState();
}

class _SoundWaveVisualizationState extends State<_SoundWaveVisualization>
    with TickerProviderStateMixin {
  late AnimationController _animationController;
  List<double> _barHeights = List.generate(30, (index) => 0.3);

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    )..repeat();

    // Update bar heights periodically when recording
    if (widget.isRecording) {
      _updateBarHeights();
    }
  }

  @override
  void didUpdateWidget(covariant _SoundWaveVisualization oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.isRecording != widget.isRecording) {
      if (widget.isRecording) {
        _updateBarHeights();
      } else {
        // Reset to default heights when not recording
        setState(() {
          _barHeights = List.generate(30, (index) => 0.3);
        });
      }
    }
  }

  void _updateBarHeights() {
    if (!widget.isRecording) return;

    setState(() {
      // Generate random heights for sound wave effect
      _barHeights = List.generate(
        30,
        (index) =>
            0.2 +
            (0.8 *
                (0.5 +
                    0.5 *
                        sin(
                          index + DateTime.now().millisecondsSinceEpoch / 200,
                        ))),
      );
    });

    // Schedule next update
    Future.delayed(const Duration(milliseconds: 100), () {
      if (widget.isRecording && mounted) {
        _updateBarHeights();
      }
    });
  }

  double sin(double value) {
    return (value % (2 * 3.14159)).abs() < 3.14159
        ? (value % (2 * 3.14159))
        : (2 * 3.14159 - (value % (2 * 3.14159)));
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.start,
        children: List.generate(30, (index) {
          return Container(
            width: 3,
            height: 30 * _barHeights[index],
            margin: const EdgeInsets.symmetric(horizontal: 1),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(2),
            ),
          );
        }),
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
            return Padding(
              padding: const EdgeInsets.only(bottom: 16.0),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const CircleAvatar(
                    radius: 12,
                    backgroundColor: AppColors.primaryBlue,
                    child: Icon(Icons.person, size: 14, color: Colors.white),
                  ),
                  const SizedBox(width: 10),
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
                                  Text(
                                    c.authorName ?? 'Unknown',
                                    style: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    c.text,
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: AppColors.textPrimary,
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
                        RepliesSection(postId: postId, commentId: c.id),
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
                  ...visible.map(
                    (r) => Padding(
                      padding: const EdgeInsets.only(bottom: 10.0),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const CircleAvatar(
                            radius: 10,
                            backgroundColor: AppColors.primaryBlue,
                            child: Icon(
                              Icons.person,
                              size: 12,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  r.authorName ?? 'Unknown',
                                  style: const TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  r.text,
                                  style: const TextStyle(
                                    fontSize: 11,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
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
