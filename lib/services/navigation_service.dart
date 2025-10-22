import 'package:flutter/material.dart';
import 'package:sabitoo/screens/profile_screen/profile_screen.dart';
import '../screens/otherUserProfile/other_user_profile_screen.dart';

class NavigationService {
  /// Navigate to another user's otherUserProfile screen
  static void navigateToOtherUserProfile(
    BuildContext context, {
    required String userId,
    required String userName,
    required String userRole,
    required String userSchool,
  }) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => OtherUserProfileScreen(
          userId: userId,
          userName: userName,
          userRole: userRole,
          userSchool: userSchool,
          goodAtSubjects: ['Mathematics', 'Physics', 'Chemistry'],
          needHelpSubjects: ['Biology', 'Literature'],
          teachingSubjects: ['Mathematics', 'Physics', 'Chemistry'],
          ptaActivities: ['School Events', 'Parent Meetings', 'Fundraising'],
        ),
      ),
    );
  }

  /// Navigate to the current user's profile with real data
  static Future<void> navigateToCurrentUserProfile(BuildContext context) async {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const ProfileScreen()),
    );
  }

  /// Navigate to another user's UserProfile screen
  static void navigateToUserProfile(
    BuildContext context, {
    required String userId,
    required String userName,
    required String userRole,
    required String userSchool,
  }) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ProfileScreen(),
      ),
    );
  }
}
