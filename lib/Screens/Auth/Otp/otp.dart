import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:okjihomeservice/Constant/constant.dart';
import 'package:okjihomeservice/Screens/Auth/Otp/otpBloc.dart';
import 'package:okjihomeservice/Screens/BottomNavBar/bottomNavBar.dart';
import 'package:page_transition/page_transition.dart';
import 'package:pinput/pinput.dart';

class Otp extends StatefulWidget {
  final String number;
  const Otp({super.key, required this.number});

  @override
  State<Otp> createState() => _OtpState();
}

class _OtpState extends State<Otp> {
  // Custom Design Colors
  final Color appPrimaryColor = const Color(0xFF1A1A1A);
  final Color appGreyBorderColor = const Color(0xFFE5E7EB);
  final Color appRedColor = const Color(0xFFD94B58);
  final Color appLightGreyBg = const Color(0xFFF5F6F8);
  final Color appButtonColor = const Color(0xFF000D1D);

  final TextEditingController otpController = TextEditingController();
  bool isLoading = false;

  OtpBloc otpBloc = OtpBloc();

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => otpBloc,
      child: BlocListener<OtpBloc, OtpState>(
        listener: (context, state) {
          if (state is OtpLoadingState) {
            isLoading = true;
          }

          if (state is OtpSubmitSuccessState) {
            isLoading = false;
            successPopUpMessage(context);
          }

          if (state is OtpSubmitErrorState) {
            isLoading = false;
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text("Failed to submit OTP. Please try again."),
              ),
            );
          }
        },
        child: BlocBuilder<OtpBloc, OtpState>(
          builder: (context, state) {
            return Scaffold(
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
          },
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
                text: "+91 ${widget.number}",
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
      length: 5,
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
          otpBloc.add(OtpSubmitEvent(widget.number, otpController.text));
        },
        child: isLoading
            ? const SizedBox(
                height: 20,
                width: 20,
                child: CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 2,
                ),
              )
            : Text(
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

  successPopUpMessage(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          insetPadding: EdgeInsets.only(left: 25, right: 25),
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Image.asset(
                'Images/Sticker.png',
                height: MediaQuery.of(context).size.height * 0.1,
                width: MediaQuery.of(context).size.height * 0.1,
              ),
              const SizedBox(height: 10),
              Text(
                "Login Successful",
                style: TextStyle(
                  color: Colors.green,
                  fontSize: 20 / Constant.getTextScale(context),
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                'You’ve been successfully logged in.',
                style: TextStyle(
                  color: Colors.grey,
                  fontSize: 14 / Constant.getTextScale(context),
                  fontWeight: FontWeight.w600,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        );
      },
    );

    Future.delayed(const Duration(seconds: 2), () {
      if (Navigator.canPop(context)) {
        Navigator.pushAndRemoveUntil(
          context,
          PageTransition(
            child: BottomNavBar(selectedIndex: 0),
            type: PageTransitionType.fade,
          ),
          (route) => false,
        );
      }
    });
  }
}
