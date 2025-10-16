import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:sabitoo/models/share_contact.dart';
import 'package:sabitoo/models/user_meta.dart';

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
      const ShareContact(
        id: 'u1',
        displayName: 'Sarah Johnson',
        isOnline: true,
        role: 'Student',
        school: 'Harvard University',
      ),
      const ShareContact(
        id: 'u2',
        displayName: 'Alex Martin',
        isOnline: true,
        role: 'Teacher',
        school: 'MIT',
      ),
      const ShareContact(
        id: 'u3',
        displayName: 'Priya Sharma',
        role: 'Student',
        school: 'Stanford University',
      ),
      const ShareContact(
        id: 'u4',
        displayName: 'Jean Dupont',
        isOnline: true,
        role: 'Professor',
        school: 'Sorbonne University',
      ),
      const ShareContact(
        id: 'u5',
        displayName: 'Amir Khan',
        role: 'Student',
        school: 'Cambridge University',
      ),
    ];

    final Map<String, dynamic> data = {for (final c in demo) c.id: c.toMap()};
    await ref.set(data);
  }

  static Future<List<ShareContact>> fetchContacts({
    required String userId,
  }) async {
    final snap = await _ref(userId).get();
    if (!snap.exists || snap.value == null) return [];
    final map = Map<String, dynamic>.from(snap.value as Map);
    final list = map.values
        .map((e) => ShareContact.fromMap(Map<String, dynamic>.from(e as Map)))
        .toList();
    list.sort(
      (a, b) =>
          a.displayName.toLowerCase().compareTo(b.displayName.toLowerCase()),
    );
    return list;
  }

  /// Fetch real user contacts from the database
  static Future<List<ShareContact>> fetchRealUserContacts() async {
    final currentUser = FirebaseAuth.instance.currentUser;
    if (currentUser == null) return [];

    final List<ShareContact> contacts = [];

    try {
      // Fetch all users from the UsersData/UsersByUid path
      final usersRef = _db.ref('UsersData').child('UsersByUid');
      final snapshot = await usersRef.get();

      if (snapshot.exists && snapshot.value != null) {
        final usersMap = Map<String, dynamic>.from(snapshot.value as Map);

        for (var entry in usersMap.entries) {
          final uid = entry.key;
          // Skip the current user
          if (uid == currentUser.uid) continue;

          final userData = Map<String, dynamic>.from(entry.value as Map);
          final userMeta = UserMeta.fromMap(uid, userData);

          // Also fetch additional user data from UserAuthData
          String emailKey = (userMeta.uid).replaceAll('.', '_');
          final userAuthSnap = await _db
              .ref('UsersData')
              .child('UserAuthData')
              .child(emailKey)
              .get();

          String? role;
          String? school;
          if (userAuthSnap.exists) {
            final authData = Map<String, dynamic>.from(
              userAuthSnap.value as Map,
            );
            role = authData['role']?.toString();
            school = authData['school']?.toString();
          }

          // Create a ShareContact from UserMeta
          final contact = ShareContact(
            id: uid,
            displayName: userMeta.name ?? 'Unknown User',
            isOnline: false, // We don't have online status in this data
            avatarUrl: userMeta.photoUrl,
            role: role,
            school: school,
          );

          contacts.add(contact);
        }
      }

      // Sort contacts alphabetically
      contacts.sort(
        (a, b) =>
            a.displayName.toLowerCase().compareTo(b.displayName.toLowerCase()),
      );
    } catch (e) {
      print('Error fetching real user contacts: $e');
    }

    return contacts;
  }
}
