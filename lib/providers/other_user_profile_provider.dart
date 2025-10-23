import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/foundation.dart';

class OtherUserProfileProvider with ChangeNotifier {
  List<String> _teacherSubjects = [];
  List<String> _ptaActivities = [];
  List<String> _studentGoodSubjects = [];
  List<String> _studentHelpSubjects = [];
  bool _isLoading = false;
  String? _error;

  // Getters
  List<String> get teacherSubjects => _teacherSubjects;
  List<String> get ptaActivities => _ptaActivities;
  List<String> get studentGoodSubjects => _studentGoodSubjects;
  List<String> get studentHelpSubjects => _studentHelpSubjects;
  bool get isLoading => _isLoading;
  String? get error => _error;

  // Load user tags/subjects from Firebase
  Future<void> loadUserTags(String userId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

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
      _error = e.toString();
      print('Error loading user tags: $e');
      // Initialize empty lists on error
      _teacherSubjects = [];
      _ptaActivities = [];
      _studentGoodSubjects = [];
      _studentHelpSubjects = [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Clear profile data
  void clear() {
    _teacherSubjects = [];
    _ptaActivities = [];
    _studentGoodSubjects = [];
    _studentHelpSubjects = [];
    _isLoading = false;
    _error = null;
    notifyListeners();
  }
}
