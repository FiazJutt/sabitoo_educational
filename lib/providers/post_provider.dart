import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/foundation.dart';

import '../models/post.dart';
import '../models/user_meta.dart';
import '../services/firebase_utils.dart';

class PostProvider extends ChangeNotifier {
  final List<Post> _posts = [];
  List<Post> get posts => List.unmodifiable(_posts);

  // Live user meta cache by uid for dynamic display
  final Map<String, UserMeta> _userMetaByUid = {};
  Map<String, UserMeta> get userMetaByUid => _userMetaByUid;


  String _query = '';
  String get query => _query;
  set query(String value) {
    _query = value.trim();
    notifyListeners();
  }

  // Search helpers kept separate from UI
  bool _matchesQuery(Post p, String q, UserMeta? meta) {
    if (q.isEmpty) return true;
    final lc = q.toLowerCase();
    final author = (meta?.name ?? p.authorName ?? '').toLowerCase();
    return p.subject.toLowerCase().contains(lc)
        || p.content.toLowerCase().contains(lc)
        || author.contains(lc);
  }

  List<Post> filterByCategory(String categoryKey, Map<String, UserMeta> meta) {
    final q = _query;
    return _posts
        .where((p) => p.category == categoryKey)
        .where((p) => _matchesQuery(p, q, meta[p.authorId]))
        .toList();
  }

  List<Post> searchAll(Map<String, UserMeta> meta) {
    final q = _query;
    if (q.isEmpty) return List.unmodifiable(_posts);
    return _posts.where((p) => _matchesQuery(p, q, meta[p.authorId])).toList();
  }

  bool creating = false;
  String? error;

  StreamSubscription<DatabaseEvent>? _childAddedSub;
  StreamSubscription<DatabaseEvent>? _childChangedSub;
  StreamSubscription<DatabaseEvent>? _childRemovedSub;
  final Map<String, StreamSubscription<DatabaseEvent>> _userMetaSubs = {};

  DatabaseReference get _postsRef => FirebaseUtils.postsRef();

  Future<void> createPost({
    required String category,
    required String subject,
    required String content,
  }) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      error = 'Not authenticated';
      notifyListeners();
      return;
    }
    if (content.trim().isEmpty) {
      error = 'Please enter some content';
      notifyListeners();
      return;
    }

    creating = true;
    error = null;
    notifyListeners();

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
      if (userSnap.exists) {
        final m = (userSnap.value as Map?) ?? {};
        role = m['role']?.toString();
        school = m['school']?.toString();
      }

      final data = {
        'authorId': user.uid,
        'authorName': user.displayName,
        'authorRole': role,
        'authorSchool': school,
        'category': category,
        'subject': subject,
        'content': content.trim(),
      };
      final id = await FirebaseUtils.create(_postsRef, data);

      // Ensure UsersByUid mirror exists/updates for live metadata lookups
      await FirebaseDatabase.instance
          .ref('UsersData')
          .child('UsersByUid')
          .child(user.uid)
          .update({
        'name': user.displayName,
        'role': role,
        'school': school,
        'photoUrl': user.photoURL,
      });
      // Optimistic update will come via listener shortly; no need to add immediately
      creating = false;
      notifyListeners();
    } catch (e) {
      creating = false;
      error = e.toString();
      notifyListeners();
    }
  }

  void listenFeed() {
    // Clear and re-subscribe
    _posts.clear();
    _childAddedSub?.cancel();
    _childChangedSub?.cancel();
    _childRemovedSub?.cancel();

    // child added
    _childAddedSub = _postsRef.orderByChild('createdAt').onChildAdded.listen((e) {
      final snap = e.snapshot;
      final post = Post.fromSnapshot(snap);
      _posts.insert(0, post);
      _ensureUserMetaListener(post.authorId);
      notifyListeners();
    });
    // child changed
    _childChangedSub = _postsRef.onChildChanged.listen((e) {
      final updated = Post.fromSnapshot(e.snapshot);
      final idx = _posts.indexWhere((p) => p.id == updated.id);
      if (idx != -1) {
        _posts[idx] = updated;
        _ensureUserMetaListener(updated.authorId);
        notifyListeners();
      }
    });
    // child removed
    _childRemovedSub = _postsRef.onChildRemoved.listen((e) {
      _posts.removeWhere((p) => p.id == e.snapshot.key);
      notifyListeners();
    });
  }

  void _ensureUserMetaListener(String uid) {
    if (uid.isEmpty) return;
    if (_userMetaSubs.containsKey(uid)) return;
    final ref = FirebaseDatabase.instance
        .ref('UsersData')
        .child('UsersByUid')
        .child(uid);
    final sub = ref.onValue.listen((event) {
      final map = (event.snapshot.value as Map?) ?? {};
      _userMetaByUid[uid] = UserMeta.fromMap(uid, map);
      notifyListeners();
    });
    _userMetaSubs[uid] = sub;
  }

  @override
  void dispose() {
    _childAddedSub?.cancel();
    _childChangedSub?.cancel();
    _childRemovedSub?.cancel();
    for (final s in _userMetaSubs.values) {
      s.cancel();
    }
    _userMetaSubs.clear();
    super.dispose();
  }
}


