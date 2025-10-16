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

  static Future<String> create(
      DatabaseReference ref, Map<String, dynamic> data) async {
    final pushRef = ref.push();
    await pushRef.set({
      ...data,
      'createdAt': ServerValue.timestamp,
    });
    return pushRef.key!;
  }

  static Future<void> update(
      DatabaseReference ref, String id, Map<String, dynamic> data) async {
    await ref.child(id).update({
      ...data,
      'updatedAt': ServerValue.timestamp,
    });
  }

  static Future<void> remove(DatabaseReference ref, String id) async {
    await ref.child(id).remove();
  }
}


