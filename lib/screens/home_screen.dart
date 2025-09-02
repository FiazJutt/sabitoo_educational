import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:sabitoo/screens/login_screen.dart';

import '../services/auth_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final AuthService _authService = AuthService();

  void signUserOut(){
    _authService.signOut();
    if(mounted){
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (context)=> LoginScreen()));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Home'),
      ),
      body: Container(
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text(
                'welcome'.tr(),
                style: TextStyle(
                  color: Color(0xFF3F4FE2),
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              TextButton(
                  onPressed: signUserOut,
                  child: Text(
                    'logout'.tr(),
                    style: TextStyle(
                      color: Color(0xFFC81515),
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  )
              ),
            ],
          ),

        ),
      )
    );
  }
}
