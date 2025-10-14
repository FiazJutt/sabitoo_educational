import 'package:flutter/foundation.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';

class PaymentProvider extends ChangeNotifier {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final DatabaseReference _root = FirebaseDatabase.instance.ref('UsersData');

  DatabaseReference _paymentsRefFor(String uid) => _root.child('Payments').child(uid);
  DatabaseReference _badgesRefFor(String uid) => _root.child('Badges').child(uid);
  DatabaseReference _statusIndexRefFor(String uid) => _root.child('PaymentIndexByStatus').child(uid);

  Future<String> createPendingPayment({
    required String badgeTitle,
    required int amountCents,
    required String currency,
    required String method,
  }) async {
    final user = _auth.currentUser;
    if (user == null) throw Exception('Not authenticated');
    final ref = _paymentsRefFor(user.uid).push();
    await ref.set({
      'badgeTitle': badgeTitle,
      'amountCents': amountCents,
      'currency': currency,
      'method': method,
      'status': 'pending',
      'createdAt': ServerValue.timestamp,
      'updatedAt': ServerValue.timestamp,
    });
    // index
    await _setStatusIndex(uid: user.uid, paymentId: ref.key!, status: 'pending');
    return ref.key!;
  }

  Future<void> markSuccess({required String paymentId, required String badgeKey}) async {
    final user = _auth.currentUser;
    if (user == null) throw Exception('Not authenticated');
    final uid = user.uid;
    final paymentRef = _paymentsRefFor(uid).child(paymentId);
    await paymentRef.update({
      'status': 'success',
      'updatedAt': ServerValue.timestamp,
    });
    await _moveStatusIndex(uid: uid, paymentId: paymentId, from: 'pending', to: 'success');
    await _badgesRefFor(uid).child(badgeKey).set({
      'owned': true,
      'sourcePaymentId': paymentId,
      'purchasedAt': ServerValue.timestamp,
    });
    notifyListeners();
  }

  Future<void> markFailed({required String paymentId}) async {
    final user = _auth.currentUser;
    if (user == null) throw Exception('Not authenticated');
    final uid = user.uid;
    final paymentRef = _paymentsRefFor(uid).child(paymentId);
    await paymentRef.update({
      'status': 'failed',
      'updatedAt': ServerValue.timestamp,
    });
    await _moveStatusIndex(uid: uid, paymentId: paymentId, from: 'pending', to: 'failed');
    notifyListeners();
  }

  Future<void> _setStatusIndex({required String uid, required String paymentId, required String status}) async {
    await _statusIndexRefFor(uid).child(status).child(paymentId).set(true);
  }

  Future<void> _moveStatusIndex({required String uid, required String paymentId, required String from, required String to}) async {
    final ref = _statusIndexRefFor(uid);
    await ref.child(from).child(paymentId).remove();
    await ref.child(to).child(paymentId).set(true);
  }
}
