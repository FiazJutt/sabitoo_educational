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
    return p.subject.toLowerCase().contains(lc) ||
        p.content.toLowerCase().contains(lc) ||
        author.contains(lc);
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

  // Reactions state
  final Map<String, int> _upvoteCountByPost = {};
  final Map<String, int> _downvoteCountByPost = {};
  final Map<String, String?> _myReactionByPost = {}; // 'up' | 'down' | null
  final Map<String, StreamSubscription<DatabaseEvent>> _reactionSubs = {};

  int upvotesFor(String postId) => _upvoteCountByPost[postId] ?? 0;
  int downvotesFor(String postId) => _downvoteCountByPost[postId] ?? 0;
  String? myReactionFor(String postId) => _myReactionByPost[postId];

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
    _childAddedSub = _postsRef.orderByChild('createdAt').onChildAdded.listen((
      e,
    ) {
      final snap = e.snapshot;
      final post = Post.fromSnapshot(snap);
      _posts.insert(0, post);
      _ensureUserMetaListener(post.authorId);
      _ensureReactionsListener(post.id);
      notifyListeners();
    });
    // child changed
    _childChangedSub = _postsRef.onChildChanged.listen((e) {
      final updated = Post.fromSnapshot(e.snapshot);
      final idx = _posts.indexWhere((p) => p.id == updated.id);
      if (idx != -1) {
        _posts[idx] = updated;
        _ensureUserMetaListener(updated.authorId);
        _ensureReactionsListener(updated.id);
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

  void _ensureReactionsListener(String postId) {
    if (postId.isEmpty) return;
    if (_reactionSubs.containsKey(postId)) return;
    final ref = FirebaseUtils.reactionsRef(postId);
    final sub = ref.onValue.listen((event) {
      int up = 0;
      int down = 0;
      String? mine;
      final user = FirebaseAuth.instance.currentUser;
      final val = event.snapshot.value;
      if (val is Map) {
        val.forEach((key, v) {
          final m = (v as Map?) ?? {};
          final type = m['type']?.toString();
          if (type == 'up') up++;
          if (type == 'down') down++;
          if (user != null && key.toString() == user.uid) {
            mine = type;
          }
        });
      }
      _upvoteCountByPost[postId] = up;
      _downvoteCountByPost[postId] = down;
      _myReactionByPost[postId] = mine;
      notifyListeners();
    });
    _reactionSubs[postId] = sub;
  }

  Future<void> toggleUpvote(String postId) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;
    final ref = FirebaseUtils.reactionsRef(postId).child(user.uid);
    final current = _myReactionByPost[postId];
    if (current == 'up') {
      await ref.remove();
    } else {
      await ref.set({'type': 'up'});
    }
  }

  Future<void> toggleDownvote(String postId) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;
    final ref = FirebaseUtils.reactionsRef(postId).child(user.uid);
    final current = _myReactionByPost[postId];
    if (current == 'down') {
      await ref.remove();
    } else {
      await ref.set({'type': 'down'});
    }
  }

  // Add method to delete a post (with authorization check)
  Future<void> deletePost(String postId) async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) throw Exception('Not authenticated');

      // Get the post to check ownership
      final postRef = FirebaseUtils.postsRef().child(postId);
      final postSnapshot = await postRef.get();

      if (!postSnapshot.exists) {
        throw Exception('Post not found');
      }

      final postData = postSnapshot.value as Map?;
      final postAuthorId = postData?['authorId']?.toString();

      // Check if the current user is the author of the post
      if (postAuthorId != user.uid) {
        throw Exception('Not authorized to delete this post');
      }

      await FirebaseUtils.deletePost(postId);
      // Remove from local list
      _posts.removeWhere((post) => post.id == postId);
      notifyListeners();
    } catch (e) {
      print('Error deleting post: $e');
      rethrow;
    }
  }

  /// Fetch posts by a specific user
  Future<List<Post>> fetchPostsByUser(String userId) async {
    try {
      final snapshot = await _postsRef
          .orderByChild('authorId')
          .equalTo(userId)
          .get();

      final posts = <Post>[];
      if (snapshot.exists) {
        final data = snapshot.value as Map?;
        if (data != null) {
          data.forEach((key, value) {
            if (value is Map) {
              // Create a Post directly from the data
              final post = _createPostFromData(key, value);
              posts.add(post);
            }
          });
        }
      }

      // Sort by creation time, newest first
      posts.sort((a, b) => (b.createdAt ?? 0).compareTo(a.createdAt ?? 0));

      return posts;
    } catch (e) {
      // Return empty list on error
      return [];
    }
  }

  // Helper method to create a Post from raw data
  Post _createPostFromData(String id, Map<dynamic, dynamic> data) {
    String readString(String key) => (data[key] ?? '').toString();
    int? readInt(String key) {
      final v = data[key];
      if (v == null) return null;
      if (v is int) return v;
      return int.tryParse(v.toString());
    }

    return Post(
      id: id,
      authorId: readString('authorId'),
      authorName: data['authorName']?.toString(),
      authorRole: data['authorRole']?.toString(),
      authorSchool: data['authorSchool']?.toString(),
      category: readString('category'),
      subject: readString('subject'),
      content: readString('content'),
      createdAt: readInt('createdAt'),
      updatedAt: readInt('updatedAt'),
    );
  }
}
