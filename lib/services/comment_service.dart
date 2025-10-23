import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:sabitoo/services/firebase_utils.dart';

// Import the new voice message service
import 'package:sabitoo/services/voice_message_service.dart';

class CommentViewModel {
  final String id;
  final String text;
  final String? authorName;
  final String? authorId; // Add authorId to check ownership
  final String? authorRole;
  final String? authorSchool;
  final bool isVoiceMessage; // Flag to indicate if this is a voice message

  CommentViewModel({
    required this.id,
    required this.text,
    this.authorName,
    this.authorId,
    this.authorRole,
    this.authorSchool,
    this.isVoiceMessage = false,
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
            authorId: m['authorId']?.toString(),
            authorRole: m['authorRole']?.toString(),
            authorSchool: m['authorSchool']?.toString(),
            isVoiceMessage:
                m['isVoiceMessage'] == true, // Check if it's a voice message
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
            authorId: m['authorId']?.toString(),
            authorRole: m['authorRole']?.toString(),
            authorSchool: m['authorSchool']?.toString(),
            isVoiceMessage:
                m['isVoiceMessage'] == true, // Check if it's a voice message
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

  static Future<void> addComment(
    String postId,
    String text, {
    bool isVoiceMessage = false,
  }) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) throw Exception('Not authenticated');

    // Try to fetch user role and school
    String? role;
    String? school;
    try {
      String emailKey = (user.email ?? user.uid).replaceAll('.', '_');
      final userSnap = await FirebaseDatabase.instance
          .ref('UsersData')
          .child('UserAuthData')
          .child(emailKey)
          .get();
      if (userSnap.exists) {
        final m = (userSnap.value as Map?) ?? {};
        role = m['role']?.toString();
        school = m['school']?.toString();
      }
    } catch (e) {
      print('Error fetching user data for comment: $e');
    }

    final ref = FirebaseUtils.commentsRef(postId);
    final push = ref.push();
    await push.set({
      'authorId': user.uid,
      'authorName': user.displayName,
      'authorRole': role,
      'authorSchool': school,
      'text': text,
      'isVoiceMessage': isVoiceMessage, // Add voice message flag
      'createdAt': ServerValue.timestamp,
    });
  }

  static Future<void> addReply(
    String postId,
    String commentId,
    String text, {
    bool isVoiceMessage = false,
  }) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) throw Exception('Not authenticated');

    // Try to fetch user role and school
    String? role;
    String? school;
    try {
      String emailKey = (user.email ?? user.uid).replaceAll('.', '_');
      final userSnap = await FirebaseDatabase.instance
          .ref('UsersData')
          .child('UserAuthData')
          .child(emailKey)
          .get();
      if (userSnap.exists) {
        final m = (userSnap.value as Map?) ?? {};
        role = m['role']?.toString();
        school = m['school']?.toString();
      }
    } catch (e) {
      print('Error fetching user data for reply: $e');
    }

    final ref = FirebaseUtils.repliesRef(postId, commentId);
    final push = ref.push();
    await push.set({
      'authorId': user.uid,
      'authorName': user.displayName,
      'authorRole': role,
      'authorSchool': school,
      'text': text,
      'isVoiceMessage': isVoiceMessage, // Add voice message flag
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

// Updated CommentService class to handle comment operations and delegate voice message functionality
class CommentService {
  final String postId;
  final TextEditingController textController = TextEditingController();
  String? _replyToCommentId;
  String? _replyToAuthor;

  // Voice message service for handling voice messages
  final VoiceMessageService _voiceMessageService;

  CommentService(this.postId) : _voiceMessageService = VoiceMessageService() {
    // Add listener to text controller to update UI when text changes
    textController.addListener(() {
      // Notify listeners when text changes
    });
  }

  // Delegate voice recording methods to voice message service
  bool get isRecording => _voiceMessageService.isRecording;
  bool get isPaused => _voiceMessageService.isPaused;
  bool get isPlaying => _voiceMessageService.isPlaying;
  bool get hasRecording => _voiceMessageService.hasRecording;
  Duration get recordingDuration => _voiceMessageService.recordingDuration;

  // Voice recording methods
  Future<void> startRecording() async {
    print('CommentService: startRecording called');
    await _voiceMessageService.startRecording();
  }

  Future<void> pauseRecording() async {
    print('CommentService: pauseRecording called');
    await _voiceMessageService.pauseRecording();
  }

  Future<void> resumeRecording() async {
    print('CommentService: resumeRecording called');
    await _voiceMessageService.resumeRecording();
  }

  Future<void> stopRecording() async {
    print('CommentService: stopRecording called');
    await _voiceMessageService.stopRecording();
  }

  Future<void> playRecording() async {
    print('CommentService: playRecording called');
    await _voiceMessageService.playRecording();
  }

  // Send voice message
  Future<void> sendVoiceMessage(BuildContext context) async {
    print('CommentService: sendVoiceMessage called');

    // If still recording, stop the recording first
    if (isRecording) {
      print('CommentService: Still recording, stopping recording first');
      await stopRecording();
    }

    print(
      'CommentService: hasRecording=$hasRecording, isRecording=$isRecording',
    );

    // Check if we have a recording to send
    if (!hasRecording) {
      print('CommentService: No recording available to send');
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('No voice message recording available'),
            backgroundColor: Colors.red,
            duration: Duration(seconds: 2),
          ),
        );
      }
      return;
    }

    final voiceMessageText = await _voiceMessageService.sendVoiceMessage();
    print('CommentService: voiceMessageText=$voiceMessageText');
    if (voiceMessageText != null) {
      if (_replyToCommentId == null) {
        await CommentsRepository.addComment(
          postId,
          voiceMessageText,
          isVoiceMessage: true,
        );
      } else {
        await CommentsRepository.addReply(
          postId,
          _replyToCommentId!,
          voiceMessageText,
          isVoiceMessage: true,
        );
      }
      _voiceMessageService.resetRecordingState();
      clearReply();

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Voice message sent successfully'),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 2),
          ),
        );
      }
    } else {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Failed to send voice message'),
            backgroundColor: Colors.red,
            duration: Duration(seconds: 2),
          ),
        );
      }
    }
  }

  void discardRecording() => _voiceMessageService.discardRecording();
  void resetRecordingState() => _voiceMessageService.resetRecordingState();
  String formatDuration(Duration duration) =>
      _voiceMessageService.formatDuration(duration);

  // Add listener methods for voice recording state changes
  void addListener(VoidCallback listener) {
    print('CommentService: Adding listener');
    _voiceMessageService.addListener(listener);
  }

  void removeListener(VoidCallback listener) {
    print('CommentService: Removing listener');
    _voiceMessageService.removeListener(listener);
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
    if (text.isEmpty) return;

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
    _voiceMessageService.dispose();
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
