import 'package:firebase_database/firebase_database.dart';
import 'package:sabitoo/models/share_contact.dart';

class ContactsService {
  static final FirebaseDatabase _db = FirebaseDatabase.instance;

  static DatabaseReference _ref(String userId) =>
      _db.ref('users/$userId/shareContacts');

  /// Seeds a list of demo contacts for the current user if the node is empty.
  static Future<void> seedDemoContacts({required String userId}) async {
    final ref = _ref(userId);
    final snap = await ref.limitToFirst(1).get();
    if (snap.exists) return;

    final demo = <ShareContact>[
      const ShareContact(id: 'u1', displayName: 'Sarah Johnson', isOnline: true),
      const ShareContact(id: 'u2', displayName: 'Alex Martin', isOnline: true),
      const ShareContact(id: 'u3', displayName: 'Priya Sharma'),
      const ShareContact(id: 'u4', displayName: 'Jean Dupont', isOnline: true),
      const ShareContact(id: 'u5', displayName: 'Amir Khan'),
    ];

    final Map<String, dynamic> data = {
      for (final c in demo) c.id: c.toMap(),
    };
    await ref.set(data);
  }

  static Future<List<ShareContact>> fetchContacts({required String userId}) async {
    final snap = await _ref(userId).get();
    if (!snap.exists || snap.value == null) return [];
    final map = Map<String, dynamic>.from(snap.value as Map);
    final list = map.values
        .map((e) => ShareContact.fromMap(Map<String, dynamic>.from(e as Map)))
        .toList();
    list.sort((a, b) => a.displayName.toLowerCase().compareTo(b.displayName.toLowerCase()));
    return list;
  }
}


