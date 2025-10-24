import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/foundation.dart';
import 'package:sabitoo/providers/follow_provider.dart';
import 'package:sabitoo/providers/post_provider.dart';

class UserProfileProvider with ChangeNotifier {
  String? _userId;
  String? _userName;
  String? _userRole;
  String? _userSchool;
  String? _userPhotoUrl;
  String? _userEmail; // Add email field
  String? _userPhone; // Add phone field
  int _followerCount = 0;
  int _followingCount = 0;
  int _postCount = 0;
  bool _isLoading = false;
  String? _error;
  bool _isFollowing = false; // Track if current user is following this profile

  // Tags/Subjects data
  List<String> _teacherSubjects = [];
  List<String> _ptaActivities = [];
  List<String> _studentGoodSubjects = [];
  List<String> _studentHelpSubjects = [];

  // Getters
  String? get userId => _userId;
  String? get userName => _userName;
  String? get userRole => _userRole;
  String? get userSchool => _userSchool;
  String? get userPhotoUrl => _userPhotoUrl;
  String? get userEmail => _userEmail; // Add email getter
  String? get userPhone => _userPhone; // Add phone getter
  int get followerCount => _followerCount;
  int get followingCount => _followingCount;
  int get postCount => _postCount;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isFollowing => _isFollowing;

  // Tags getters
  List<String> get teacherSubjects => _teacherSubjects;
  List<String> get ptaActivities => _ptaActivities;
  List<String> get studentGoodSubjects => _studentGoodSubjects;
  List<String> get studentHelpSubjects => _studentHelpSubjects;

