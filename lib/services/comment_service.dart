import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:sabitoo/services/firebase_utils.dart';
import 'package:record/record.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:io';
import 'dart:async';

class CommentViewModel {
  final String id;
  final String text;
  final String? authorName;
  final String? authorId; // Add authorId to check ownership

  CommentViewModel({
    required this.id,
    required this.text,
    this.authorName,
    this.authorId,
  });
}

class CommentsRepository {
  static Stream<List<CommentViewModel>> commentsStream(String postId) {
    final ref = FirebaseUtils.commentsRef(postId).orderByChild('createdAt');
    return ref.onValue.map((event) {
      final list = <CommentViewModel>[];
      final snap = event.snapshot;
      if (!snap.exists || snap.value == null) return list;

      final map = (snap.value as Map).cast<dynamic, dynamic>();
      map.forEach((key, value) {
        final m = (value as Map).cast<dynamic, dynamic>();
        list.add(
          CommentViewModel(
            id: key.toString(),
            text: (m['text'] ?? '').toString(),
            authorName: m['authorName']?.toString(),
            authorId: m['authorId']?.toString(), // Include authorId
          ),
        );
      });

      list.sort((a, b) {
        final av = (map[a.id]?['createdAt']) ?? 0;
        final bv = (map[b.id]?['createdAt']) ?? 0;
        return (bv as int).compareTo(av as int);
      });

      return list;
    });
  }

  static Stream<List<CommentViewModel>> repliesStream(
    String postId,
    String commentId,
  ) {
    final ref = FirebaseUtils.repliesRef(
      postId,
      commentId,
    ).orderByChild('createdAt');
    return ref.onValue.map((event) {
      final list = <CommentViewModel>[];
      final snap = event.snapshot;
      if (!snap.exists || snap.value == null) return list;

      final map = (snap.value as Map).cast<dynamic, dynamic>();
      map.forEach((key, value) {
        final m = (value as Map).cast<dynamic, dynamic>();
        list.add(
          CommentViewModel(
            id: key.toString(),
            text: (m['text'] ?? '').toString(),
            authorName: m['authorName']?.toString(),
            authorId: m['authorId']?.toString(), // Include authorId
          ),
        );
      });

      list.sort((a, b) {
        final av = (map[a.id]?['createdAt']) ?? 0;
        final bv = (map[b.id]?['createdAt']) ?? 0;
        return (av as int).compareTo(bv as int);
      });

      return list;
    });
  }

  static Future<void> addComment(String postId, String text) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) throw Exception('Not authenticated');

    final ref = FirebaseUtils.commentsRef(postId);
    final push = ref.push();
    await push.set({
      'authorId': user.uid,
      'authorName': user.displayName,
      'text': text,
      'createdAt': ServerValue.timestamp,
    });
  }

  static Future<void> addReply(
    String postId,
    String commentId,
    String text,
  ) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) throw Exception('Not authenticated');

    final ref = FirebaseUtils.repliesRef(postId, commentId);
    final push = ref.push();
    await push.set({
      'authorId': user.uid,
      'authorName': user.displayName,
      'text': text,
      'createdAt': ServerValue.timestamp,
    });
  }

  // Add method to delete a comment
  static Future<void> deleteComment(String postId, String commentId) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) throw Exception('Not authenticated');

    // Get the comment to check ownership
    final commentRef = FirebaseUtils.commentsRef(postId).child(commentId);
    final commentSnapshot = await commentRef.get();

    if (!commentSnapshot.exists) {
      throw Exception('Comment not found');
    }

    final commentData = commentSnapshot.value as Map?;
    final commentAuthorId = commentData?['authorId']?.toString();

    // Check if the current user is the author of the comment
    if (commentAuthorId != user.uid) {
      throw Exception('Not authorized to delete this comment');
    }

    // First, delete all replies to this comment
    final repliesRef = FirebaseUtils.repliesRef(postId, commentId);
    await repliesRef.remove();

    // Then delete the comment itself
    await FirebaseUtils.deleteComment(postId, commentId);
  }

  // Add method to delete a reply
  static Future<void> deleteReply(
    String postId,
    String commentId,
    String replyId,
  ) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) throw Exception('Not authenticated');

    // Get the reply to check ownership
    final replyRef = FirebaseUtils.repliesRef(postId, commentId).child(replyId);
    final replySnapshot = await replyRef.get();

    if (!replySnapshot.exists) {
      throw Exception('Reply not found');
    }

    final replyData = replySnapshot.value as Map?;
    final replyAuthorId = replyData?['authorId']?.toString();

    // Check if the current user is the author of the reply
    if (replyAuthorId != user.uid) {
      throw Exception('Not authorized to delete this reply');
    }

    await FirebaseUtils.deleteReply(postId, commentId, replyId);
  }
}

