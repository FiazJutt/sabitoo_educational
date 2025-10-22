import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/widgets.dart';
import 'package:easy_localization/easy_localization.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final DatabaseReference _databaseRef =
  FirebaseDatabase.instance.ref('UsersData');

  /// Get User Information like name, otherUserProfile pic and email etc.
  final userInfo = FirebaseAuth.instance.currentUser;

  /// Sign in with Email and Password
  Future<UserCredential> signInWithEmail(String email, String password,
      BuildContext context) async {
    try {
      final userCredential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      // Check if there's a pending password reset for this email
      await _checkAndUpdatePasswordReset(email, password);

      return userCredential;
    } catch (e) {
      final message = _handleAuthException(e, context);
      throw Exception(
          message); // throw as normal exception with correct message
    }
  }

  /// Sign up with Email and Password
  Future<UserCredential> signUpWithEmail(String name,
      String email,
      String password,
      String phoneNumber,
      String userRole,
      String school,
      BuildContext context,) async {
    try {
      final userCredential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      await userCredential.user?.updateDisplayName(name);

      if (userCredential.user != null) {
        await _databaseRef
            .child('UserAuthData')
            .child(email.replaceAll('.', '_'))
            .set({
          'name': name,
          'email': email,
          'password': password,
          'phoneNumber': phoneNumber,
          'role': userRole,
          'school': school,
          'uid': userCredential.user!.uid,
          'generateduid': DateTime
              .now()
              .microsecondsSinceEpoch,
        });
      }

      await signOut();

      return userCredential;
    } catch (e) {
      final message = _handleAuthException(e, context);
      throw Exception(
          message); // throw as normal exception with correct message
    }
  }

  /// Sign Out
  Future<void> signOut() async {
    try {
      await _auth.signOut();
    } catch (e) {
      throw Exception('Failed to sign out: $e');
    }
  }

  /// Reset Password
  Future<void> resetPassword(String email, BuildContext context) async {
    try {
      await _auth.sendPasswordResetEmail(email: email.trim());

      await _databaseRef
          .child('PendingPasswordResets')
          .child(email.replaceAll('.', '_'))
          .set({
        'email': email.trim(),
        'requestedAt': ServerValue.timestamp,
      });
    } catch (e) {
      final message = _handleAuthException(e, context);
      throw Exception(
          message); // throw as normal exception with correct message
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
    } catch (e) {
      debugPrint('Error updating password in RTDB: $e');
    }
  }

  /// Check for pending reset and update password
  Future<void> _checkAndUpdatePasswordReset(String email,
      String password) async {
    try {
      String emailKey = email.replaceAll('.', '_');
      DataSnapshot snapshot =
      await _databaseRef.child('PendingPasswordResets').child(emailKey).get();

      if (snapshot.exists) {
        await _updatePasswordInRTDB(email, password);

        await _databaseRef
            .child('PendingPasswordResets')
            .child(emailKey)
            .remove();
      }
    } catch (e) {
      debugPrint('Error checking password reset: $e');
    }
  }


  /// Handle Firebase Auth Exceptions
  FirebaseAuthException _handleAuthException(dynamic e, BuildContext context) {
    final isFrench = context.locale.languageCode == 'fr';

    String defaultMessageEn = 'An error occurred';
    String defaultMessageFr = 'Une erreur s\'est produite';

    if (e is FirebaseAuthException) {
      String message;
      switch (e.code) {
        case 'email-already-in-use':
          message = isFrench
              ? 'Cet e-mail est déjà enregistré'
              : 'This email is already registered';
          break;
        case 'invalid-email':
          message = isFrench
              ? 'Veuillez saisir une adresse e-mail valide'
              : 'Please enter a valid email address';
          break;
        case 'operation-not-allowed':
          message = isFrench
              ? 'Les comptes e-mail/mot de passe ne sont pas activés'
              : 'Email/password accounts are not enabled';
          break;
        // case 'weak-password':
        //   message = isFrench
        //       ? 'Veuillez saisir un mot de passe plus fort'
        //       : 'Please enter a stronger password';
        //   break;
        case 'user-disabled':
          message = isFrench
              ? 'Ce compte a été désactivé'
              : 'This account has been disabled';
          break;
        case 'user-not-found':
          message = isFrench
              ? 'Aucun compte trouvé avec cet e-mail'
              : 'No account found with this email';
          break;
        case 'wrong-password':
          message = isFrench
              ? 'Mot de passe incorrect'
              : 'Incorrect password';
          break;
        case 'email-not-verified':
          message = isFrench
              ? 'Veuillez vérifier votre e-mail avant de vous connecter'
              : 'Please verify your email before signing in';
          break;
        case 'too-many-requests':
          message = isFrench
              ? 'Trop de tentatives. Veuillez réessayer plus tard.'
              : 'Too many requests. Please try again later.';
          break;
        case 'network-request-failed':
          message = isFrench
              ? 'Erreur réseau. Veuillez vérifier votre connexion Internet.'
              : 'Network error. Please check your internet connection.';
          break;
        case 'requires-recent-login':
          message = isFrench
              ? 'Veuillez vous reconnecter avant de réessayer.'
              : 'Please sign in again before retrying.';
          break;
        default:
          // Handle complex password validation messages from Firebase
          String frPasswordBase = 'Le mot de passe doit comporter au moins 8 caractères';
          String enPasswordBase = 'Password should be at least 8 characters';
          String frUpperCase = 'Le mot de passe doit contenir une majuscule';
          String enUpperCase = 'Password must contain an upper case character';
          String frNumeric = 'Le mot de passe doit contenir un chiffre';
          String enNumeric = 'Password must contain a numeric character';
          String frSpecial = 'Le mot de passe doit contenir un caractère spécial';
          String enSpecial = 'Password must contain a Special character';

          if (e.message != null) {
            String firebaseMessage = e.message!;
            List<String> enMessages = [];
            List<String> frMessages = [];

            if (firebaseMessage.contains('Password must contain at least 8 characters')) {
              enMessages.add(enPasswordBase);
              frMessages.add(frPasswordBase);
            }
            if (firebaseMessage.contains('Password must contain an upper case character')) {
              enMessages.add(enUpperCase);
              frMessages.add(frUpperCase);
            }
            if (firebaseMessage.contains('Password must contain a numeric character')) {
              enMessages.add(enNumeric);
              frMessages.add(frNumeric);
            }
            if (firebaseMessage.contains('Password must contain a non-alphanumeric character')) {
              enMessages.add(enSpecial);
              frMessages.add(frSpecial);
            }

            if (enMessages.isNotEmpty) {
              message = isFrench ? frMessages.join(', \n') : enMessages.join(', \n');
            } else {
              // Fallback for other Firebase specific messages not fitting the pattern
              message = e.message ?? (isFrench ? defaultMessageFr : defaultMessageEn);
            }
          } else {
            message = isFrench ? defaultMessageFr : defaultMessageEn;
          }

      }
      throw FirebaseAuthException(code: e.code, message: message);
    }
    throw e;
  }
}