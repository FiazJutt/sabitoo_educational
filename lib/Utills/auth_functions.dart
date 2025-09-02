//
// import 'dart:math';
//
// import 'package:email_otp/email_otp.dart';
// import 'package:sabitoo/services/auth_service.dart';
//
// class AuthFunctions {
//   // Store OTP temporarily for verification
//   static String? _storedOtp;
//   static String? _recoveryAddress;
//   static bool _isEmailRecovery = false;
//
//   /// Generate 6-digit OTP
//   static String _generateSixDigitCode() {
//     Random random = Random();
//     int code = 100000 + random.nextInt(900000);
//     return code.toString();
//   }
//
//   /// Send verification code
//   static Future<bool> sendVerificationCode({
//     required String recoveryAddress,
//     required bool isEmail,
//   }) async {
//     try {
//       // Validate input
//       if (isEmail && (recoveryAddress.isEmpty || !RegExp(r'^[^@]+@[^@]+\.[^@]+').hasMatch(recoveryAddress))) {
//         return false;
//       } else if (!isEmail && (recoveryAddress.isEmpty || !RegExp(r'^\+?[0-9]{10,13}$').hasMatch(recoveryAddress))) {
//         return false;
//       }
//
//       String code = _generateSixDigitCode();
//
//       // Store OTP and recovery info for verification
//       _storedOtp = code;
//       _recoveryAddress = recoveryAddress;
//       _isEmailRecovery = isEmail;
//
//       bool success = await AuthService().sendOtp(
//           recoveryAddress: recoveryAddress,
//           code: code,
//           isEmail: isEmail
//       );
//
//       return success;
//     } catch (e) {
//       print('Error sending verification code: $e');
//       return false;
//     }
//   }
//
//   /// Verify code
//   static Future<bool> verifyCode({
//     required String code,
//     required bool isEmail,
//   }) async {
//     try {
//       if (isEmail) {
//         // Verify using email_otp package
//         return await EmailOTP.verifyOTP(otp: code);
//       } else {
//         String sentCode = '123456';
//         if (sentCode == code) {
//           print('Verification code successful');
//           return true;
//         } else {
//           print('Verification code failed');
//           return false;
//         }
//       }
//       // Return true if successful
//       return true;
//     } catch (e) {
//       print('Verification code failed: $e');
//       return false;
//     }
//   }
//
//
//   /// Resend verification code
//   static Future<bool> resendVerificationCode({
//     required String recoveryAddress,
//     required bool isEmail,
//   }) async {
//     return await sendVerificationCode(
//       recoveryAddress: recoveryAddress,
//       isEmail: isEmail,
//     );
//   }
// }