// New CommentService class to handle all comment-related business logic
class CommentService {
  final String postId;
  final TextEditingController textController = TextEditingController();
  String? _replyToCommentId;
  String? _replyToAuthor;

  // Voice recording state
  bool isRecording = false;
  bool isPaused = false;
  bool isPlaying = false;
  bool hasRecording = false;
  Duration recordingDuration = Duration.zero;

  // Voice recording components
  late AudioRecorder _audioRecorder;
  late AudioPlayer _audioPlayer;
  String? _audioFilePath;
  Timer? _recordingTimer;

  // Listeners for UI updates
  final List<VoidCallback> _listeners = [];

  CommentService(this.postId) {
    _audioRecorder = AudioRecorder();
    _audioPlayer = AudioPlayer();
  }

  // Add listener for UI updates
  void addListener(VoidCallback listener) {
    _listeners.add(listener);
  }

  // Remove listener
  void removeListener(VoidCallback listener) {
    _listeners.remove(listener);
  }

  // Notify all listeners
  void _notifyListeners() {
    for (final listener in _listeners) {
      listener();
    }
  }

  String? get replyToCommentId => _replyToCommentId;
  String? get replyToAuthor => _replyToAuthor;

  void setReply(String? commentId, String? authorName) {
    _replyToCommentId = commentId;
    _replyToAuthor = authorName;

    if (commentId != null && authorName != null) {
      textController.text = '@$authorName ';
      textController.selection = TextSelection.fromPosition(
        TextPosition(offset: textController.text.length),
      );
    } else {
      textController.clear();
    }
  }

  void clearReply() {
    _replyToCommentId = null;
    _replyToAuthor = null;
    textController.clear();
  }

