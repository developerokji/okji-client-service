import 'package:flutter/material.dart';
import 'package:okjihomeservice/Design/Authentication/SplashScreen.dart';
import 'package:okjihomeservice/Screens/Auth/splash.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Okji Partner',
      home: Splash(),
    );
  }
}
