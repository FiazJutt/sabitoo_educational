// import 'package:email_otp/email_otp.dart';
import 'package:flutter/material.dart';
import 'package:sabitoo/firebase_options.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:sabitoo/screens/splash_screen.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:provider/provider.dart';
import 'providers/post_provider.dart';
import 'providers/payment_provider.dart';
import 'providers/follow_provider.dart';
import 'providers/user_profile_provider.dart';

void main() async {
  /// initialize the Easy Localization Package for Translation
  WidgetsFlutterBinding.ensureInitialized();
  await EasyLocalization.ensureInitialized();

  // EmailOTP.config(
  //   appName: 'Sabitoo',
  //   otpType: OTPType.numeric,
  //   expiry : 300000,
  //   emailTheme: EmailTheme.v6,
  //   appEmail: 'sendermail@gmail.com',
  //   otpLength: 6,
  // );

  /// initialize Firabase
  // WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => PostProvider()),
        ChangeNotifierProvider(create: (_) => PaymentProvider()),
        ChangeNotifierProvider(create: (_) => FollowProvider()),
        ChangeNotifierProvider(create: (_) => UserProfileProvider()),
      ],
      child: EasyLocalization(
        supportedLocales: const [Locale('en'), Locale('fr')],
        path: 'assets/translations',
        fallbackLocale: const Locale('en'),
        child: const MyApp(),
      ),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,

      localizationsDelegates: context.localizationDelegates,
      supportedLocales: context.supportedLocales,
      locale: context.locale,

      home: const SplashScreen(),
    );
  }
}
