import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';


class AuthService{
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final DatabaseReference _databaseRef = FirebaseDatabase.instance.ref('UsersData');


  /// Get User Information like name, profile pic and email etc.
  final userInfo = FirebaseAuth.instance.currentUser;

  /// Sign in with Email and Password
  Future<UserCredential> signInWithEmail(String email, String password) async {
    try {
      if (email.isEmpty || password.isEmpty) {
        throw FirebaseAuthException(
          code: 'invalid-argument',
          message: 'Please fill in all fields',
        );
      }

      final userCredential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      return userCredential;
    } catch (e) {
      _handleAuthException(e);
      rethrow;
    }
  }

  /// Sign up with Email and Password
  Future<UserCredential> signUpWithEmail(String name, String email, String password, String phoneNumber, String userRole, String school) async {
    try {
      if (name.isEmpty || email.isEmpty || password.isEmpty || phoneNumber.isEmpty || userRole.isEmpty || school.isEmpty) {
        throw FirebaseAuthException(
          code: 'invalid-argument',
          message: 'Please fill in all fields',
        );
      }

      // Create user with email and password
      final userCredential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      // Update user profile with name
      await userCredential.user?.updateDisplayName(name);

      // Save user data to Realtime Database
      if (userCredential.user != null) {
        await _databaseRef
            .child('UserAuthData')
            .child(userCredential.user!.uid)
            .set({
          'name': name,
          'email': email,
          'password': password,
          'phoneNumber': phoneNumber,
          'role': userRole,
          'school': school,
          'uid': userCredential.user!.uid,
          'generateduid': DateTime.now().microsecondsSinceEpoch,
        });
      }

      return userCredential;
    } catch (e) {
      _handleAuthException(e);
      rethrow;
    }
  }

  /// Sign Out
  Future<void> signOut() async {
    try {
      await Future.wait([
        _auth.signOut(),
      ]);
    } catch (e) {
      throw Exception('Failed to sign out: $e');
    }
  }

  /// Reset Password
  Future<void> resetPassword(String email) async {
    try {
      if (email.isEmpty) {
        throw FirebaseAuthException(
          code: 'invalid-email',
          message: 'Please enter your email.',
        );
      }
      await _auth.sendPasswordResetEmail(email: email.trim());
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    }
  }

  /// Delete Account
  Future<void> deleteAccount() async {
    try {
      if (userInfo == null) {
        throw FirebaseAuthException(
          code: 'no-user',
          message: 'No user is currently signed in.',
        );
      }

      // Delete user data from Realtime Database
      // await _databaseRef.child('UserAuthData').child(userInfo!.uid).remove();

      // Delete the user account
      await userInfo?.delete();
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    }
  }

  /// Handle Firebase Auth Exceptions
  FirebaseAuthException _handleAuthException(dynamic e) {
    if (e is FirebaseAuthException) {
      switch (e.code) {
        case 'email-already-in-use':
          throw FirebaseAuthException(
            code: e.code,
            message: 'This email is already registered',
          );
        case 'invalid-email':
          throw FirebaseAuthException(
            code: e.code,
            message: 'Please enter a valid email address',
          );
        case 'operation-not-allowed':
          throw FirebaseAuthException(
            code: e.code,
            message: 'Email/password accounts are not enabled',
          );
        case 'weak-password':
          throw FirebaseAuthException(
            code: e.code,
            message: 'Please enter a stronger password',
          );
        case 'user-disabled':
          throw FirebaseAuthException(
            code: e.code,
            message: 'This account has been disabled',
          );
        case 'user-not-found':
          throw FirebaseAuthException(
            code: e.code,
            message: 'No account found with this email',
          );
        case 'wrong-password':
          throw FirebaseAuthException(
            code: e.code,
            message: 'Incorrect password',
          );
        case 'email-not-verified':
          throw FirebaseAuthException(
            code: e.code,
            message: 'Please verify your email before signing in',
          );
        default:
          throw FirebaseAuthException(
            code: e.code,
            message: e.message ?? 'An error occurred',
          );
      }
    }
    throw e;
  }
}