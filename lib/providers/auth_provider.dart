import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:sabitoo/screens/auth/login_or_signup.dart';

import '../screens/home/home_screen.dart';

class AuthProvider extends StatelessWidget {
  const AuthProvider({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: StreamBuilder<User?>(
        stream: FirebaseAuth.instance.authStateChanges(),
        builder: (context, snapshot){
          /// User is Logged In
          if(snapshot.hasData){
            return HomeScreen();   /// Opens Home Screen if logged in
          }
          /// User is not Logged In
          else{
            return LoginOrSignupScreen();   /// Opens Onboarding Screen if not logged in
          }
        },
      ),

    );
  }
}
