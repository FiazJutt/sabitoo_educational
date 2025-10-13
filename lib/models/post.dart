import 'package:firebase_database/firebase_database.dart';

class Post {
  final String id;
  final String authorId;
  final String? authorName;
  final String? authorRole;
  final String? authorSchool;
  final String category;
  final String subject;
  final String content;
  final int? createdAt;
  final int? updatedAt;

  Post({
    required this.id,
    required this.authorId,
    required this.category,
    required this.subject,
    required this.content,
    this.authorName,
    this.authorRole,
    this.authorSchool,
    this.createdAt,
    this.updatedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'authorId': authorId,
      'authorName': authorName,
      'category': category,
      'subject': subject,
      'content': content,
      'authorRole': authorRole,
      'authorSchool': authorSchool,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
    };
  }

  factory Post.fromSnapshot(DataSnapshot snapshot) {
    final data = (snapshot.value as Map<dynamic, dynamic>?) ?? {};
    String readString(String key) => (data[key] ?? '').toString();
    int? readInt(String key) {
      final v = data[key];
      if (v == null) return null;
      if (v is int) return v;
      return int.tryParse(v.toString());
    }

    return Post(
      id: snapshot.key ?? '',
      authorId: readString('authorId'),
      authorName: data['authorName']?.toString(),
      authorRole: data['authorRole']?.toString(),
      authorSchool: data['authorSchool']?.toString(),
      category: readString('category'),
      subject: readString('subject'),
      content: readString('content'),
      createdAt: readInt('createdAt'),
      updatedAt: readInt('updatedAt'),
    );
  }
}


