import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';

import '../services/firebase_utils.dart';

class FollowProvider with ChangeNotifier {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final DatabaseReference _database = FirebaseDatabase.instance.ref();

  // Cache for follow status to avoid multiple database reads
  final Map<String, bool> _followStatusCache = {};

  // Cache for follower counts
  final Map<String, int> _followerCountCache = {};

  // Cache for following counts
  final Map<String, int> _followingCountCache = {};

  // Check if current user is following a target user
  Future<bool> isFollowing(String targetUserId) async {
    final currentUser = _auth.currentUser;
    if (currentUser == null) return false;

    // Check cache first
    final cacheKey = '${currentUser.uid}_$targetUserId';
    if (_followStatusCache.containsKey(cacheKey)) {
      return _followStatusCache[cacheKey]!;
    }

    try {
      final followRef = FirebaseUtils.followersRef(
        targetUserId,
      ).child(currentUser.uid);

      final snapshot = await followRef.get();
      final isFollowing = snapshot.exists;

      // Cache the result
      _followStatusCache[cacheKey] = isFollowing;
      notifyListeners();

      return isFollowing;
    } catch (e) {
      print('Error checking follow status: $e');
      return false;
    }
  }

  // Follow a user
  Future<void> followUser(String targetUserId) async {
    final currentUser = _auth.currentUser;
    if (currentUser == null) return;

    try {
      // Add to target user's followers
      await FirebaseUtils.followersRef(targetUserId).child(currentUser.uid).set(
        {'uid': currentUser.uid, 'timestamp': ServerValue.timestamp},
      );

      // Add to current user's following
      await FirebaseUtils.followingRef(currentUser.uid).child(targetUserId).set(
        {'uid': targetUserId, 'timestamp': ServerValue.timestamp},
      );

      // Update cache
      final cacheKey = '${currentUser.uid}_$targetUserId';
      _followStatusCache[cacheKey] = true;

      // Clear count caches for both users
      _followerCountCache.remove(targetUserId);
      _followingCountCache.remove(currentUser.uid);

      notifyListeners();
    } catch (e) {
      print('Error following user: $e');
      rethrow;
    }
  }

  // Unfollow a user
  Future<void> unfollowUser(String targetUserId) async {
    final currentUser = _auth.currentUser;
    if (currentUser == null) return;

    try {
      // Remove from target user's followers
      await FirebaseUtils.followersRef(
        targetUserId,
      ).child(currentUser.uid).remove();

      // Remove from current user's following
      await FirebaseUtils.followingRef(
        currentUser.uid,
      ).child(targetUserId).remove();

      // Update cache
      final cacheKey = '${currentUser.uid}_$targetUserId';
      _followStatusCache[cacheKey] = false;

      // Clear count caches for both users
      _followerCountCache.remove(targetUserId);
      _followingCountCache.remove(currentUser.uid);

      notifyListeners();
    } catch (e) {
      print('Error unfollowing user: $e');
      rethrow;
    }
  }

  // Get follower count for a user
  Future<int> getFollowerCount(String userId) async {
    // Check cache first
    if (_followerCountCache.containsKey(userId)) {
      return _followerCountCache[userId]!;
    }

    try {
      final followersRef = FirebaseUtils.followersRef(userId);
      final snapshot = await followersRef.get();

      final count = snapshot.exists ? snapshot.children.length : 0;

      // Cache the result
      _followerCountCache[userId] = count;
      notifyListeners();

      return count;
    } catch (e) {
      print('Error getting follower count: $e');
      return 0;
    }
  }

  // Get following count for a user
  Future<int> getFollowingCount(String userId) async {
    // Check cache first
    if (_followingCountCache.containsKey(userId)) {
      return _followingCountCache[userId]!;
    }

    try {
      final followingRef = FirebaseUtils.followingRef(userId);
      final snapshot = await followingRef.get();

      final count = snapshot.exists ? snapshot.children.length : 0;

      // Cache the result
      _followingCountCache[userId] = count;
      notifyListeners();

      return count;
    } catch (e) {
      print('Error getting following count: $e');
      return 0;
    }
  }

  // Clear cache for a specific user (useful when refreshing)
  void clearCache(String userId) {
    _followerCountCache.remove(userId);
    _followingCountCache.remove(userId);

    // Remove any cached follow status involving this user
    _followStatusCache.removeWhere((key, value) => key.contains(userId));
  }
}
