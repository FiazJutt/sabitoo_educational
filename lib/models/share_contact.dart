import 'package:flutter/foundation.dart';

/// Model representing a shareable contact (person or group).
@immutable
class ShareContact {
  final String id;
  final String displayName;
  final bool isOnline;
  final String? avatarUrl;

  const ShareContact({
    required this.id,
    required this.displayName,
    this.isOnline = false,
    this.avatarUrl,
  });

  ShareContact copyWith({
    String? id,
    String? displayName,
    bool? isOnline,
    String? avatarUrl,
  }) {
    return ShareContact(
      id: id ?? this.id,
      displayName: displayName ?? this.displayName,
      isOnline: isOnline ?? this.isOnline,
      avatarUrl: avatarUrl ?? this.avatarUrl,
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'displayName': displayName,
        'isOnline': isOnline,
        'avatarUrl': avatarUrl,
      };

  factory ShareContact.fromMap(Map<String, dynamic> map) {
    return ShareContact(
      id: map['id'] as String,
      displayName: map['displayName'] as String,
      isOnline: (map['isOnline'] as bool?) ?? false,
      avatarUrl: map['avatarUrl'] as String?,
    );
  }
}


