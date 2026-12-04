import 'package:flutter/material.dart';
import 'package:okji/Constant/colors.dart';
import 'package:okji/Screens/Auth/Login/login.dart';
import 'package:okji/Screens/BottomNavBar/bottomNavBar.dart';
import 'package:page_transition/page_transition.dart';
import 'package:shared_preferences/shared_preferences.dart';

class Splash extends StatefulWidget {
  const Splash({super.key});

  @override
  State<Splash> createState() => _SplashState();
}

class _SplashState extends State<Splash> {
  late SharedPreferences prefs;

  @override
  void initState() {
    super.initState();

    sharedPreference();
    Future.delayed(Duration(seconds: 3), () {
      (prefs.getString('token') == null || prefs.getString('token') == '')
          ? Navigator.pushReplacement(
              context,
              PageTransition(
                type: PageTransitionType.fade,
                duration: Duration(milliseconds: 900),
                child: Login(),
              ),
            )
          : Navigator.pushReplacement(
              context,
              PageTransition(
                type: PageTransitionType.fade,
                duration: Duration(milliseconds: 900),
                child: BottomNavBar(selectedIndex: 0),
                // child: MapPickerScreen(),
              ),
            );
    });

    // Future.delayed(const Duration(seconds: 3), () {
    //   Navigator.pushReplacement(
    //     context,
    //     PageTransition(
    //       type: PageTransitionType.fade,
    //       duration: const Duration(milliseconds: 900),
    //       child: Login(),
    //     ),
    //   );
    // });
  }

  void sharedPreference() async {
    prefs = await SharedPreferences.getInstance();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: appWhiteContainer,
      body: Center(child: Image.asset('Images/okjiLogo.png', scale: 4)),
    );
  }
}
