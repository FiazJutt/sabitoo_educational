
class AuthFunctions {
  /// Send verification code
  static Future<bool> sendVerificationCode({
    required String recoveryAddress,
    required bool isEmail,
  }) async {
    try {
      // Validate input
      if (isEmail && (recoveryAddress.isEmpty || !RegExp(r'^[^@]+@[^@]+\.[^@]+').hasMatch(recoveryAddress))) {
        return false;
      } else if (!isEmail && (recoveryAddress.isEmpty || !RegExp(r'^\+?[0-9]{10,13}$').hasMatch(recoveryAddress))) {
        return false;
      }

      // Simulate API call to send code
      await Future.delayed(const Duration(seconds: 2));

      // Return true if successful
      return true;
    } catch (e) {
      print('Error sending verification code: $e');
      return false;
    }
  }

  /// Verify code
  static Future<bool> verifyCode({
    required String code,
  }) async {
    try {

      String sentCode = '123456';
      if (sentCode == code) {
        print('Verification code successful');
        return true;
      }else{
        print('Verification code failed');
        return false;
      }

      // Return true if successful
      return true;
    } catch (e) {
      print('Verification code failed: $e');
      return false;
    }
  }


  /// Resend verification code
  static Future<bool> resendVerificationCode({
    required String recoveryAddress,
    required bool isEmail,
  }) async {
    // This can use the same logic as sendVerificationCode
    // or have different implementation if needed
    return await sendVerificationCode(
      recoveryAddress: recoveryAddress,
      isEmail: isEmail,
    );
  }
}