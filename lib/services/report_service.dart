import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import '../models/report.dart';
import 'firebase_utils.dart';

class ReportService {
  /// Submit a report for a post
  static Future<String> submitReport({
    required String postId,
    required String reason,
    String? description,
  }) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      throw Exception('User not authenticated');
    }

    // Check if user has already reported this post
    final existingReport = await _checkExistingReport(postId, user.uid);
    if (existingReport != null) {
      throw Exception('You have already reported this post');
    }

    final reportId = FirebaseUtils.reportsRef().push().key!;
    final report = Report(
      id: reportId,
      postId: postId,
      reporterId: user.uid,
      reporterName: user.displayName ?? 'Anonymous',
      reason: reason,
      description: description,
      createdAt: DateTime.now(),
    );

    try {
      // Save report to main reports collection
      await FirebaseUtils.reportsRef().child(reportId).set(report.toMap());

      // Also save to post-specific reports for easier querying
      await FirebaseUtils.postReportsRef(postId)
          .child(reportId)
          .set(report.toMap());

      return reportId;
    } catch (e) {
      rethrow;
    }
  }

  /// Check if user has already reported a specific post
  static Future<Report?> _checkExistingReport(String postId, String userId) async {
    try {
      final snapshot = await FirebaseUtils.postReportsRef(postId)
          .orderByChild('reporterId')
          .equalTo(userId)
          .get();

      if (snapshot.exists) {
        final data = snapshot.value as Map<dynamic, dynamic>;
        final reportData = data.values.first as Map<dynamic, dynamic>;
        return Report.fromMap(Map<String, dynamic>.from(reportData));
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  /// Get all reports for a specific post
  static Future<List<Report>> getPostReports(String postId) async {
    try {
      final snapshot = await FirebaseUtils.postReportsRef(postId).get();
      if (!snapshot.exists) return [];

      final List<Report> reports = [];
      final data = snapshot.value as Map<dynamic, dynamic>;
      
      for (final reportData in data.values) {
        reports.add(Report.fromMap(Map<String, dynamic>.from(reportData)));
      }

      return reports;
    } catch (e) {
      return [];
    }
  }

  /// Get all reports (admin function)
  static Future<List<Report>> getAllReports() async {
    try {
      final snapshot = await FirebaseUtils.reportsRef().get();
      if (!snapshot.exists) return [];

      final List<Report> reports = [];
      final data = snapshot.value as Map<dynamic, dynamic>;
      
      for (final reportData in data.values) {
        reports.add(Report.fromMap(Map<String, dynamic>.from(reportData)));
      }

      return reports;
    } catch (e) {
      return [];
    }
  }

  /// Update report status (admin function)
  static Future<void> updateReportStatus(String reportId, String status) async {
    await FirebaseUtils.reportsRef().child(reportId).update({'status': status});
  }

  /// Get report count for a post
  static Future<int> getReportCount(String postId) async {
    try {
      final snapshot = await FirebaseUtils.postReportsRef(postId).get();
      if (!snapshot.exists) return 0;
      
      final data = snapshot.value as Map<dynamic, dynamic>;
      return data.length;
    } catch (e) {
      return 0;
    }
  }

  /// Check if current user has reported a post
  static Future<bool> hasUserReportedPost(String postId) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return false;

    final existingReport = await _checkExistingReport(postId, user.uid);
    return existingReport != null;
  }
}
