import 'package:flutter/material.dart';
import 'package:sabitoo/screens/profile/profile_screen.dart';

class NavigationService {
  /// Navigate to another user's profile screen
  static void navigateToUserProfile(
    BuildContext context, {
    required String userId,
    required String userName,
    required String userRole,
    required String userSchool,
    int followerCount = 0,
    int followingCount = 0,
    int postCount = 0,
    int commentCount = 0,
  }) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => OtherUserProfileScreen(
          userId: userId,
          userName: userName,
          userRole: userRole,
          userSchool: userSchool,
          followerCount: followerCount,
          followingCount: followingCount,
          postCount: postCount,
          commentCount: commentCount,
        ),
      ),
    );
  }
}
