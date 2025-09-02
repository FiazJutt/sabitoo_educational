import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:sabitoo/Utills/showToast.dart';
import 'package:sabitoo/Widgets/Auth/input_Fields.dart';
import 'package:sabitoo/screens/forgotPassword_screen.dart';
import 'package:sabitoo/screens/home_screen.dart';
import 'package:sabitoo/screens/signUp_screen.dart';
import 'package:easy_localization/easy_localization.dart';

import '../services/auth_service.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  /// Text Field Controller
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  final AuthService _authService = AuthService();

  bool isLoading = false;

  /// Function to handle user sign-in
  Future<void> signUserIn() async {
    if (emailController.text.isEmpty || passwordController.text.isEmpty) {
      showToast(context, "Please fill all fields",);
      return;
    }

    setState(() {
      isLoading = true;
    });

    try {
      await _authService.signInWithEmail(
        emailController.text,
        passwordController.text,
      );

      if (mounted) {
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (context) => HomeScreen()),
              (route) => false,
        );
      }
    } on FirebaseAuthException catch (e) {
      // Handle Firebase Auth exceptions
      showToast(context, e.message ?? "An error occurred", type: 'error');
      print(e);
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isFrench = context.locale.languageCode == 'fr';

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        elevation: 0,
        scrolledUnderElevation: 0,
        backgroundColor: Colors.white,

        actions: [
          /// Language Button
          Padding(
            padding: const EdgeInsets.only(right: 14),
            child: ElevatedButton(
              onPressed: () {
                context.setLocale(isFrench ? const Locale('en') : const Locale('fr'));
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Color(0xFF3F4FE2),
                minimumSize: Size(51, 32),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.all(Radius.circular(10)),
                ),
              ),
              child: Text(
                context.locale.languageCode.toUpperCase(),
                style: TextStyle(
                  color: Color(0xFFFFF8F8),
                  fontSize: 14,
                  fontFamily: 'Roboto',
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),

      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFFFFFFF), Color(0xFFFFFFFF)],
          ),
        ),

        child: Center(
          child: SafeArea(
            child: SingleChildScrollView(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    // height: 339, // Removed fixed height to allow content to define height
                    width: 299,
                    decoration: BoxDecoration(
                      color: Color(0xFFFFF8F8),
                      border: Border.all(
                        color: Color(0xFFD1D5DB),
                        width: 1,
                        strokeAlign: BorderSide.strokeAlignInside,
                      ),
                      borderRadius: BorderRadius.circular(10),
                    ),

                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24.0,
                        vertical: 22,
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          /// Texts
                          Text(
                            "login_title".tr(),
                            style: TextStyle(
                              color: Color(0xFF000000),
                              fontFamily: 'Roboto',
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SizedBox(height: 44),

                          /// Input Fields + Forgot Password
                          InputFields(
                            controller: emailController,
                            hintText: "email_hintText".tr(),
                          ),
                          SizedBox(height: 16),
                          InputFields(
                            controller: passwordController,
                            hintText: "password_hintText".tr(),
                            isPassword: true,
                          ),
                          SizedBox(height: 5),

                          Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              GestureDetector(
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) =>
                                          const ForgotPasswordScreen(),
                                    ), // Navigate to LoginScreen
                                  );
                                },
                                child: Text(
                                  "forgot_password_q".tr(),
                                  style: TextStyle(
                                    color: Color(0xFF2563EB),
                                    fontSize: 13,
                                    fontFamily: 'Roboto',
                                    fontWeight: FontWeight.normal,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 18),

                          /// Login Button
                          ElevatedButton(
                            onPressed: signUserIn,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF2563EB),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                              minimumSize: Size(250, 45),
                            ),
                            child: Text(
                              "btn_login".tr(),
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 13,
                                fontFamily: 'Roboto',
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          SizedBox(height: 15),

                          /// Dont have an account
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                              "no_account_q".tr(),
                                style: TextStyle(
                                  fontSize: 10,
                                  color: Colors.black,
                                ),
                              ),

                              /// Signup link
                              GestureDetector(
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) =>
                                          const SignUpScreen(),
                                    ), // Navigate to SignUpScreen
                                  );
                                },
                                child: Text(
                                  "btn_signup".tr(),
                                  style: TextStyle(
                                    fontSize: 10,
                                    color: Color(0xFF2563EB),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 15),

                          // Welcome message
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Container(
                                width: 8,
                                height: 8,
                                decoration: const BoxDecoration(
                                  color: Colors.black,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 4),
                              Text(
                                "welcome".tr(),
                                style: TextStyle(
                                  fontSize: 11,
                                  color: Colors.black,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
