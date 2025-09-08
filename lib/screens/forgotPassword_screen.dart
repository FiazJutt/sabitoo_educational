import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:sabitoo/Widgets/Auth/input_Fields.dart';
// import 'package:sabitoo/screens/code_screen.dart';
import 'package:sabitoo/screens/login_screen.dart';
import 'package:sabitoo/services/auth_service.dart';
import 'package:sabitoo/Widgets/primary_button.dart';
// import '../Utills/auth_functions.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  /// Text Field Controller
  final TextEditingController emailController = TextEditingController();
  final TextEditingController phoneNumberController = TextEditingController();
  AuthService _authService = AuthService();

  /// Toggle State
  bool _isEmailSelected = true; // Default to Email

  /// Loading State
  bool _isLoading = false;

  // /// Function to send code
  // Future<void> _sendCode() async {
  //   final enteredEmail = emailController.text;
  //   final enteredPhoneNumber = phoneNumberController.text;
  //   var recoveryAddress = _isEmailSelected ? enteredEmail : enteredPhoneNumber;
  //
  //   setState(() {
  //     _isLoading = true;
  //   });
  //
  //   bool success = await AuthFunctions.sendVerificationCode(
  //     recoveryAddress: recoveryAddress,
  //     isEmail: _isEmailSelected,
  //   );
  //
  //   if (success && mounted) {
  //     Navigator.push(
  //         context, MaterialPageRoute(builder: (context) => CodeScreen(email: recoveryAddress, isEmail: _isEmailSelected)));
  //   }
  //
  //   // await _authService.resetPasswordvialink(recoveryAddress);
  //   // if(mounted){
  //   //   Navigator.push(
  //   //       context, MaterialPageRoute(builder: (context) => LoginScreen()));
  //   // }
  //
  //   setState(() {
  //     _isLoading = false;
  //   });
  // }

  @override
  Widget build(BuildContext context) {
    final isFrench = context.locale.languageCode == 'fr';

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        elevation: 0,
        scrolledUnderElevation: 0,
        backgroundColor: Colors.white,

        leadingWidth: 120,
        leading: Padding(
          padding: const EdgeInsets.only(left: 8.0),
          child: TextButton.icon(
            onPressed: () => Navigator.pop(context),
            icon: Icon(Icons.arrow_back, color: Colors.black, size: 14),
            label: Text(
              'back_btn'.tr(),
              style: TextStyle(
                color: Colors.black,
                fontFamily: 'Roboto',
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
        actions: [
          /// Language Button
          Padding(
            padding: const EdgeInsets.only(right: 14),
            child: ElevatedButton(
              onPressed: () {
                context.setLocale(
                  isFrench ? const Locale('en') : const Locale('fr'),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Color(0xFF2563EE),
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
                      padding: const EdgeInsets.symmetric(horizontal: 24.0),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          SizedBox(height: 19),
                          CircleAvatar(
                            radius: 48,
                            backgroundColor: Color(0xFF2563EB),
                            // child: Image.asset('assets/icons/ic_mail.png'),
                            child: Icon(
                              Icons.email_outlined,
                              size: 51,
                              color: Color(0xFFFFFFFF),
                            ),
                          ),
                          SizedBox(height: 11),

                          Text(
                            "forgot_title".tr(),
                            style: TextStyle(
                              color: Color(0xFF000000),
                              fontFamily: 'Roboto',
                              fontSize: 20,
                              fontWeight: FontWeight.w400,
                            ),
                          ),

                          Text(
                            "forgot_subtitle".tr(),
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Color(0xFF4B5563),
                              fontFamily: 'Roboto',
                              fontSize: 13,
                              fontWeight: FontWeight.normal,
                            ),
                          ),
                          SizedBox(height: 16),

                          // /// Email or Phone Toggle
                          // Container(
                          //   height: 39,
                          //   width: 249,
                          //   decoration: BoxDecoration(
                          //     color: Color(0xFFEDEDED),
                          //     borderRadius: BorderRadius.circular(6),
                          //   ),
                          //   child: Padding(
                          //     padding: const EdgeInsets.all(5.0),
                          //     child: Row(
                          //       mainAxisSize: MainAxisSize.min,
                          //       mainAxisAlignment: MainAxisAlignment.spaceAround,
                          //       children: [
                          //         Expanded(child: _buildToggleOption('Email')),
                          //         Expanded(child: _buildToggleOption('Phone')),
                          //       ],
                          //     ),
                          //   ),
                          // ),
                          // SizedBox(height: 30,),

                          /// Email or Phone Field as per toggle selection
                          _isEmailSelected
                              ? InputFields(
                                  controller: emailController,
                                  icon: Icons.email_outlined,
                                  hintText: "email_placeholder".tr(),
                                )
                              : InputFields(
                                  controller: phoneNumberController,
                                  icon: Icons.phone_outlined,
                                  isNumeric: true,
                                  hintText: "phone_placeholder".tr(),
                                ),
                          SizedBox(height: 30),

                          /// Continue Button
                          PrimaryButton(
                            text: _isLoading
                                ? 'sending'.tr()
                                : 'btn_continue'.tr(),
                            onPressed: _isLoading
                                ? null
                                : () async {
                                    await _authService.resetPassword(
                                      emailController.text.trim(),
                                    );
                                    if (mounted) {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (context) => LoginScreen(),
                                        ),
                                      );
                                    }
                                  },
                            width: 227,
                            height: 45,
                            isLoading: _isLoading,
                            trailingIcon: _isLoading
                                ? null
                                : const Icon(
                                    Icons.arrow_forward,
                                    color: Colors.white,
                                    size: 16,
                                  ),
                          ),
                          SizedBox(height: 69),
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

  // Widget _buildToggleOption(String mode) {
  //   bool isSelected = (mode == 'Email' && _isEmailSelected) || (mode == 'Phone' && !_isEmailSelected);
  //   // Get the display text based on language
  //   String displayText;
  //   if (mode == 'Email') {
  //     displayText = "email_toggle".tr();
  //   } else {
  //     displayText = "phone_toggle".tr();
  //   }
  //
  //   return GestureDetector(
  //     onTap: () {
  //       setState(() {
  //         _isEmailSelected = mode == 'Email'; // Set the content type when tapped
  //       });
  //     },
  //     child: Container(
  //       height: 29,
  //       decoration: BoxDecoration(
  //         color: isSelected
  //             ? Color(0xFFFFFFFF)
  //             : Colors.transparent, // Use transparent for non-selected
  //         borderRadius: BorderRadius.circular(5),
  //       ),
  //       child: Center(
  //         child: Row(
  //           mainAxisAlignment: MainAxisAlignment.center,
  //           children: [
  //             Icon(
  //               mode == 'Email' ? Icons.email_outlined : Icons.phone_outlined,
  //               size: 16,
  //               color: isSelected
  //                   ? Color(0xFF7263EB)
  //                   : Color(0xFF4B5563),
  //             ),
  //             SizedBox(width: 5),
  //             Text(
  //               displayText,
  //               style: TextStyle(
  //                 color: isSelected
  //                     ? Color(0xFF7263EB)
  //                     : Color(0xFF4B5563),
  //                 fontSize: 12,
  //                 fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
  //               ),
  //             ),
  //           ],
  //         ),
  //       ),
  //     ),
  //   );
  // }
}
