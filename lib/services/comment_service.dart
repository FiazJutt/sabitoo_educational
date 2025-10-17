import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:sabitoo/services/firebase_utils.dart';

class CommentViewModel {
  final String id;
  final String text;
  final String? authorName;

  CommentViewModel({
    required this.id,
    required this.text,
    this.authorName,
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
        list.add(CommentViewModel(
          id: key.toString(),
          text: (m['text'] ?? '').toString(),
          authorName: m['authorName']?.toString(),
        ));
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
      String commentId
      ) {
    final ref = FirebaseUtils.repliesRef(postId, commentId).orderByChild('createdAt');
    return ref.onValue.map((event) {
      final list = <CommentViewModel>[];
      final snap = event.snapshot;
      if (!snap.exists || snap.value == null) return list;

      final map = (snap.value as Map).cast<dynamic, dynamic>();
      map.forEach((key, value) {
        final m = (value as Map).cast<dynamic, dynamic>();
        list.add(CommentViewModel(
          id: key.toString(),
          text: (m['text'] ?? '').toString(),
          authorName: m['authorName']?.toString(),
        ));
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
      String text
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
}

class CommentsController {
  final String postId;
  final TextEditingController textController = TextEditingController();
  String? _replyToCommentId;
  String? _replyToAuthor;

  CommentsController(this.postId);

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
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to add comment: $e')),
        );
      }
    }
  }

  void dispose() {
    textController.dispose();
  }
}


















// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:firebase_database/firebase_database.dart';
// import 'package:sabitoo/services/firebase_utils.dart';
// import '../models/comment_view_model.dart';
//
// class CommentsService {
//   static Stream<List<CommentViewModel>> commentsStream(String postId) {
//     final ref = FirebaseUtils.commentsRef(postId).orderByChild('createdAt');
//     return ref.onValue.map((event) {
//       final list = <CommentViewModel>[];
//       final snap = event.snapshot;
//       if (!snap.exists || snap.value == null) return list;
//
//       final map = (snap.value as Map).cast<dynamic, dynamic>();
//       map.forEach((key, value) {
//         final m = (value as Map).cast<dynamic, dynamic>();
//         list.add(CommentViewModel(
//           id: key.toString(),
//           text: (m['text'] ?? '').toString(),
//           authorName: m['authorName']?.toString(),
//         ));
//       });
//
//       // Sort descending by createdAt
//       list.sort((a, b) {
//         final av = (map[a.id]?['createdAt']) ?? 0;
//         final bv = (map[b.id]?['createdAt']) ?? 0;
//         return (bv as int).compareTo(av as int);
//       });
//
//       return list;
//     });
//   }
//
//   static Stream<List<CommentViewModel>> repliesStream(
//       String postId,
//       String commentId
//       ) {
//     final ref = FirebaseUtils.repliesRef(postId, commentId).orderByChild('createdAt');
//     return ref.onValue.map((event) {
//       final list = <CommentViewModel>[];
//       final snap = event.snapshot;
//       if (!snap.exists || snap.value == null) return list;
//
//       final map = (snap.value as Map).cast<dynamic, dynamic>();
//       map.forEach((key, value) {
//         final m = (value as Map).cast<dynamic, dynamic>();
//         list.add(CommentViewModel(
//           id: key.toString(),
//           text: (m['text'] ?? '').toString(),
//           authorName: m['authorName']?.toString(),
//         ));
//       });
//
//       // Sort ascending by createdAt for replies
//       list.sort((a, b) {
//         final av = (map[a.id]?['createdAt']) ?? 0;
//         final bv = (map[b.id]?['createdAt']) ?? 0;
//         return (av as int).compareTo(bv as int);
//       });
//
//       return list;
//     });
//   }
//
//   static Future<void> addComment(String postId, String text) async {
//     final user = FirebaseAuth.instance.currentUser;
//     if (user == null) throw Exception('Not authenticated');
//
//     final ref = FirebaseUtils.commentsRef(postId);
//     final push = ref.push();
//     await push.set({
//       'authorId': user.uid,
//       'authorName': user.displayName,
//       'text': text,
//       'createdAt': ServerValue.timestamp,
//     });
//   }
//
//   static Future<void> addReply(
//       String postId,
//       String commentId,
//       String text
//       ) async {
//     final user = FirebaseAuth.instance.currentUser;
//     if (user == null) throw Exception('Not authenticated');
//
//     final ref = FirebaseUtils.repliesRef(postId, commentId);
//     final push = ref.push();
//     await push.set({
//       'authorId': user.uid,
//       'authorName': user.displayName,
//       'text': text,
//       'createdAt': ServerValue.timestamp,
//     });
//   }
// }