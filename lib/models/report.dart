class Report {
  final String id;
  final String postId;
  final String reporterId;
  final String reporterName;
  final String reason;
  final String? description;
  final DateTime createdAt;
  final String status; // 'pending', 'reviewed', 'resolved', 'dismissed'

  Report({
    required this.id,
    required this.postId,
    required this.reporterId,
    required this.reporterName,
    required this.reason,
    this.description,
    required this.createdAt,
    this.status = 'pending',
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'postId': postId,
      'reporterId': reporterId,
      'reporterName': reporterName,
      'reason': reason,
      'description': description,
      'createdAt': createdAt.millisecondsSinceEpoch,
      'status': status,
    };
  }

  factory Report.fromMap(Map<String, dynamic> map) {
    return Report(
      id: map['id'] ?? '',
      postId: map['postId'] ?? '',
      reporterId: map['reporterId'] ?? '',
      reporterName: map['reporterName'] ?? '',
      reason: map['reason'] ?? '',
      description: map['description'],
      createdAt: DateTime.fromMillisecondsSinceEpoch(map['createdAt'] ?? 0),
      status: map['status'] ?? 'pending',
    );
  }

  Report copyWith({
    String? id,
    String? postId,
    String? reporterId,
    String? reporterName,
    String? reason,
    String? description,
    DateTime? createdAt,
    String? status,
  }) {
    return Report(
      id: id ?? this.id,
      postId: postId ?? this.postId,
      reporterId: reporterId ?? this.reporterId,
      reporterName: reporterName ?? this.reporterName,
      reason: reason ?? this.reason,
      description: description ?? this.description,
      createdAt: createdAt ?? this.createdAt,
      status: status ?? this.status,
    );
  }
}

// Predefined report reasons
class ReportReasons {
  static const List<String> reasons = [
    'Spam',
    'Inappropriate Content',
    'Harassment',
    'Hate Speech',
    'Violence',
    'Misinformation',
    'Copyright Violation',
    'Privacy Violation',
    'Off-topic',
    'Other',
  ];

  static const Map<String, String> reasonDescriptions = {
    'Spam': 'Repetitive or irrelevant content',
    'Inappropriate Content': 'Content that violates community guidelines',
    'Harassment': 'Targeted abuse or intimidation',
    'Hate Speech': 'Content promoting hatred or discrimination',
    'Violence': 'Content promoting or depicting violence',
    'Misinformation': 'False or misleading information',
    'Copyright Violation': 'Unauthorized use of copyrighted material',
    'Privacy Violation': 'Sharing personal information without consent',
    'Off-topic': 'Content not related to the discussion',
    'Other': 'Please specify in the description',
  };
}
