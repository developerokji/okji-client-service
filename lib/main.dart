import 'package:flutter/material.dart';
import 'package:okji/Screens/Auth/splash.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'OKJI',
      home: Splash(),
    );
  }
}
