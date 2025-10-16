import 'package:flutter/foundation.dart';

/// Model representing a shareable contact (person or group).
@immutable
class ShareContact {
  final String id;
  final String displayName;
  final bool isOnline;
  final String? avatarUrl;
  final String? role;
  final String? school;

  const ShareContact({
    required this.id,
    required this.displayName,
    this.isOnline = false,
    this.avatarUrl,
    this.role,
    this.school,
  });

  ShareContact copyWith({
    String? id,
    String? displayName,
    bool? isOnline,
    String? avatarUrl,
    String? role,
    String? school,
  }) {
    return ShareContact(
      id: id ?? this.id,
      displayName: displayName ?? this.displayName,
      isOnline: isOnline ?? this.isOnline,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      role: role ?? this.role,
      school: school ?? this.school,
    );
  }

  Map<String, dynamic> toMap() => {
    'id': id,
    'displayName': displayName,
    'isOnline': isOnline,
    'avatarUrl': avatarUrl,
    'role': role,
    'school': school,
  };

  factory ShareContact.fromMap(Map<String, dynamic> map) {
    return ShareContact(
      id: map['id'] as String,
      displayName: map['displayName'] as String,
      isOnline: (map['isOnline'] as bool?) ?? false,
      avatarUrl: map['avatarUrl'] as String?,
      role: map['role'] as String?,
      school: map['school'] as String?,
    );
  }
}