  // Load current user profile data
  Future<void> loadCurrentUserProfile() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      _error = 'User not authenticated';
      notifyListeners();
      return;
    }

    await loadUserProfile(user.uid);
    _isFollowing = false; // Can't follow yourself
    notifyListeners();
  }

  // Load any user profile data
  Future<void> loadUserProfile(String userId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      // Fetch user metadata
      final userData = await _fetchUserMetadata(userId);

      // Fetch counts
      final followProvider = FollowProvider();
      final postProvider = PostProvider();

      final followerCount = await followProvider.getFollowerCount(userId);
      final followingCount = await followProvider.getFollowingCount(userId);
      final posts = await postProvider.fetchPostsByUser(userId);

      // Check if current user is following this profile
      final currentUser = FirebaseAuth.instance.currentUser;
      bool isFollowing = false;
      if (currentUser != null && currentUser.uid != userId) {
        // Temporarily set the current user in FirebaseAuth to check follow status
        isFollowing = await followProvider.isFollowing(userId);
      }

      // Update state
      _userId = userId;
      _userName = userData['name'];
      _userRole = userData['role'];
      _userSchool = userData['school'];
      _userPhotoUrl = userData['photoUrl'];
      _userEmail = userData['email']; // Store email
      _userPhone = userData['phone']; // Store phone
      _followerCount = followerCount;
      _followingCount = followingCount;
      _postCount = posts.length;
      _isFollowing = isFollowing;

      // Load tags data
      await _loadUserTags(userId);
    } catch (e) {
      _error = e.toString();
      print('Error loading user profile: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Fetch user metadata from Firebase
  Future<Map<String, dynamic>> _fetchUserMetadata(String userId) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return {};

    try {
      // Try fetch additional author meta from RTDB saved during signup
      // Path aligns with AuthService: UsersData/UserAuthData/{emailKey}
      String emailKey = (user.email ?? user.uid).replaceAll('.', '_');
      final userSnap = await FirebaseDatabase.instance
          .ref('UsersData')
          .child('UserAuthData')
          .child(emailKey)
          .get();

      String? role;
      String? school;
      String? name = user.displayName;
      String? photoUrl = user.photoURL;
      String? email = user.email;
      String? phone;

      if (userSnap.exists) {
        final m = (userSnap.value as Map?) ?? {};
        role = m['role']?.toString();
        school = m['school']?.toString();
        name = m['name']?.toString() ?? name;
        email = m['email']?.toString() ?? email;
        phone = m['phoneNumber']?.toString();
      }

      // Also check UsersByUid for consistency
      final uidSnap = await FirebaseDatabase.instance
          .ref('UsersData')
          .child('UsersByUid')
          .child(userId)
          .get();

      if (uidSnap.exists) {
        final m = (uidSnap.value as Map?) ?? {};
        role = m['role']?.toString() ?? role;
        school = m['school']?.toString() ?? school;
        name = m['name']?.toString() ?? name;
        photoUrl = m['photoUrl']?.toString() ?? photoUrl;
      }

      return {
        'name': name,
        'role': role,
        'school': school,
        'photoUrl': photoUrl,
        'email': email,
        'phone': phone,
      };
    } catch (e) {
      print('Error fetching user metadata: $e');
      return {
        'name': user.displayName,
        'role': null,
        'school': null,
        'photoUrl': user.photoURL,
        'email': user.email,
        'phone': null,
      };
    }
  }

  // Load user tags/subjects from Firebase
  Future<void> _loadUserTags(String userId) async {
    try {
      final tagsRef = FirebaseDatabase.instance
          .ref('UsersData')
          .child('UserTags')
          .child(userId);

      final snapshot = await tagsRef.get();

      if (snapshot.exists) {
        final data = snapshot.value as Map?;

        // Load teacher subjects
        if (data?['teacherSubjects'] is List) {
          _teacherSubjects = List<String>.from(data!['teacherSubjects']);
        } else {
          _teacherSubjects = [];
        }

        // Load PTA activities
        if (data?['ptaActivities'] is List) {
          _ptaActivities = List<String>.from(data!['ptaActivities']);
        } else {
          _ptaActivities = [];
        }

        // Load student good subjects
        if (data?['studentGoodSubjects'] is List) {
          _studentGoodSubjects = List<String>.from(
            data!['studentGoodSubjects'],
          );
        } else {
          _studentGoodSubjects = [];
        }

        // Load student help subjects
        if (data?['studentHelpSubjects'] is List) {
          _studentHelpSubjects = List<String>.from(
            data!['studentHelpSubjects'],
          );
        } else {
          _studentHelpSubjects = [];
        }
      } else {
        // Initialize empty lists if no data exists
        _teacherSubjects = [];
        _ptaActivities = [];
        _studentGoodSubjects = [];
        _studentHelpSubjects = [];
      }
    } catch (e) {
      print('Error loading user tags: $e');
      // Initialize empty lists on error
      _teacherSubjects = [];
      _ptaActivities = [];
      _studentGoodSubjects = [];
      _studentHelpSubjects = [];
    }
  }

  // Update teacher subjects
  Future<void> updateTeacherSubjects(List<String> subjects) async {
    if (_userId == null) return;

    try {
      final tagsRef = FirebaseDatabase.instance
          .ref('UsersData')
          .child('UserTags')
          .child(_userId!);

      await tagsRef.update({
        'teacherSubjects': subjects,
        'updatedAt': ServerValue.timestamp,
      });

      _teacherSubjects = List.from(subjects);
      notifyListeners();
    } catch (e) {
      print('Error updating teacher subjects: $e');
      rethrow;
    }
  }

  // Update PTA activities
  Future<void> updatePtaActivities(List<String> activities) async {
    if (_userId == null) return;

    try {
      final tagsRef = FirebaseDatabase.instance
          .ref('UsersData')
          .child('UserTags')
          .child(_userId!);

      await tagsRef.update({
        'ptaActivities': activities,
        'updatedAt': ServerValue.timestamp,
      });

      _ptaActivities = List.from(activities);
      notifyListeners();
    } catch (e) {
      print('Error updating PTA activities: $e');
      rethrow;
    }
  }

  // Update student good subjects
  Future<void> updateStudentGoodSubjects(List<String> subjects) async {
    if (_userId == null) return;

    try {
      final tagsRef = FirebaseDatabase.instance
          .ref('UsersData')
          .child('UserTags')
          .child(_userId!);

      await tagsRef.update({
        'studentGoodSubjects': subjects,
        'updatedAt': ServerValue.timestamp,
      });

      _studentGoodSubjects = List.from(subjects);
      notifyListeners();
    } catch (e) {
      print('Error updating student good subjects: $e');
      rethrow;
    }
  }

  // Update student help subjects
  Future<void> updateStudentHelpSubjects(List<String> subjects) async {
    if (_userId == null) return;

    try {
      final tagsRef = FirebaseDatabase.instance
          .ref('UsersData')
          .child('UserTags')
          .child(_userId!);

      await tagsRef.update({
        'studentHelpSubjects': subjects,
        'updatedAt': ServerValue.timestamp,
      });

      _studentHelpSubjects = List.from(subjects);
      notifyListeners();
    } catch (e) {
      print('Error updating student help subjects: $e');
      rethrow;
    }
  }

  // Update user name
  Future<void> updateUserName(String name) async {
    if (_userId == null) return;

    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) return;

      // Update display name in Firebase Auth
      await user.updateDisplayName(name);

      // Update name in UserAuthData
      String emailKey = (user.email ?? user.uid).replaceAll('.', '_');
      await FirebaseDatabase.instance
          .ref('UsersData')
          .child('UserAuthData')
          .child(emailKey)
          .update({
        'name': name,
        'updatedAt': ServerValue.timestamp,
      });

      // Update name in UsersByUid
      await FirebaseDatabase.instance
          .ref('UsersData')
          .child('UsersByUid')
          .child(_userId!)
          .update({
        'name': name,
        'updatedAt': ServerValue.timestamp,
      });

      _userName = name;
      notifyListeners();
    } catch (e) {
      print('Error updating user name: $e');
      rethrow;
    }
  }

  // Toggle follow status
  Future<void> toggleFollow() async {
    final currentUser = FirebaseAuth.instance.currentUser;
    if (currentUser == null || _userId == null) return;

    try {
      final followProvider = FollowProvider();

      if (_isFollowing) {
        await followProvider.unfollowUser(_userId!);
        _followerCount--;
      } else {
        await followProvider.followUser(_userId!);
        _followerCount++;
      }

      _isFollowing = !_isFollowing;
      notifyListeners();
    } catch (e) {
      print('Error toggling follow status: $e');
    }
  }

  // Refresh profile data
  Future<void> refresh() async {
    if (_userId != null) {
      await loadUserProfile(_userId!);
    }
  }

  // Clear profile data
  void clear() {
    _userId = null;
    _userName = null;
    _userRole = null;
    _userSchool = null;
    _userPhotoUrl = null;
    _followerCount = 0;
    _followingCount = 0;
    _postCount = 0;
    _isLoading = false;
    _error = null;
    _isFollowing = false;
    _teacherSubjects = [];
    _ptaActivities = [];
    _studentGoodSubjects = [];
    _studentHelpSubjects = [];
    notifyListeners();
  }
}
