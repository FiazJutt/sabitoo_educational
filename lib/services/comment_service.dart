import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:sabitoo/services/firebase_utils.dart';

// Import the new messages service
import 'package:sabitoo/services/messages_service.dart';

class CommentViewModel {
  final String id;
  final String text;
  final String? authorName;
  final String? authorId; // Add authorId to check ownership
  final String? authorRole;
  final String? authorSchool;

  CommentViewModel({
    required this.id,
    required this.text,
    this.authorName,
    this.authorId,
    this.authorRole,
    this.authorSchool,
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

// Updated CommentService class to handle comment operations and delegate message functionality
class CommentService {
  final String postId;
  final TextEditingController textController = TextEditingController();
  String? _replyToCommentId;
  String? _replyToAuthor;

  // Messages service for handling voice messages
  final MessagesService _messagesService;

  CommentService(this.postId) : _messagesService = MessagesService() {
    // Add listener to text controller to update UI when text changes
    textController.addListener(() {
      // Notify listeners when text changes
    });
  }

  // Delegate voice recording methods to messages service
  bool get isRecording => _messagesService.isRecording;
  bool get isPaused => _messagesService.isPaused;
  bool get isPlaying => _messagesService.isPlaying;
  bool get hasRecording => _messagesService.hasRecording;
  Duration get recordingDuration => _messagesService.recordingDuration;

  // Voice recording methods
  Future<void> startRecording() => _messagesService.startRecording();
  Future<void> pauseRecording() => _messagesService.pauseRecording();
  Future<void> resumeRecording() => _messagesService.resumeRecording();
  Future<void> stopRecording() => _messagesService.stopRecording();
  Future<void> playRecording() => _messagesService.playRecording();
  Future<void> sendVoiceMessage(BuildContext context) =>
      _messagesService.sendVoiceMessage(context, textController.text);
  void discardRecording() => _messagesService.discardRecording();
  void resetRecordingState() => _messagesService.resetRecordingState();
  String formatDuration(Duration duration) =>
      _messagesService.formatDuration(duration);

  // Add listener methods for voice recording state changes
  void addListener(VoidCallback listener) {
    _messagesService.addListener(listener);
  }

  void removeListener(VoidCallback listener) {
    _messagesService.removeListener(listener);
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
    _messagesService.dispose();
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
