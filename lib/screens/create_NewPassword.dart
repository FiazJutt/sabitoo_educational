import 'package:flutter/material.dart';
import 'package:sabitoo/screens/reset_successfull.dart';
import '../Widgets/Auth/input_Fields.dart';

class CreateNewPassword extends StatefulWidget {
  const CreateNewPassword({super.key});

  @override
  State<CreateNewPassword> createState() => _CreateNewPasswordState();
}

class _CreateNewPasswordState extends State<CreateNewPassword> {
  /// Text Field Controller
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController confirmPasswordController = TextEditingController();

  /// Rules
  bool isPasswordEightCharacters = false;
  bool isPasswordHasNumber = false;
  bool isPasswordHasSpecialCharacters = false;
  bool isPasswordHasUppercase = false;
  bool isPasswordHasLowercase = false;
  bool isPasswordsMatch = false;

  // Language state
  bool _isFrench = false;

  @override
  void initState() {
    super.initState();
    // Add listener to password controller
    passwordController.addListener(() {
      onPasswordChanged(passwordController.text);
      if (confirmPasswordController.text.isNotEmpty) {
        comparePasswords();
      }
    });

    // Add listener to confirm password controller
    confirmPasswordController.addListener(() {
      onPasswordChanged(confirmPasswordController.text);
      comparePasswords();
    });
  }

  // Function to compare passwords
  void comparePasswords() {
    setState(() {
      if (confirmPasswordController.text.isEmpty) {
        isPasswordsMatch = false;
      } else {
        isPasswordsMatch = passwordController.text == confirmPasswordController.text;
      }
    });
  }

  onPasswordChanged(String password) {
    final numericRegex = RegExp(r'[0-9]');
    final specialCharRegex = RegExp(r'[!@#$%^&*(),.?":{}|<>]');
    final uppercaseRegex = RegExp(r'[A-Z]');
    final lowercaseRegex = RegExp(r'[a-z]');

    setState(() {
      isPasswordEightCharacters = password.length >= 8;
      isPasswordHasNumber = numericRegex.hasMatch(password);
      isPasswordHasSpecialCharacters = specialCharRegex.hasMatch(password);
      isPasswordHasUppercase = uppercaseRegex.hasMatch(password);
      isPasswordHasLowercase = lowercaseRegex.hasMatch(password);
    });
  }

  // Calculate password strength
  Map<String, dynamic> getPasswordStrength() {
    int score = 0;
    if (isPasswordEightCharacters) score++;
    if (isPasswordHasNumber) score++;
    if (isPasswordHasSpecialCharacters) score++;
    if (isPasswordHasUppercase) score++;
    if (isPasswordHasLowercase) score++;

    if (score <= 2) return {'text': _isFrench? 'Faible' : 'Weak', 'color': Color(0xFFF87878)}; // Red
    if (score <= 4) return {'text': _isFrench? 'Moyen' : 'Medium', 'color': Color(0xFFEAB308)}; // Yellow
    return {'text': _isFrench? 'Fort' : 'Strong', 'color': Color(0xFF22C55E)}; // Green
  }

  // Get strength color
  Color getStrengthColor() {
    String strengthText = getPasswordStrength()['text'];
    if (strengthText == (_isFrench? 'Faible' : 'Weak')) return Color(0xFFF87878);
    if (strengthText == (_isFrench? 'Moyen' : 'Medium')) return Color(0xFFEAB308);
    if (strengthText == (_isFrench? 'Fort' : 'Strong')) return Color(0xFF22C55E);
    return Color(0xFFEAB308);
  }

