import 'package:firebase_database/firebase_database.dart';

class FirebaseUtils {
  static DatabaseReference postsRef() =>
      FirebaseDatabase.instance.ref('UsersData/Posts');

  static DatabaseReference commentsRef(String postId) =>
      postsRef().child(postId).child('comments');

  static DatabaseReference repliesRef(String postId, String commentId) =>
      commentsRef(postId).child(commentId).child('replies');

  // Reactions: UsersData/Posts/{postId}/reactions/{uid}: { type: 'up'|'down' }
  static DatabaseReference reactionsRef(String postId) =>
      postsRef().child(postId).child('reactions');

  // Reports: Admin/Reports/{reportId}
  static DatabaseReference reportsRef() =>
      FirebaseDatabase.instance.ref('Admin/Reports');

  // Post Reports: Admin/PostReports/{postId}/{reportId}
  static DatabaseReference postReportsRef(String postId) =>
      FirebaseDatabase.instance.ref('Admin/PostReports').child(postId);

  // Followers: UsersData/Followers/{userId}/{followerId}
  static DatabaseReference followersRef(String userId) =>
      FirebaseDatabase.instance.ref('UsersData/Followers').child(userId);

  // Following: UsersData/Following/{userId}/{followingId}
  static DatabaseReference followingRef(String userId) =>
      FirebaseDatabase.instance.ref('UsersData/Following').child(userId);

  static Future<String> create(
    DatabaseReference ref,
    Map<String, dynamic> data,
  ) async {
    final pushRef = ref.push();
    await pushRef.set({...data, 'createdAt': ServerValue.timestamp});
    return pushRef.key!;
  }

  static Future<void> update(
    DatabaseReference ref,
    String id,
    Map<String, dynamic> data,
  ) async {
    await ref.child(id).update({...data, 'updatedAt': ServerValue.timestamp});
  }

  static Future<void> remove(DatabaseReference ref, String id) async {
    await ref.child(id).remove();
  }

  // Add method to delete a post
  static Future<void> deletePost(String postId) async {
    await postsRef().child(postId).remove();
  }

  // Add method to delete a comment
  static Future<void> deleteComment(String postId, String commentId) async {
    await commentsRef(postId).child(commentId).remove();
  }

  // Add method to delete a reply
  static Future<void> deleteReply(
    String postId,
    String commentId,
    String replyId,
  ) async {
    await repliesRef(postId, commentId).child(replyId).remove();
  }
}
