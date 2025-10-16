import 'package:firebase_database/firebase_database.dart';

class Comment {
  final String id;
  final String postId;
  final String authorId;
  final String? authorName;
  final String text;
  final int? createdAt;

  Comment({
    required this.id,
    required this.postId,
    required this.authorId,
    required this.text,
    this.authorName,
    this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'authorId': authorId,
      'authorName': authorName,
      'text': text,
      'createdAt': createdAt,
    };
  }

  factory Comment.fromSnapshot(String postId, DataSnapshot snapshot) {
    final data = (snapshot.value as Map<dynamic, dynamic>?) ?? {};
    return Comment(
      id: snapshot.key ?? '',
      postId: postId,
      authorId: (data['authorId'] ?? '').toString(),
      authorName: data['authorName']?.toString(),
      text: (data['text'] ?? '').toString(),
      createdAt: data['createdAt'] is int ? data['createdAt'] as int : int.tryParse('${data['createdAt']}'),
    );
  }
}