  // Get progress bar width
  double getProgressWidth() {
    int score = 0;
    if (isPasswordEightCharacters) score++;
    if (isPasswordHasNumber) score++;
    if (isPasswordHasSpecialCharacters) score++;
    if (isPasswordHasUppercase) score++;
    if (isPasswordHasLowercase) score++;

    return (score / 5.0) * 249; // 249 is the total width
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        elevation: 0,
        scrolledUnderElevation: 0,
        backgroundColor: Colors.transparent,

        leadingWidth: 120,
        leading: Padding(
          padding: const EdgeInsets.only(left: 8.0),
          child: TextButton.icon(
            onPressed: () => Navigator.pop(context),
            icon: Icon(Icons.arrow_back, color: Colors.black, size: 14,),
            label: Text(
              _isFrench ? 'Retour' : 'Back',
              style: TextStyle(
                  color: Colors.black,
                  fontFamily: 'Roboto',
                  fontSize: 14,
                  fontWeight: FontWeight.w600
              ),
            ),
          ),
        ),
        actions: [
          /// Language Button
          Padding(
            padding: const EdgeInsets.only(right: 14),
            child: ElevatedButton(
              onPressed: (){
                setState(() {
                  _isFrench = !_isFrench;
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
                _isFrench ? "FR" : "EN",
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
                            SizedBox(height: 19),
                            CircleAvatar(
                              radius: 48,
                              backgroundColor: Color(0xFFE0E0E0),
                              child: Icon(
                                Icons.lock,
                                size: 51,
                                color: Color(0xFF3F4FE2),
                              ),
                            ),
                            SizedBox(height: 12),

                            /// Create Account Title
                            Text(
                              textAlign: TextAlign.center,
                              _isFrench? 'Créer un Nouveau Mot de Passe' : 'Create New Password',
                              style: TextStyle(
                                fontFamily: 'Roboto',
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                            ),

                            Container(
                              height: 36,
                              width: 185,
                              child: Text(
                                textAlign: TextAlign.center,
                                _isFrench? 'Choisissez un mot de passe fort pour sécuriser votre compte' : 'Choose a Strong Password to secure your account',
                                style: TextStyle(
                                  color: Color(0xFF4B5563),
                                  fontFamily: 'Roboto',
                                  fontSize: 14,
                                  fontWeight: FontWeight.normal,
                                ),
                              ),
                            ),
                            SizedBox(height: 18),

                            Column(
                              children: [
                                /// Password Field
                                InputFields(
                                    controller: passwordController,
                                    hintText: _isFrench? 'Mot de passe' : 'Password',
                                    isPassword: true,
                                    icon: Icons.lock_outline
                                ),
                                SizedBox(height: 11),

                                ///Password Check Section
                                if (passwordController!.text.isNotEmpty) _buildPasswordStrengthIndicator(),
                                SizedBox(height: 11,),

                                /// Confirm Password Field
                                InputFields(
                                    controller: confirmPasswordController,
                                    hintText: _isFrench? 'Confirmer le mot de passe' : 'Confirm Password',
                                    isPassword: true,
                                    icon: Icons.lock_outline
                                ),
                                SizedBox(height: 7),

                                /// Password Match Error
                                if (!isPasswordsMatch && confirmPasswordController.text.isNotEmpty)
                                  _buildRequirement(_isFrench? 'Les mots de passe ne correspondent pas' : 'Passwords do not match', false)

                              ],
                            ),
                            SizedBox(height: 14),

                            /// Create Account Button
                              ElevatedButton(
                                onPressed: () {
                                  Navigator.push(
                                      context, MaterialPageRoute(builder: (context) => const ResetSuccessfulScreen()),
                                  );
                                },
                                style: ElevatedButton.styleFrom(
                                  minimumSize: Size(233, 46),
                                  backgroundColor: isPasswordsMatch ? const Color(0xFF2563EB) : const Color(0xFF92AEF2),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                ),
                                child: Text(
                                  _isFrench? 'Réinitialiser le mot de passe' : 'Reset Password',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 13,
                                    fontFamily: 'Roboto',
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            // ),
                            SizedBox(height: 75),

                          ],
                        ),
                      ),
                    ),
                  ]
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPasswordStrengthIndicator() {
    return Container(
      height: 190,
      width: 249,
      child: Column(
        children: [
          /// Header
          Row(
            children: [
              Text(
                _isFrench? 'Force du mot de passe: ' : 'Password Strength: ',
                style: TextStyle(
                  fontFamily: 'Roboto',
                  fontSize: 13,),
              ),
              Spacer(),
              Text(
                getPasswordStrength()['text'],
                style: TextStyle(
                    color: getPasswordStrength()['color'],
                    fontFamily: 'Roboto',
                    fontSize: 13),
              ),
            ],
          ),
          SizedBox(height: 8),

          /// Progress bar
          Stack(
            children: [
              // Background bar
              Container(
                width: 249,
                height: 9,
                decoration: BoxDecoration(
                  color: Color(0xFFE5E7EB),
                  borderRadius: BorderRadius.circular(50),
                ),
              ),
              // Progress bar
              Container(
                height: 9,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(50),
                  child: LinearProgressIndicator(
                    borderRadius: BorderRadius.circular(50),
                    value: getProgressWidth() / 249,
                    backgroundColor: Colors.transparent,
                    valueColor: AlwaysStoppedAnimation<Color>(getStrengthColor()),
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 14),

          // Requirements - Using helper method
          _buildRequirementsColumn(),
        ],
      ),
    );
  }

  // Helper method to build requirements column
  Widget _buildRequirementsColumn() {
    return Column(
      children: [
        _buildRequirement(_isFrench? 'Au moins 8 caractères' : 'At least 8 characters', isPasswordEightCharacters),
        SizedBox(height: 11),
        _buildRequirement(_isFrench? 'Contient une lettre majuscule' : 'Contains uppercase letter', isPasswordHasUppercase),
        SizedBox(height: 11),
        _buildRequirement(_isFrench? 'Contient une lettre minuscule' : 'Contains lowercase letter', isPasswordHasLowercase),
        SizedBox(height: 11),
        _buildRequirement(_isFrench? 'Contient un chiffre' : 'Contains number', isPasswordHasNumber),
        SizedBox(height: 11),
        _buildRequirement(_isFrench? 'Contient un caractère spécial' : 'Contain special character', isPasswordHasSpecialCharacters),
      ],
    );
  }

  // Reusable requirement row widget
  Widget _buildRequirement(String text, bool isMet) {
    return Row(
      children: [
        Icon(
          isMet ? Icons.check_circle : Icons.cancel,
          color: isMet ? Color(0xFF22C55E) : Color(0xFFF87878),
          size: 16,
        ),
        SizedBox(width: 9),
        Expanded(
          child: Text(
            text,
            style: TextStyle(
              fontFamily: 'Roboto',
              fontSize: 13,
              color: isMet ? Color(0xFF22C55E) : Colors.black,
            ),
          ),
        ),
      ],
    );
  }
}