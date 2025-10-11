// import 'package:easy_localization/easy_localization.dart';
// import 'package:flutter/material.dart';
// import 'package:sabitoo/screens/reset_successfull.dart';
// import '../Widgets/Auth/input_Fields.dart';
// import '../services/auth_service.dart';
//
// class CreateNewPassword extends StatefulWidget {
//   final String recoveryAddress;
//   final bool isEmail;
//
//   const CreateNewPassword({super.key, required this.recoveryAddress, required this.isEmail,});
//
//   @override
//   State<CreateNewPassword> createState() => _CreateNewPasswordState();
// }
//
// class _CreateNewPasswordState extends State<CreateNewPassword> {
//   final AuthService _authService = AuthService();
//   /// Text Field Controller
//   final TextEditingController passwordController = TextEditingController();
//   final TextEditingController confirmPasswordController = TextEditingController();
//
//   /// Rules
//   bool isPasswordEightCharacters = false;
//   bool isPasswordHasNumber = false;
//   bool isPasswordHasSpecialCharacters = false;
//   bool isPasswordHasUppercase = false;
//   bool isPasswordHasLowercase = false;
//   bool isPasswordsMatch = false;
//
//   // Language state
//   // bool _isFrench = false;
//
//   Future<void> _resetPassword() async {
//     if (isPasswordsMatch &&
//         isPasswordEightCharacters &&
//         isPasswordHasNumber &&
//         isPasswordHasSpecialCharacters &&
//         isPasswordHasUppercase &&
//         isPasswordHasLowercase) {
//       try {
//         // Assuming you have the email or some identifier to reset the password
//         // For now, let's assume it's handled within AuthService or you pass it
//         await _authService.resetPassword(widget.recoveryAddress, passwordController.text);
//         Navigator.pushReplacement(
//           context,
//           MaterialPageRoute(builder: (context) => const ResetSuccessfulScreen()),
//         );
//       } catch (e) {
//         // Handle error, e.g., show a snackbar
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(content: Text('Error resetting password: ${e.toString()}')),
//         );
//       }
//     } else {
//       // Show error if passwords don't match or criteria not met
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text('Please ensure your password meets all criteria and passwords match.')),
//       );
//     }
//   }
//
//
//
//   @override
//   void initState() {
//     super.initState();
//     // Add listener to password controller
//     passwordController.addListener(() {
//       onPasswordChanged(passwordController.text);
//       if (confirmPasswordController.text.isNotEmpty) {
//         comparePasswords();
//       }
//     });
//
//     // Add listener to confirm password controller
//     confirmPasswordController.addListener(() {
//       onPasswordChanged(confirmPasswordController.text);
//       comparePasswords();
//     });
//   }
//
//   // Function to compare passwords
//   void comparePasswords() {
//     setState(() {
//       if (confirmPasswordController.text.isEmpty) {
//         isPasswordsMatch = false;
//       } else {
//         isPasswordsMatch = passwordController.text == confirmPasswordController.text;
//       }
//     });
//   }
//
//   onPasswordChanged(String password) {
//     final numericRegex = RegExp(r'[0-9]');
//     final specialCharRegex = RegExp(r'[!@#$%^&*(),.?":{}|<>]');
//     final uppercaseRegex = RegExp(r'[A-Z]');
//     final lowercaseRegex = RegExp(r'[a-z]');
//
//     setState(() {
//       isPasswordEightCharacters = password.length >= 8;
//       isPasswordHasNumber = numericRegex.hasMatch(password);
//       isPasswordHasSpecialCharacters = specialCharRegex.hasMatch(password);
//       isPasswordHasUppercase = uppercaseRegex.hasMatch(password);
//       isPasswordHasLowercase = lowercaseRegex.hasMatch(password);
//     });
//   }
//
//   // Calculate password strength
//   Map<String, dynamic> getPasswordStrength() {
//     int score = 0;
//     if (isPasswordEightCharacters) score++;
//     if (isPasswordHasNumber) score++;
//     if (isPasswordHasSpecialCharacters) score++;
//     if (isPasswordHasUppercase) score++;
//     if (isPasswordHasLowercase) score++;
//
//     if (score <= 2) return {'text': 'strength_weak'.tr(), 'color': Color(0xFFF87878)}; // Red
//     if (score <= 4) return {'text': 'strength_medium'.tr(), 'color': Color(0xFFEAB308)}; // Yellow
//     return {'text': 'strength_strong'.tr(), 'color': Color(0xFF22C55E)}; // Green
//   }
//
//   // Get strength color
//   Color getStrengthColor() {
//     String strengthText = getPasswordStrength()['text'];
//     if (strengthText == 'strength_weak'.tr()) return Color(0xFFF87878);
//     if (strengthText == 'strength_medium'.tr()) return Color(0xFFEAB308);
//     if (strengthText == 'strength_strong'.tr()) return Color(0xFF22C55E);
//     return Color(0xFFEAB308);
//   }
//
//   // Get progress bar width
//   double getProgressWidth() {
//     int score = 0;
//     if (isPasswordEightCharacters) score++;
//     if (isPasswordHasNumber) score++;
//     if (isPasswordHasSpecialCharacters) score++;
//     if (isPasswordHasUppercase) score++;
//     if (isPasswordHasLowercase) score++;
//
//     return (score / 5.0) * 249; // 249 is the total width
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final isFrench = context.locale.languageCode == 'fr';
//
//     return Scaffold(
//       appBar: AppBar(
//         automaticallyImplyLeading: false,
//         elevation: 0,
//         scrolledUnderElevation: 0,
//         backgroundColor: Colors.white,
//
//         leadingWidth: 120,
//         leading: Padding(
//           padding: const EdgeInsets.only(left: 8.0),
//           child: TextButton.icon(
//             onPressed: () => Navigator.pop(context),
//             icon: Icon(Icons.arrow_back, color: Colors.black, size: 14,),
//             label: Text(
//               'back_btn'.tr(),
//               style: TextStyle(
//                   color: Colors.black,
//                   fontFamily: 'Roboto',
//                   fontSize: 14,
//                   fontWeight: FontWeight.w600
//               ),
//             ),
//           ),
//         ),
//         actions: [
//           /// Language Button
//           Padding(
//             padding: const EdgeInsets.only(right: 14),
//             child: ElevatedButton(
//               onPressed: (){
//                 context.setLocale(isFrench ? const Locale('en') : const Locale('fr'));
//               },
//               style: ElevatedButton.styleFrom(
//                 backgroundColor: Color(0xFF3F4FE2),
//                 minimumSize: Size(51, 32),
//                 shape: RoundedRectangleBorder(
//                   borderRadius: BorderRadius.all(Radius.circular(10)),
//                 ),
//               ),
//               child: Text(
//                 context.locale.languageCode.toUpperCase(),
//
//                 style: TextStyle(
//                     color: Color(0xFFFFF8F8),
//                     fontSize: 14,
//                     fontFamily: 'Roboto',
//                     fontWeight: FontWeight.w600
//                 ),
//               ),
//             ),
//           ),
//         ],
//       ),
//
//       body: Container(
//         decoration: BoxDecoration(
//           gradient: LinearGradient(
//             begin: Alignment.topCenter,
//             end: Alignment.bottomCenter,
//             colors: [
//               Color(0xFFFFFFFF),
//               Color(0xFFFFFFFF),
//             ],
//           ),
//         ),
//         child: Center(
//           child: SafeArea(
//             child: SingleChildScrollView(
//               child: Column(
//                   mainAxisAlignment: MainAxisAlignment.center,
//                   children: [
//                     /// Main Form
//                     Container(
//                       width: 299,
//                       decoration: BoxDecoration(
//                         color: Color(0xFFFFF8F8),
//                         border: Border.all(
//                           color: Color(0xFFD1D5DB),
//                           width: 1,
//                           strokeAlign: BorderSide.strokeAlignInside,
//                         ),
//                         borderRadius: BorderRadius.circular(10),
//                       ),
//
//                       child: Padding(
//                         padding: const EdgeInsets.symmetric(horizontal: 25.0),
//                         child: Column(
//                           mainAxisAlignment: MainAxisAlignment.center,
//                           children: [
//                             SizedBox(height: 19),
//                             CircleAvatar(
//                               radius: 48,
//                               backgroundColor: Color(0xFFE0E0E0),
//                               child: Icon(
//                                 Icons.lock,
//                                 size: 51,
//                                 color: Color(0xFF3F4FE2),
//                               ),
//                             ),
//                             SizedBox(height: 12),
//
//                             /// New Password Title
//                             Text(
//                               textAlign: TextAlign.center,
//                               'newpwd_title'.tr(),
//                               style: TextStyle(
//                                 fontFamily: 'Roboto',
//                                 fontSize: 20,
//                                 fontWeight: FontWeight.bold,
//                               ),
//                             ),
//
//                             Text(
//                               textAlign: TextAlign.center,
//                               'newpwd_subtitle'.tr(),
//                               style: TextStyle(
//                                 color: Color(0xFF4B5563),
//                                 fontFamily: 'Roboto',
//                                 fontSize: 14,
//                                 fontWeight: FontWeight.normal,
//                               ),
//                             ),
//                             SizedBox(height: 18),
//
//                             Column(
//                               children: [
//                                 /// Password Field
//                                 InputFields(
//                                     controller: passwordController,
//                                     hintText: 'password_hintText'.tr(),
//                                     isPassword: true,
//                                     icon: Icons.lock_outline
//                                 ),
//                                 SizedBox(height: 11),
//
//                                 ///Password Check Section
//                                 if (passwordController!.text.isNotEmpty) _buildPasswordStrengthIndicator(),
//                                 SizedBox(height: 11,),
//
//                                 /// Confirm Password Field
//                                 InputFields(
//                                     controller: confirmPasswordController,
//                                     hintText: 'confirm_password_hintText'.tr(),
//                                     isPassword: true,
//                                     icon: Icons.lock_outline
//                                 ),
//                                 SizedBox(height: 7),
//
//                                 /// Password Match Error
//                                 if (!isPasswordsMatch && confirmPasswordController.text.isNotEmpty)
//                                   _buildRequirement('pwd_mismatch'.tr(), false)
//
//                               ],
//                             ),
//                             SizedBox(height: 14),
//
//                             /// Create Account Button
//                             ElevatedButton(
//                               onPressed: _resetPassword,
//                               style: ElevatedButton.styleFrom(
//                                 minimumSize: Size(233, 46),
//                                 backgroundColor: isPasswordsMatch ? const Color(0xFF2563EB) : const Color(0xFF92AEF2),
//                                 shape: RoundedRectangleBorder(
//                                   borderRadius: BorderRadius.circular(10),
//                                 ),
//                               ),
//                               child: Text(
//                                 'btn_reset_password'.tr(),
//                                 style: TextStyle(
//                                   color: Colors.white,
//                                   fontSize: 13,
//                                   fontFamily: 'Roboto',
//                                   fontWeight: FontWeight.bold,
//                                 ),
//                               ),
//                             ),
//                             // ),
//                             SizedBox(height: 75),
//
//                           ],
//                         ),
//                       ),
//                     ),
//                   ]
//               ),
//             ),
//           ),
//         ),
//       ),
//     );
//   }
//
//   Widget _buildPasswordStrengthIndicator() {
//     return Container(
//       height: 190,
//       width: 249,
//       child: Column(
//         children: [
//           /// Header
//           Row(
//             children: [
//               Text(
//                 'password_strength_label'.tr(),
//                 style: TextStyle(
//                   fontFamily: 'Roboto',
//                   fontSize: 13,),
//               ),
//               Spacer(),
//               Text(
//                 getPasswordStrength()['text'],
//                 style: TextStyle(
//                     color: getPasswordStrength()['color'],
//                     fontFamily: 'Roboto',
//                     fontSize: 13),
//               ),
//             ],
//           ),
//           SizedBox(height: 8),
//
//           /// Progress bar
//           Stack(
//             children: [
//               // Background bar
//               Container(
//                 width: 249,
//                 height: 9,
//                 decoration: BoxDecoration(
//                   color: Color(0xFFE5E7EB),
//                   borderRadius: BorderRadius.circular(50),
//                 ),
//               ),
//               // Progress bar
//               Container(
//                 height: 9,
//                 child: ClipRRect(
//                   borderRadius: BorderRadius.circular(50),
//                   child: LinearProgressIndicator(
//                     borderRadius: BorderRadius.circular(50),
//                     value: getProgressWidth() / 249,
//                     backgroundColor: Colors.transparent,
//                     valueColor: AlwaysStoppedAnimation<Color>(getStrengthColor()),
//                   ),
//                 ),
//               ),
//             ],
//           ),
//           SizedBox(height: 14),
//
//           // Requirements - Using helper method
//           _buildRequirementsColumn(),
//         ],
//       ),
//     );
//   }
//
//   // Helper method to build requirements column
//   Widget _buildRequirementsColumn() {
//     return Column(
//       children: [
//         _buildRequirement('req_len8'.tr(), isPasswordEightCharacters),
//         SizedBox(height: 11),
//         _buildRequirement('req_upper'.tr(), isPasswordHasUppercase),
//         SizedBox(height: 11),
//         _buildRequirement('req_lower'.tr(), isPasswordHasLowercase),
//         SizedBox(height: 11),
//         _buildRequirement('req_number'.tr(), isPasswordHasNumber),
//         SizedBox(height: 11),
//         _buildRequirement('req_special'.tr(), isPasswordHasSpecialCharacters),
//       ],
//     );
//   }
//
//   // Reusable requirement row widget
//   Widget _buildRequirement(String text, bool isMet) {
//     return Row(
//       children: [
//         Icon(
//           isMet ? Icons.check_circle : Icons.cancel,
//           color: isMet ? Color(0xFF22C55E) : Color(0xFFF87878),
//           size: 16,
//         ),
//         SizedBox(width: 9),
//         Expanded(
//           child: Text(
//             text,
//             style: TextStyle(
//               fontFamily: 'Roboto',
//               fontSize: 13,
//               color: isMet ? Color(0xFF22C55E) : Colors.black,
//             ),
//           ),
//         ),
//       ],
//     );
//   }
// }