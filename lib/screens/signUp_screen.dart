import 'package:easy_localization/easy_localization.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:sabitoo/Utills/showToast.dart';
import '../Widgets/Auth/input_Fields.dart';
import '../services/auth_service.dart';
import '/screens/login_screen.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  /// Text Field Controller
  final TextEditingController userNameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController phoneNumberController = TextEditingController();

  final AuthService _authService = AuthService();

  String? _selectedRole;
  String? _selectedSchool;


  bool isLoading = false;

  List<String> get _schools => [
    'placeholder_school'.tr(),
    'school_greenfield'.tr(),
    'school_lagos'.tr(),
    'school_sunrise'.tr(),
    'school_horizon'.tr(),
  ];

  /// Function to handle user sign-in
  Future<void> signUserUp() async {
    if (userNameController.text.isEmpty || emailController.text.isEmpty || passwordController.text.isEmpty || phoneNumberController.text.isEmpty || _selectedRole == null || _selectedSchool == null) {
      showToast(context, "Please fill all fields",);
      return;
    }

    setState(() {
      isLoading = true;
    });

    try {
      await _authService.signUpWithEmail(
        userNameController.text,
        emailController.text,
        passwordController.text,
        phoneNumberController.text,
        _selectedRole!,
        _selectedSchool!,
      );

      if (mounted) {
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (context) => LoginScreen()),
              (route) => false,
        );
      }
    } on FirebaseAuthException catch (e) {
      // Handle Firebase Auth exceptions
      showToast(context, e.message ?? "An error occurred", type: 'error');
      // print(e);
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
        // backgroundColor: Colors.transparent,

        actions: [
          /// Language Button
          Padding(
            padding: const EdgeInsets.only(right: 14),
            child: ElevatedButton(
              onPressed: (){
                setState(() {
                  context.setLocale(isFrench ? const Locale('en') : const Locale('fr'));

                  // Reset selections when language changes
                  _selectedRole = null;
                  _selectedSchool = null;
                });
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
                    fontWeight: FontWeight.w600
                ),
              ),
            ),
          ),
        ],
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFFFFF8F8),
              Color(0xFFFFFFFF),
            ],
          ),
        ),
        child: Center(
          child: SafeArea(
            child: SingleChildScrollView(
              child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    /// Main Form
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
                        padding: const EdgeInsets.symmetric(horizontal: 25.0),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            SizedBox(height: 32),
                            /// Create Account Title
                            Text(
                              "create_account".tr(),
                              style: TextStyle(
                                fontFamily: 'Roboto',
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            SizedBox(height: 25),

                            /// Text Fields
                            InputFields(controller: userNameController, hintText: "username_hintText".tr()),
                            SizedBox(height: 18),
                            InputFields(controller: emailController, hintText: "email_hintText".tr(),),
                            SizedBox(height: 18),
                            InputFields(controller: passwordController, hintText: "password_hintText".tr(), isPassword: true),
                            SizedBox(height: 18),
                            InputFields(controller: phoneNumberController, hintText: "phone_number_hintText".tr(), isNumeric: true,),
                            SizedBox(height: 14),

                              Align(
                                alignment: Alignment.centerLeft,
                                child: Text(
                                  "label_select_role".tr(),
                                  textAlign: TextAlign.start, // Added textAlign property
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontFamily: 'Roboto',
                                    color: Color(0xFF4B5563),
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 8),
                              // Role chips
                              Row(
                                children: [
                                  _buildRoleChip("role_student".tr()),
                                  const SizedBox(width: 7),
                                  _buildRoleChip("role_teacher".tr()),
                                  const SizedBox(width: 7),
                                  _buildRoleChip("role_parent".tr()),
                                  const SizedBox(width: 7),
                                  _buildRoleChip("role_pta".tr()),
                                ],
                              ),

                            const SizedBox(height: 14),

                            /// School selection dropdown
                            _buildSchoolDropdown(),

                            const SizedBox(height: 19),

                            /// Create Account Button
                            Container(
                              height: 39,
                              width: 249, // Specify the width directly
                              child: ElevatedButton(
                                onPressed: signUserUp,
                                    // () {
                                //
                                // },
                                style: ElevatedButton.styleFrom(
                                  minimumSize: Size(249, 39),
                                  backgroundColor: const Color(0xFF2563EB),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                ),
                                child: Text(
                                  'btn_create_account'.tr(),
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 10,
                                    fontFamily: 'Roboto',
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),

                            const SizedBox(height: 12),

                            /// Already have an account?
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  'already_have_account_q'.tr(),
                                  style: TextStyle(
                                    fontSize: 10,
                                    color: Colors.black,
                                  ),
                                ),

                                /// Login link
                                GestureDetector(
                                  onTap: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(builder: (context) => const LoginScreen()), // Navigate to LoginScreen
                                    );
                                  },
                                  child: Text(
                                    'login_link'.tr(),
                                    style: TextStyle(
                                      fontSize: 10,
                                      color: Color(0xFF2563EB),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 13),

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
                                  'welcome'.tr(),
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: Colors.black,
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: 22,)
                          ],
                        ),
                      ),
                    )
                  ]
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// Builds the School Selection Dropdown
  Widget _buildSchoolDropdown() {
    return Container(
      height: 39,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(5),
        border: Border.all(
          color: const Color(0xFFD1D5DB),
          width: 1,
        ),
      ),
      child: DropdownButtonHideUnderline(
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: DropdownButton<String>(
            value: _selectedSchool ?? _schools[0],
            isExpanded: true,
            icon: const Icon(
              Icons.keyboard_arrow_down,
              color: Colors.black,
              size: 18,
            ),
            style: const TextStyle(
              color: Colors.black,
              fontSize: 12,
            ),
            items: _schools.map((String schoolName) {
              return DropdownMenuItem<String>(
                value: schoolName,
                child: Text(schoolName),
              );
            }).toList(),
            onChanged: (String? newValue) {
              setState(() {
                _selectedSchool = newValue;
              });
            },
          ),
        ),
      ),
    );
  }

  /// Role Chip
  Widget _buildRoleChip(String role) {
    final isSelected = _selectedRole == role;
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedRole = role;
        });
      },
      child: Container(
        height: 23,
        padding: const EdgeInsets.symmetric(horizontal: 10),
        decoration: BoxDecoration(
          color: isSelected
              ? const Color(0xFF3F4FE2)
              : const Color(0xFFF3F4F6),
          borderRadius: BorderRadius.circular(50),
        ),
        child: Center(
          child: Text(
            role,
            style: TextStyle(
              fontSize: 10,
              fontFamily: 'Roboto',
              color: isSelected ? Colors.white : Colors.black,
              fontWeight: FontWeight.w400,
            ),
          ),
        ),
      ),
    );
  }
}