  Future<void> submitComment(BuildContext context) async {
    final text = textController.text.trim();
    if (text.isEmpty && !hasRecording) return;

    FocusScope.of(context).unfocus();

    try {
      if (_replyToCommentId == null) {
        await CommentsRepository.addComment(postId, text);
      } else {
        await CommentsRepository.addReply(postId, _replyToCommentId!, text);
      }

      clearReply();
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Failed to add comment: $e')));
      }
    }
  }

  // Voice recording methods
  Future<void> startRecording() async {
    // Check and request microphone permission
    final status = await Permission.microphone.request();
    if (status != PermissionStatus.granted) {
      // Handle permission denied
      return;
    }

    try {
      // Check if recorder is already recording
      if (await _audioRecorder.hasPermission()) {
        // Resume if paused, otherwise start new recording
        if (await _audioRecorder.isPaused()) {
          await resumeRecording();
          return;
        }

        // Stop any existing recording
        if (isRecording) {
          await stopRecording();
        }

        // Get temporary directory for audio file
        final tempDir = await getTemporaryDirectory();
        _audioFilePath =
            '${tempDir.path}/voice_message_${DateTime.now().millisecondsSinceEpoch}.m4a';

        // Start recording
        if (_audioFilePath != null) {
          await _audioRecorder.start(
            const RecordConfig(),
            path: _audioFilePath!,
          );
        }

        // Update state
        isRecording = true;
        isPaused = false; // Reset paused state
        hasRecording = false; // Reset hasRecording when starting new recording
        recordingDuration = Duration.zero;

        // Start timer to update recording duration
        _recordingTimer?.cancel();
        _recordingTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
          recordingDuration += const Duration(seconds: 1);
          _notifyListeners(); // Notify UI to update duration display
        });

        _notifyListeners(); // Notify UI to switch to recording UI
      }
    } catch (e) {
      isRecording = false;
      // Handle error
      print('Error starting recording: $e');
    }
  }

  Future<void> pauseRecording() async {
    try {
      if (isRecording && !isPaused) {
        await _audioRecorder.pause();
        isPaused = true;
        _recordingTimer?.cancel();
        _notifyListeners(); // Notify UI to update pause/resume button
      }
    } catch (e) {
      // Handle error
      print('Error pausing recording: $e');
    }
  }

  Future<void> resumeRecording() async {
    try {
      if (isRecording && isPaused) {
        await _audioRecorder.resume();
        isPaused = false;

        // Resume timer to update recording duration
        _recordingTimer?.cancel();
        _recordingTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
          recordingDuration += const Duration(seconds: 1);
          _notifyListeners(); // Notify UI to update duration display
        });

        _notifyListeners(); // Notify UI to update pause/resume button
      }
    } catch (e) {
      // Handle error
      print('Error resuming recording: $e');
    }
  }

  Future<void> stopRecording() async {
    try {
      if (isRecording) {
        await _audioRecorder.stop();
        isRecording = false;
        isPaused = false;
        hasRecording = true;
        _recordingTimer?.cancel();
        _notifyListeners(); // Notify UI to switch to recorded UI
      }
    } catch (e) {
      // Handle error
      print('Error stopping recording: $e');
    }
  }

  Future<void> playRecording() async {
    if (_audioFilePath == null || !hasRecording) return;

    try {
      if (isPlaying) {
        // Pause playback
        await _audioPlayer.pause();
        isPlaying = false;
        _notifyListeners(); // Notify UI to update play/pause button
      } else {
        // Start or resume playback
        if (_audioPlayer.state == PlayerState.stopped ||
            _audioPlayer.state == PlayerState.completed) {
          // Start new playback
          await _audioPlayer.play(DeviceFileSource(_audioFilePath!));
        } else {
          // Resume playback
          await _audioPlayer.resume();
        }
        isPlaying = true;
        _notifyListeners(); // Notify UI to update play/pause button

        // Listen for playback completion
        _audioPlayer.onPlayerComplete.listen((event) {
          isPlaying = false;
          _notifyListeners(); // Notify UI when playback completes
        });
      }
    } catch (e) {
      // Handle error
      print('Error playing recording: $e');
    }
  }

  Future<void> sendVoiceMessage(BuildContext context) async {
    if (_audioFilePath == null || !hasRecording) return;

    // TODO: In a real implementation, you would:
    // 1. Upload the audio file to a server/storage service
    // 2. Get a URL/reference to the uploaded file
    // 3. Send the URL/reference as a comment

    // For demonstration purposes, we'll send a placeholder text comment
    // indicating that a voice message was sent
    try {
      FocusScope.of(context).unfocus();

      if (_replyToCommentId == null) {
        await CommentsRepository.addComment(postId, '[Voice Message]');
      } else {
        await CommentsRepository.addReply(
          postId,
          _replyToCommentId!,
          '[Voice Message]',
        );
      }

      // Reset the recording state after sending
      resetRecordingState();
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to send voice message: $e')),
        );
      }
    }
  }

  void discardRecording() {
    // Stop any ongoing playback
    if (isPlaying) {
      _audioPlayer.stop();
      isPlaying = false;
    }

    // Clean up audio file
    if (_audioFilePath != null) {
      try {
        File(_audioFilePath!).delete();
      } catch (e) {
        // Handle file deletion error
        print('Error deleting audio file: $e');
      }
    }

    resetRecordingState();
  }

  void resetRecordingState() {
    hasRecording = false;
    isPlaying = false;
    isRecording = false;
    isPaused = false;
    recordingDuration = Duration.zero;
    _audioFilePath = null;
    _recordingTimer?.cancel();
    _notifyListeners(); // Notify UI to switch back to normal input
  }

  String formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    String twoDigitMinutes = twoDigits(duration.inMinutes.remainder(60));
    String twoDigitSeconds = twoDigits(duration.inSeconds.remainder(60));
    // Show only minutes and seconds as per requirements
    return "$twoDigitMinutes:$twoDigitSeconds";
  }

  // Add method to delete a comment
  Future<void> deleteComment(String commentId) async {
    try {
      await CommentsRepository.deleteComment(postId, commentId);
    } catch (e) {
      print('Error deleting comment: $e');
      rethrow;
    }
  }

  // Add method to delete a reply
  Future<void> deleteReply(String commentId, String replyId) async {
    try {
      await CommentsRepository.deleteReply(postId, commentId, replyId);
    } catch (e) {
      print('Error deleting reply: $e');
      rethrow;
    }
  }

  void dispose() {
    textController.dispose();
    _audioRecorder.dispose();
    _audioPlayer.dispose();
    _recordingTimer?.cancel();
    _listeners.clear();
  }
}

// Updated CommentsController to delegate to CommentService
class CommentsController {
  final CommentService _commentService;

  CommentsController(String postId) : _commentService = CommentService(postId);

  TextEditingController get textController => _commentService.textController;
  String? get replyToCommentId => _commentService.replyToCommentId;
  String? get replyToAuthor => _commentService.replyToAuthor;

  void setReply(String? commentId, String? authorName) {
    _commentService.setReply(commentId, authorName);
  }

  void clearReply() {
    _commentService.clearReply();
  }

  Future<void> submitComment(BuildContext context) async {
    await _commentService.submitComment(context);
  }

  void dispose() {
    _commentService.dispose();
  }
}
