import 'package:flutter/material.dart';
import 'package:sabitoo/core/constants/app_colors.dart';
import 'package:sabitoo/services/comment_service.dart';

class VoiceRecordingWidget extends StatefulWidget {
  final CommentService commentService;
  final VoidCallback onSendVoiceMessage;

  const VoiceRecordingWidget({
    super.key,
    required this.commentService,
    required this.onSendVoiceMessage,
  });

  @override
  State<VoiceRecordingWidget> createState() => _VoiceRecordingWidgetState();
}

class _VoiceRecordingWidgetState extends State<VoiceRecordingWidget> {
  late final VoidCallback _stateListener;

  @override
  void initState() {
    super.initState();
    _stateListener = () {
      print(
        'VoiceRecordingWidget: State changed - isRecording=${widget.commentService.isRecording}, hasRecording=${widget.commentService.hasRecording}, isPlaying=${widget.commentService.isPlaying}',
      );
      setState(() {});
    };
    widget.commentService.addListener(_stateListener);
  }

  @override
  void dispose() {
    widget.commentService.removeListener(_stateListener);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    print(
      'VoiceRecordingWidget: Building widget - hasRecording=${widget.commentService.hasRecording}, isRecording=${widget.commentService.isRecording}',
    );
    return Column(
      children: [
        // Compact container with recording progress and time
        Container(
          height: 40,
          width: double.infinity,
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.2),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              Container(
                width: 60,
                height: 40,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(20),
                    bottomLeft: Radius.circular(20),
                  ),
                ),
                child: Center(
                  child: Text(
                    widget.commentService.formatDuration(
                      widget.commentService.recordingDuration,
                    ),
                    style: const TextStyle(
                      color: AppColors.primaryBlue,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              // Sound wave visualization that fills the full width
              Expanded(
                child: _SoundWaveVisualization(
                  isRecording: widget.commentService.isRecording,
                  isPaused: widget.commentService.isPaused, // Pass paused state
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        // Voice control buttons with proper spacing
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            // Delete/Discard button (white icon)
            IconButton(
              padding: EdgeInsets.zero,
              onPressed: widget.commentService.discardRecording,
              icon: const Icon(
                Icons.delete,
                size: 20,
                color: Colors.white, // White icon
              ),
            ),
            const SizedBox(width: 30), // 30 pixels spacing as per requirements
            // Pause/Resume button (red for pause, green for play)
            IconButton(
              padding: EdgeInsets.zero,
              onPressed: widget.commentService.isRecording
                  ? (widget.commentService.isPaused
                        ? widget
                              .commentService
                              .resumeRecording // Resume if paused
                        : widget
                              .commentService
                              .pauseRecording) // Pause if recording
                  : widget.commentService.playRecording,
              icon: Icon(
                widget.commentService.isRecording
                    ? (widget.commentService.isPaused
                          ? Icons
                                .play_arrow // Show play icon when paused
                          : Icons.pause) // Show pause icon when recording
                    : (widget.commentService.isPlaying
                          ? Icons.pause
                          : Icons.play_arrow),
                size: 24,
                color: widget.commentService.isRecording
                    ? (widget.commentService.isPaused
                          ? Colors
                                .green // Green for play when paused
                          : Colors.red) // Red for pause during recording
                    : (widget.commentService.isPlaying
                          ? Colors.red
                          : Colors.green), // Red for pause, green for play
              ),
            ),
            const SizedBox(width: 30), // 30 pixels spacing as per requirements
            // Send button (white icon)
            // Make the send button always enabled, but handle stopping recording if needed
            IconButton(
              padding: EdgeInsets.zero,
              onPressed: widget.onSendVoiceMessage,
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
}

// Sound wave visualization widget
class _SoundWaveVisualization extends StatefulWidget {
  final bool isRecording;
  final bool isPaused; // Add paused state

  const _SoundWaveVisualization({
    required this.isRecording,
    this.isPaused = false,
  });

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

    // Update bar heights periodically when recording and not paused
    if (widget.isRecording && !widget.isPaused) {
      _updateBarHeights();
    }
  }

  @override
  void didUpdateWidget(covariant _SoundWaveVisualization oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Check both recording and paused states
    if (oldWidget.isRecording != widget.isRecording ||
        oldWidget.isPaused != widget.isPaused) {
      if (widget.isRecording && !widget.isPaused) {
        _updateBarHeights();
      } else {
        // Reset to default heights when not recording or paused
        setState(() {
          _barHeights = List.generate(30, (index) => 0.3);
        });
      }
    }
  }

  void _updateBarHeights() {
    // Only update if recording and not paused
    if (!widget.isRecording || widget.isPaused) return;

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
      if (widget.isRecording && !widget.isPaused && mounted) {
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
    return LayoutBuilder(
      builder: (context, constraints) {
        // Calculate how many bars we can fit based on available width
        final barCount = (constraints.maxWidth / 4).floor().clamp(10, 50);
        return Center(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.start,
            children: List.generate(barCount, (index) {
              // Scale the index to match our pre-generated bar heights
              final scaledIndex = (index * 30 / barCount).floor();
              return Container(
                width: 3,
                height: 30 * _barHeights[scaledIndex],
                margin: const EdgeInsets.symmetric(horizontal: 1),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(2),
                ),
              );
            }),
          ),
        );
      },
    );
  }
}
