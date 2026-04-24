import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:okjihomeservice/Constant/constant.dart';
import 'package:okjihomeservice/Design/BottomNavigationBarPage/bottomNavigationBarPage.dart';
import 'package:pinput/pinput.dart';

class OtpScreen extends StatefulWidget {
  const OtpScreen({super.key});

  @override
  State<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends State<OtpScreen> {
  final TextEditingController otpController = TextEditingController();

  // Custom Design Colors
  final Color appPrimaryColor = const Color(0xFF1A1A1A);
  final Color appGreyBorderColor = const Color(0xFFE5E7EB);
  final Color appRedColor = const Color(0xFFD94B58);
  final Color appLightGreyBg = const Color(0xFFF5F6F8);
  final Color appButtonColor = const Color(0xFF000D1D); // Deep dark blue/black

  @override
  Widget build(BuildContext context) {
    return
      Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      // Removed complex height calculations to prevent layout breakage
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20.0),
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 20),
                header(context),
                const SizedBox(height: 36),
                form(context),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 20),
          child: button(context),
        ),
      ),
    );
  }

  Widget header(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              "Verify Your ",
              style: TextStyle(
                fontSize: 28 / Constant.getTextScale(context),
                fontFamily: "BasisGrotesqueArabicProRegular",
                fontWeight: FontWeight.w700,
                color: appPrimaryColor,
              ),
            ),
            Text(
              "Number.",
              style: TextStyle(
                fontSize: 28 / Constant.getTextScale(context),
                fontFamily: "BasisGrotesqueArabicProRegular",
                fontWeight: FontWeight.w700,
                color: appRedColor,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        RichText(
          text: TextSpan(
            style: GoogleFonts.dmSans(
              fontSize: 12 / Constant.getTextScale(context),
              color: Colors.grey.shade500,
              height: 1.4,
            ),
            children: [
              const TextSpan(text: "Enter the 4-digit code sent to "),
              TextSpan(
                text: "+91 98765 43210",
                style: GoogleFonts.albertSans(
                  color: appPrimaryColor,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget form(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        otpTextField(context),
        const SizedBox(height: 20),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: appLightGreyBg,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              Icon(Icons.info_outline, color: appPrimaryColor, size: 20),
              const SizedBox(width: 10),
              Expanded(
                child: RichText(
                  text: TextSpan(
                    style: GoogleFonts.albertSans(
                      fontSize: 14 / Constant.getTextScale(context),
                      color: appPrimaryColor,
                    ),
                    children: [
                      const TextSpan(text: "Didn’t receive the code?  "),
                      TextSpan(
                        text: "Resend Code",
                        style: GoogleFonts.albertSans(
                          color: appRedColor,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget otpTextField(BuildContext context) {
    return Pinput(
      length: 4,
      controller: otpController,
      defaultPinTheme: PinTheme(
        width: 55,
        height: 55,
        textStyle: GoogleFonts.albertSans(
          fontSize: 22 / Constant.getTextScale(context),
          fontWeight: FontWeight.w700,
          color: appPrimaryColor,
        ),
        decoration: BoxDecoration(
          color: appLightGreyBg.withOpacity(0.5),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: appGreyBorderColor),
        ),
      ),
      focusedPinTheme: PinTheme(
        width: 55,
        height: 55,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: appPrimaryColor, width: 1.5),
        ),
      ),
    );
  }

  Widget button(BuildContext context) {
    return SizedBox(
      height: 52,
      width: double.infinity,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF001A2C),
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => BottomNavigationBarPage(selectedIndex: 0),
            ),
          );
        },
        child: Text(
          "Verify OTP",
          style: GoogleFonts.albertSans(
            fontSize: 16 / Constant.getTextScale(context),
            color: Colors.white,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
