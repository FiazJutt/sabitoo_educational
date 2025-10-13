class UserMeta {
  final String uid;
  final String? name;
  final String? role;
  final String? school;
  final String? photoUrl;

  UserMeta({
    required this.uid,
    this.name,
    this.role,
    this.school,
    this.photoUrl,
  });

  factory UserMeta.fromMap(String uid, Map<dynamic, dynamic> data) {
    return UserMeta(
      uid: uid,
      name: data['name']?.toString(),
      role: data['role']?.toString(),
      school: data['school']?.toString(),
      photoUrl: data['photoUrl']?.toString(),
    );
  }
}


