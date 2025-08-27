  import 'package:flutter/material.dart';
  import 'package:flutter/services.dart';
  import 'login_screen.dart';
  
  class ResetSuccessfulScreen extends StatefulWidget {
  
    const ResetSuccessfulScreen({super.key});
  
    @override
    State<ResetSuccessfulScreen> createState() => _ResetSuccessfulScreenState();
  }
  
  class _ResetSuccessfulScreenState extends State<ResetSuccessfulScreen> {
    /// Controllers and Focus Nodes of Code Input Boxes
    final List<TextEditingController> codeControllers = List.generate(
        6, (index) => TextEditingController());
    final List<FocusNode> focusNodes = List.generate(6, (index) => FocusNode());
  
    /// Language state
    bool _isFrench = false;
  
    /// Loading State
    // bool _isLoading = false;
  
    @override
    void initState() {
      super.initState();
      _redirect();
    }

    Future<void> _redirect() async {
      // Simulate some async initialization work
      await Future.delayed(const Duration(seconds: 2));
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => const LoginScreen()),
      );

    }
  
    @override
    void dispose() {
      for (var controller in codeControllers) {
        controller.dispose();
      }
      for (var node in focusNodes) {
        node.dispose();
      }
      super.dispose();
    }
  
    @override
    Widget build(BuildContext context) {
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
                  setState(() {
                    _isFrench = !_isFrench;
                  });
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF3F4FE2),
                  minimumSize: const Size(51, 32),
                  shape: const RoundedRectangleBorder(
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
          decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0xFFFFFFFF),
                  Color(0xFFFFFFFF),
                ],
              )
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
                          color: const Color(0xFFFFF8F8),
                          border: Border.all(
                            color: const Color(0xFFD1D5DB),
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
                                const SizedBox(height: 19),
                                CircleAvatar(
                                  radius: 48,
                                  backgroundColor: const Color(0xFF2563EB),
                                  child: Image.asset(
                                      'assets/icons/ic_success check.png'),
                                ),
                                const SizedBox(height: 11),
  
                                Text(
                                  _isFrench
                                      ? 'Mot de passe réinitialisé avec succès'
                                      : "Password Successfully Reset",
                                  style: const TextStyle(
                                    color: Color(0xFF000000),
                                    fontFamily: 'Roboto',
                                    fontSize: 20,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
  
                                Text(
                                  _isFrench
                                      ? 'Votre mot de passe a été mis à jour avec succès.'
                                      : "Your Psssword has been updated Successfully.",
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    color: Color(0xFF4B5563),
                                    fontFamily: 'Roboto',
                                    fontSize: 14,
                                    fontWeight: FontWeight.normal,
                                  ),
                                ),
  
                                const SizedBox(height: 24,),
  
                                /// Continue to Login Button
                                ElevatedButton(
                                  onPressed: () {
                                    Navigator.push(
                                        context,
                                        MaterialPageRoute(builder: (context) => const LoginScreen()));
                                  },
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Color(0xFF2563EB),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    minimumSize: const Size(227, 45),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        _isFrench
                                            ? 'Continuer vers la connexion'
                                            : 'Continue to Login',
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 13,
                                          fontFamily: 'Roboto',
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      // Adjust spacing as needed
                                      const Icon(
                                        Icons.arrow_forward,
                                        color: Colors.white,
                                        size: 16, // Adjust size as needed
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 24,),
  
                                Text(
                                  _isFrench
                                      ? 'Redirection automatique... '
                                      : 'Redirecting Automatically... ',
                                  style: TextStyle(
                                    color: Color(0xFF4B5563),
                                    fontSize: 10,
                                    fontFamily: 'Roboto',
                                    fontWeight: FontWeight.normal,
                                  ),
                                ),
                                const SizedBox(height: 54,),
                              ]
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
  }