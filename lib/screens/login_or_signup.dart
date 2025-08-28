import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:sabitoo/screens/login_screen.dart';
import 'package:sabitoo/screens/signUp_screen.dart';

class LoginOrSignupScreen extends StatefulWidget {
  const LoginOrSignupScreen({super.key});

  @override
  State<LoginOrSignupScreen> createState() => _LoginOrSignupScreenState();
}

class _LoginOrSignupScreenState extends State<LoginOrSignupScreen> {
  /// Language state
  // bool _isFrench = false;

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
                    height: 339,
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
                      padding: const EdgeInsets.symmetric(horizontal: 22.0),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          /// Texts
                          Text(
                            "app_name".tr(),
                            style: TextStyle(
                              color: Color(0xFF000000),
                              fontFamily: 'Roboto',
                              fontSize: 32,
                              fontWeight: FontWeight.bold,
                            ),
                          ),

                          Text(
                            "welcome".tr(),
                            style: TextStyle(
                              color: Color(0xFF2563EB),
                              fontFamily: 'Roboto',
                              fontSize: 20,
                              fontWeight: FontWeight.w400,
                            ),
                          ),

                          Text(
                            "connect_learn_share".tr(),
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Color(0xFF4B5563),
                              fontFamily: 'Roboto',
                              fontSize: 13,
                              fontWeight: FontWeight.normal,
                            ),
                          ),
                          SizedBox(height: 39),

                          /// SignUp Button
                          ElevatedButton(
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => const SignUpScreen(),
                                ),
                              );
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF2563EB),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                              minimumSize: Size(250, 45),
                            ),
                            child: Text(
                              "btn_signup".tr(),
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 13,
                                fontFamily: 'Roboto',
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          SizedBox(height: 15),

                          /// Login Button
                          OutlinedButton(
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => const LoginScreen(),
                                ),
                              );
                            },
                            style: OutlinedButton.styleFrom(
                              minimumSize: Size(250, 45),
                              backgroundColor: const Color(0xFFFFF8F8),
                              side: BorderSide(
                                color: Color(0xFF2563EB),
                                width: 1,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            child: Text(
                              "btn_login".tr(),
                              style: TextStyle(
                                color: Color(0xFF2563EB),
                                fontSize: 13,
                                fontFamily: 'Roboto',
                                fontWeight: FontWeight.bold,
                              ),
                            ),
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
