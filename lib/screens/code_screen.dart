// import 'dart:async';
// import 'package:easy_localization/easy_localization.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:sabitoo/screens/create_NewPassword.dart';
// import '../Utills/auth_functions.dart';
//
// class CodeScreen extends StatefulWidget {
//   final String email;
//   final bool isEmail;
//
//   const CodeScreen({super.key, required this.email, required this.isEmail});
//
//   @override
//   State<CodeScreen> createState() => _CodeScreenState();
// }
//
// class _CodeScreenState extends State<CodeScreen> {
//   /// Controllers and Focus Nodes of Code Input Boxes
//   final List<TextEditingController> codeControllers = List.generate(6, (index) => TextEditingController());
//   final List<FocusNode> focusNodes = List.generate(6, (index) => FocusNode());
//
//   /// Language state
//   // bool _isFrench = false;
//   bool _isCodeFilled = false;
//   bool _isCodeVerified = true;
//
//   var _timeleft = 300;
//   bool _istimeover = false;
//   Timer? _timer;
//   var _formatedTime = '5:00';
//   String enteredCode = "";
//
//
//   /// Loading State
//   bool _isLoading = false;
//
//   @override
//   void initState() {
//     super.initState();
//     _isLoading = false;
//     _isCodeFilled = false;
//
//     startTimer();
//     // Add listeners to check if code is complete
//     for (int i = 0; i < 6; i++) {
//       codeControllers[i].addListener(_checkCodeComplete);
//     }
//   }
//
//
//   /// Function to check if all the code boxes are filled with code or not
//   void _checkCodeComplete() {
//     bool allFilled = codeControllers.every((controller) => controller.text.isNotEmpty);
//
//     enteredCode = "";
//     for (var controller in codeControllers) {
//       enteredCode += controller.text;
//     }
//
//     setState(() {
//       _isCodeFilled = !allFilled;
//       // Reset verification state when user modifies the code
//       if (!_isCodeVerified) {
//         _isCodeVerified = true;
//       }
//     });
//
//   }
//
//   /// Function to start Timer
//   void startTimer(){
//     _timer?.cancel(); // Cancel any existing timer
//     const oneSec = Duration(seconds: 1);
//     _timer = Timer.periodic(oneSec, (timer) {
//       if(_timeleft == 0){
//         setState(() {
//           _istimeover = true;
//           timer.cancel();
//         });
//       }else{
//         setState(() {
//           _timeleft--;
//           _updateFormattedTime(_timeleft);
//         });
//       }
//     });
//   }
//
//   /// format Time
//   String _updateFormattedTime(seconds){
//     int minutes = seconds ~/ 60;
//     int remainingSeconds = seconds % 60;
//     _formatedTime = '$minutes:${remainingSeconds.toString().padLeft(2, '0')}';
//
//     return _formatedTime;
//   }
//
//   /// Function to resend code
//   Future<void> _resendCode() async {
//     setState(() {
//       _isLoading = true;
//     });
//
//     bool success = await AuthFunctions.resendVerificationCode(
//       recoveryAddress: widget.email,
//       isEmail: widget.isEmail,
//     );
//
//     setState(() {
//       _isLoading = false;
//     });
//
//     if (success) {
//       // Reset timer and clear code fields
//       setState(() {
//         _timeleft = 300;
//         _istimeover = false;
//         for (var controller in codeControllers) {
//           controller.clear();
//         }
//       });
//       startTimer();
//
//       /// TODO perform any other action
//     } else {
//       /// TODO handle else part
//     }
//   }
//
//   /// Function to Verify code
//   Future<void> _verifyCode() async {
//     setState(() {
//       _isLoading = true;
//     });
//
//     bool success = await AuthFunctions.verifyCode(code: enteredCode, isEmail: widget.isEmail);
//     print('Verified');
//
//     setState(() {
//       _isCodeVerified = success;
//       _isLoading = false;
//     });
//
//     if (success) {
//       // Navigate to next screen or show success
//       if (mounted) {
//         Navigator.push(
//             context,
//             MaterialPageRoute(builder: (context) => CreateNewPassword(
//               recoveryAddress: widget.email,
//               isEmail: widget.isEmail,
//             ))
//         );
//       }
//     } else {
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(
//           behavior: SnackBarBehavior.floating,
//           margin: const EdgeInsets.only(left: 40, right: 40, bottom: 120),
//           content: Row(
//             mainAxisAlignment: MainAxisAlignment.center,
//             crossAxisAlignment: CrossAxisAlignment.center,
//             children: [
//               const Icon(
//                 Icons.cancel,
//                 color: Color(0xFFEB2535),
//                 size: 16,
//               ),
//               const SizedBox(width: 9),
//
//               Text(
//                   "verify_failed".tr(),
//                   style: const TextStyle(
//                     color: Color(0xFFEB2535),
//                     fontFamily: 'Roboto',
//                     fontSize: 15,
//                     fontWeight: FontWeight.w500,
//                   )
//               ),
//             ],
//           ),
//           duration: const Duration(seconds: 2),
//           backgroundColor: Colors.white,
//           shape: const RoundedRectangleBorder(
//             borderRadius: BorderRadius.all(Radius.circular(5)),
//           ),
//           padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
//         ),
//       );
//     }
//   }
//
//
//   @override
//   void dispose() {
//     for (var controller in codeControllers) {
//       controller.dispose();
//     }
//     for (var node in focusNodes) {
//       node.dispose();
//     }
//     super.dispose();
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
//             icon: const Icon(Icons.arrow_back, color: Colors.black, size: 14,),
//             label: Text(
//                 'back_btn'.tr(),
//                 style: const TextStyle(color: Colors.black,
//                     fontFamily: 'Roboto',
//                     fontSize: 14,
//                     fontWeight: FontWeight.w600)
//             ),
//           ),
//         ),
//         actions: [
//
//           /// Language Button
//           Padding(
//             padding: const EdgeInsets.only(right: 14),
//             child: ElevatedButton(
//               onPressed: () {
//                 context.setLocale(isFrench ? const Locale('en') : const Locale('fr'));
//               },
//               style: ElevatedButton.styleFrom(
//                 backgroundColor: const Color(0xFF3F4FE2),
//                 minimumSize: const Size(51, 32),
//                 shape: const RoundedRectangleBorder(
//                   borderRadius: BorderRadius.all(Radius.circular(10)),
//                 ),
//               ),
//               child: Text(
//                 context.locale.languageCode.toUpperCase(),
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
//         decoration: const BoxDecoration(
//             gradient: LinearGradient(
//               begin: Alignment.topCenter,
//               end: Alignment.bottomCenter,
//               colors: [
//                 Color(0xFFFFFFFF),
//                 Color(0xFFFFFFFF),
//               ],
//             )
//         ),
//
//         child: Center(
//           child: SafeArea(
//             child: SingleChildScrollView(
//               child: Column(
//                   mainAxisAlignment: MainAxisAlignment.center,
//                   children: [
//                     Container(
//                       width: 299,
//                       decoration: BoxDecoration(
//                         color: const Color(0xFFFFF8F8),
//                         border: Border.all(
//                           color: const Color(0xFFD1D5DB),
//                           width: 1,
//                           strokeAlign: BorderSide.strokeAlignInside,
//                         ),
//                         borderRadius: BorderRadius.circular(10),
//                       ),
//
//                       child: Padding(
//                         padding: const EdgeInsets.symmetric(horizontal: 24.0),
//                         child: Column(
//                             mainAxisAlignment: MainAxisAlignment.center,
//                             crossAxisAlignment: CrossAxisAlignment.center,
//                             children: [
//                               const SizedBox(height: 19),
//                               CircleAvatar(
//                                 radius: 48,
//                                 backgroundColor: !_isCodeVerified
//                                     ? const Color(0xFFEB2536) // Red when verification fails
//                                     : (_isCodeFilled
//                                     ? const Color(0xFF2563EB) // Blue when code is filled
//                                     : const Color(0xFF2563EB)), // Blue by default,
//                                 // backgroundColor: _isCodeVerified && !_isCodeFilled ? const Color(0xFF2563EB) : const Color(0xFFEB2536),
//                                 child: Image.asset('assets/icons/ic_fingerprint.png'),
//                               ),
//                               const SizedBox(height: 11),
//
//                               Text(
//                                 "code_title".tr(),
//                                 style: const TextStyle(
//                                   color: Color(0xFF000000),
//                                   fontFamily: 'Roboto',
//                                   fontSize: 20,
//                                   fontWeight: FontWeight.w500,
//                                 ),
//                               ),
//
//                               Column(
//                                 children: [
//                                   Text(
//                                     "code_sent_to".tr(),
//                                     textAlign: TextAlign.center,
//                                     style: const TextStyle(
//                                       color: Color(0xFF4B5563),
//                                       fontFamily: 'Roboto',
//                                       fontSize: 13,
//                                       fontWeight: FontWeight.normal,
//                                     ),
//                                   ),
//
//                                   /// email
//                                   Text(
//                                     widget.email,
//                                     style: const TextStyle(
//                                       color: Color(0xFF2563EB),
//                                       fontFamily: 'Roboto',
//                                       fontSize: 13,
//                                       fontWeight: FontWeight.bold,
//                                     ),
//                                   )
//                                 ],
//                               ),
//                               const SizedBox(height: 37,),
//
//                               /// Code Input Section
//                               Row(
//                                 mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                                 children: List.generate(6, (index) => _buildCodeBox(index)),
//                               ),
//                               const SizedBox(height: 5),
//
//                               Align(
//                                 alignment: Alignment.centerRight,
//                                 child: RichText(
//                                   text: TextSpan(
//                                     style: TextStyle(
//                                       fontSize: 13,
//                                       fontFamily: 'Roboto',
//                                       fontWeight: FontWeight.normal,
//                                     ),
//                                     children: <TextSpan>[
//                                       TextSpan(
//                                         text: _istimeover ? '' : "code_expires_in".tr(),
//                                         style: const TextStyle(
//                                           color: Color(0xFF9CA3AF),
//                                         ),
//                                       ),
//                                       TextSpan(
//                                         text: _istimeover ? "code_expired".tr() : _formatedTime.toString(),
//                                         style: TextStyle(
//                                           color: Color(0xFFFF0000), // Red when expired, grey otherwise
//                                         ),
//                                       ),
//                                     ],
//                                   ),
//                                 ),
//                               ),
//                               const SizedBox(height: 41),
//
//                               /// Verify Button
//                               ElevatedButton(
//                                 onPressed: !_isCodeFilled && !_isLoading? _verifyCode : (){},
//                                 style: ElevatedButton.styleFrom(
//                                   backgroundColor: _isCodeFilled && !_isLoading ? Color(0x802563EB) : Color(0xFF2563EB),
//                                   shape: RoundedRectangleBorder(
//                                     borderRadius: BorderRadius.circular(10),
//                                   ),
//                                   minimumSize: const Size(227, 45),
//                                 ),
//                                 child: Row(
//                                   mainAxisSize: MainAxisSize.min,
//                                   children: [
//                                     Text(
//                                       "btn_verify_code".tr(),
//                                       style: const TextStyle(
//                                         color: Colors.white,
//                                         fontSize: 13,
//                                         fontFamily: 'Roboto',
//                                         fontWeight: FontWeight.bold,
//                                       ),
//                                     ),
//                                     const SizedBox(width: 8),
//                                     // Adjust spacing as needed
//                                     const Icon(
//                                       Icons.arrow_forward,
//                                       color: Colors.white,
//                                       size: 16, // Adjust size as needed
//                                     ),
//                                   ],
//                                 ),
//                               ),
//                               const SizedBox(height: 18,),
//
//                               /// Section of Dent Recieve code and resend
//                               _istimeover ? TextButton.icon(
//                                 onPressed: _resendCode,
//                                 icon: const Icon(Icons.sync, color: Color(0xFF2563EB), size: 15,),
//                                 label: Text(
//                                   "btn_resend_code".tr(),
//                                   style: const TextStyle(
//                                       color: Color(0xFF2563EB),
//                                       fontFamily: 'Roboto',
//                                       fontSize: 10,
//                                       fontWeight: FontWeight.w600
//                                   ),
//                                 ),
//                               )
//                                   : RichText(
//                                 textAlign: TextAlign.center,
//                                 text: TextSpan(
//                                   style: TextStyle(
//                                     fontSize: 10,
//                                     fontFamily: 'Roboto',
//                                     fontWeight: FontWeight.normal,
//                                   ),
//                                   children: <TextSpan>[
//                                     TextSpan(
//                                       text: "no_code_q".tr(),
//                                       style: TextStyle(color: Color(0xFF000000)),
//                                     ),
//                                     TextSpan(
//                                       text: "wait_more".tr(),
//                                       style: TextStyle(color: Color(0xFF9CA3AF)),
//                                     ),
//                                   ],
//                                 ),
//                               ),
//                               const SizedBox(height: 66,),
//                             ]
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
//   Widget _buildCodeBox(int index) {
//     return Container(
//       width: 33,
//       height: 30,
//       decoration: BoxDecoration(
//         color: const Color(0xFFEDEDED),
//         borderRadius: BorderRadius.circular(5),
//         border: !_isCodeVerified
//             ? Border.all(color: const Color(0xFFEB2536), width: 2) // Red border when verification fails
//             : (focusNodes[index].hasFocus || codeControllers[index].text.isNotEmpty
//             ? Border.all(color: const Color(0xFF004CFF), width: 2) // Blue border when focused
//             : null),
//         boxShadow: _istimeover
//             ? null
//             : (focusNodes[index].hasFocus
//             ? [
//           BoxShadow(
//             color: Colors.black.withValues(alpha: 0.25),
//             offset: const Offset(0, 4),
//             blurRadius: 4,
//             spreadRadius: 0,
//           ),
//         ]
//             : null),
//       ),
//
//       child: TextField(
//         controller: codeControllers[index],
//         focusNode: focusNodes[index],
//
//         textAlign: TextAlign.center,
//         maxLength: 1,
//         cursorColor: const Color(0xFF2563EB),
//         cursorHeight: 14,
//         textAlignVertical: TextAlignVertical.top,
//
//         style: const TextStyle(
//             color: Color(0xFF000000),
//             fontSize: 13,
//             fontFamily: 'Roboto',
//             fontWeight: FontWeight.w400
//         ),
//
//         inputFormatters: [FilteringTextInputFormatter.digitsOnly],
//         keyboardType: TextInputType.number,
//
//         decoration: const InputDecoration(
//           border: InputBorder.none,
//           counterText: '',
//           contentPadding: EdgeInsets.only(bottom: 18),
//         ),
//
//         onChanged: (value) {
//           if (value.isNotEmpty && index < 5) {
//             focusNodes[index + 1].requestFocus();
//           } else if (value.isEmpty && index > 0) {
//             focusNodes[index - 1].requestFocus();
//           }
//           setState(() {}); // Update button state
//         },
//       ),
//     );
//   }
// }