import 'package:flutter/material.dart';
import '../Widgets/Auth/input_Fields.dart';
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

  String? _selectedRole;
  String? _selectedSchool;

  // Language state
  bool _isFrench = false;

  List<String> get _schools => [
    _isFrench ? 'Sélectionnez votre école' : 'Select Your School',
    _isFrench ? 'Lycée Greenfield' : 'Greenfield High',
    _isFrench ? 'Collège de Lagos' : 'Lagos City College',
    _isFrench ? 'Académie Sunrise' : 'Sunrise Academy',
    _isFrench ? 'Horizon Int\'l' : 'Horizon Int\'l',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        elevation: 0,
        scrolledUnderElevation: 0,
        backgroundColor: Colors.transparent,

        actions: [
          /// Language Button
          Padding(
            padding: const EdgeInsets.only(right: 14),
            child: ElevatedButton(
              onPressed: (){
                setState(() {
                  _isFrench = !_isFrench;
                  // Reset selections when language changes
                  _selectedRole = null;
                  _selectedSchool = _schools[0];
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
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    // SizedBox(height: 32),
                    /// Main Form
                    Container(
                      // height: 560,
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
                              _isFrench? 'Créer un Compte' : 'Create Account',
                              style: TextStyle(
                                fontFamily: 'Roboto',
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            SizedBox(height: 25),

                            /// Text Fields
                            InputFields(controller: userNameController, hintText: _isFrench? 'Nom d\'utilisateur' : 'Username'),
                            SizedBox(height: 18),
                            InputFields(controller: emailController, hintText: _isFrench? 'Email' : 'Email'),
                            SizedBox(height: 18),
                            InputFields(controller: passwordController, hintText: _isFrench? 'Mot de passe' : 'Password', isPassword: true),
                            SizedBox(height: 18),
                            InputFields(controller: phoneNumberController, hintText: _isFrench? 'Numéro de téléphone' : 'Phone Number', isNumeric: true,),
                            SizedBox(height: 14),

                              Align(
                                alignment: Alignment.centerLeft,
                                child: Text(
                                  _isFrench? 'Sélectionnez votre rôle' : 'Select Your Role',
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
                                  _buildRoleChip(_isFrench? 'Étudiant' : 'Student'),
                                  const SizedBox(width: 7),
                                  _buildRoleChip(_isFrench? 'Professeur' : 'Teacher'),
                                  const SizedBox(width: 7),
                                  _buildRoleChip(_isFrench? 'Parent' : 'Parent'),
                                  const SizedBox(width: 7),
                                  _buildRoleChip(_isFrench? 'APE' : 'PTA'),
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
                                onPressed: () {
                                  //
                                },
                                style: ElevatedButton.styleFrom(
                                  minimumSize: Size(249, 39),
                                  backgroundColor: const Color(0xFF2563EB),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                ),
                                child: Text(
                                  _isFrench? 'Créer un Compte' : 'Create Account',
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
                                  _isFrench? 'Vous avez déjà un compte? ' : 'Already have an account? ',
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
                                    _isFrench? 'Se connecter' : 'Log In',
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
                                  _isFrench? 'Bienvenue à SABITOO' : 'Welcome to SABITOO',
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