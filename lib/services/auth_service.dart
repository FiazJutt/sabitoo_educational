// import 'package:email_auth/email_auth.dart';
// import 'package:email_otp/email_otp.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';


class AuthService{
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final DatabaseReference _databaseRef = FirebaseDatabase.instance.ref('UsersData');
  // Store the last reset email
  static String? _lastResetEmail;

  // // Email Auth instance
  // late EmailAuth emailAuth;
  // static String? _lastGeneratedOtp; // store email OTP temporarily
  // static String? _verificationId;   // store phone verification ID temporarily
  //
  // /// Initialize EmailAuth
  // void initializeEmailAuth() {
  //   emailAuth = EmailAuth(
  //     sessionName: "Sabitoo Password Reset",
  //   );
  // }
  //
  // /// Constructor
  // AuthService() {
  //   initializeEmailAuth();
  // }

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

      // Check if there's a pending password reset for this email
      await _checkAndUpdatePasswordReset(email, password);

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
            // .child(userCredential.user!.uid)
            .child(email.replaceAll('.', '_'))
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

      signOut();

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

      // Store reset request in RTDB with timestamp
      await _databaseRef
          .child('PendingPasswordResets')
          .child(email.replaceAll('.', '_')) // Firebase keys can't contain '.'
          .set({
        'email': email.trim(),
        'requestedAt': ServerValue.timestamp,
      });

    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    }
  }

  /// Update password in RTDB
  Future<void> _updatePasswordInRTDB(String email, String newPassword) async {
    try {
      await _databaseRef
          .child('UserAuthData')
          .child(email.replaceAll('.', '_'))
          .update({
        'password': newPassword,
        'passwordLastUpdated': ServerValue.timestamp,
      });
      print('Password updated in RTDB for: $email');
    } catch (e) {
      print('Error updating password in RTDB: $e');
    }
  }

  /// Check for pending reset and update password
  Future<void> _checkAndUpdatePasswordReset(String email, String password) async {
    try {
      String emailKey = email.replaceAll('.', '_');
      DataSnapshot snapshot = await _databaseRef
          .child('PendingPasswordResets')
          .child(emailKey)
          .get();

      if (snapshot.exists) {
        // There's a pending reset, update password in RTDB
        await _updatePasswordInRTDB(email, password);

        // Remove the pending reset request
        await _databaseRef
            .child('PendingPasswordResets')
            .child(emailKey)
            .remove();

        print('Password updated after reset for: $email');
      }
    } catch (e) {
      print('Error checking password reset: $e');
    }
  }

  // /// Send OTP via Email
  // Future<bool> sendOtp({
  //   required String recoveryAddress,
  //   required String code,
  //   required bool isEmail,
  // }) async {
  //   try {
  //     if (isEmail) {
  //       var success = await EmailOTP.sendOTP(email: recoveryAddress);
  //       if(success){
  //         print("OTP Sent");
  //       } else {
  //         print("OTP Not Sent");
  //       }
  //       return true;
  //     } else {
  //       // Phone flow: Firebase handles SMS OTP
  //       await _auth.verifyPhoneNumber(
  //         phoneNumber: recoveryAddress,
  //         verificationCompleted: (PhoneAuthCredential credential) async {
  //           await _auth.signInWithCredential(credential);
  //         },
  //         verificationFailed: (FirebaseAuthException e) {
  //           print("Phone verification failed: ${e.message}");
  //         },
  //         codeSent: (String verificationId, int? resendToken) {
  //           _verificationId = verificationId; // save for later
  //         },
  //         codeAutoRetrievalTimeout: (String verificationId) {
  //           _verificationId = verificationId;
  //         },
  //       );
  //       return true;
  //     }
  //   } catch (e) {
  //     print("Error sending verification code: $e");
  //     return false;
  //   }
  // }
  //
  // /// reset password
  // Future<void> resetPassword(String email, String newPassword) async {
  //   try {
  //     User? user = FirebaseAuth.instance.currentUser;
  //
  //     if (user != null) {
  //       await user.updatePassword(newPassword);
  //       // await admin.auth.updateuserpassword(user.uid, newPassword);
  //       await user.reload();
  //       print("Password updated successfully ");
  //
  //       await _databaseRef
  //           .child('UserAuthData')
  //           // .child(userInfo!.uid).update({
  //       .child(email).update({
  //         "password": newPassword,
  //         "updatedAt": DateTime.now().toIso8601String(),
  //       });
  //
  //       print("Password updated in Realtime DB ");
  //     } else {
  //       print("No user is signed in ");
  //     }
  //   } catch (e) {
  //     print("Error updating password: $e");
  //   }
  // }
  //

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