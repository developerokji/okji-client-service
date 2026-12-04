import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:okji/Constant/colors.dart';
import 'package:okji/Constant/constant.dart';
import 'package:okji/Design/Authentication/OtpScreen/otpScreen.dart';
import 'package:okji/Screens/Auth/Login/loginBloc.dart';
import 'package:okji/Screens/Auth/Otp/otp.dart';
import 'package:page_transition/page_transition.dart';

class Login extends StatefulWidget {
  const Login({super.key});

  @override
  State<Login> createState() => _LoginState();
}

class _LoginState extends State<Login> {
  TextEditingController mobileController = TextEditingController();

  String mobileError = '';

  bool isLoading = false;

  LoginBloc loginBloc = LoginBloc();

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => loginBloc,
      child: BlocListener<LoginBloc, LoginState>(
        listener: (context, state) {
          if (state is LoginLoadingState) {
            isLoading = true;
          }

          if (state is LoginSubmitSuccessState) {
            isLoading = false;
            String number = mobileController.text;
            Navigator.push(
              context,
              PageTransition(
                type: PageTransitionType.rightToLeft,
                child: Otp(number: number),
              ),
            );
          }

          if (state is LoginSubmitErrorState) {
            isLoading = false;
            mobileError = state.mobileError;
          }
        },
        child: BlocBuilder<LoginBloc, LoginState>(
          builder: (context, state) {
            return Scaffold(
              backgroundColor: Colors.white,
              body: SafeArea(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20.0),
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 50),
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
                  child: Column(
                    mainAxisSize: MainAxisSize.min, // ✅ VERY IMPORTANT
                    children: [button(context)],
                  ),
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
        Text(
          "Enter your number to",
          style: GoogleFonts.poppins(
            fontSize: 24 / Constant.getTextScale(context),
            fontWeight: FontWeight.w700,
            color: blackText,
          ),
        ),
        Text(
          "Get started.",
          style: GoogleFonts.poppins(
            fontSize: 24 / Constant.getTextScale(context),
            fontWeight: FontWeight.w700,
            color: appRedColor,
          ),
        ),
        const SizedBox(height: 10),
        Text(
          "Your number is verified to enhance security and support meaningful connections.",
          style: TextStyle(
            fontSize: 14 / Constant.getTextScale(context),
            fontFamily: "BasisGrotesqueArabicProRegular",
            color: Colors.grey.shade500,
            height: 1.4,
          ),
        ),
      ],
    );
  }

  Widget form(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 8),
        Container(
          height: 56,
          decoration: BoxDecoration(
            border: Border.all(color: appGreyBorderColor),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              const SizedBox(width: 16),
              Text(
                "🇮🇳",
                style: TextStyle(fontSize: 22 / Constant.getTextScale(context)),
              ),
              const SizedBox(width: 8),
              Text(
                "+91",
                style: GoogleFonts.poppins(
                  fontSize: 14 / Constant.getTextScale(context),
                  fontWeight: FontWeight.w600,
                  color: blackText,
                ),
              ),
              const SizedBox(width: 10),
              Container(width: 1, height: 24, color: appGreyBorderColor),
              const SizedBox(width: 10),
              Expanded(
                child: TextField(
                  keyboardType: TextInputType.phone,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(10),
                  ],
                  controller: mobileController,
                  decoration: InputDecoration(
                    hintText: "Please enter mobile number",
                    hintStyle: GoogleFonts.poppins(
                      fontSize: 12 / Constant.getTextScale(context),
                      color: Colors.grey.shade400,
                    ),
                    border: InputBorder.none,
                    isDense: true,
                  ),
                  style: GoogleFonts.poppins(
                    fontSize: 14 / Constant.getTextScale(context),
                    color: blackText,
                  ),
                ),
              ),
            ],
          ),
        ),
        if (mobileError.isEmpty) const SizedBox(height: 6),
        Text(
          mobileError,
          style: GoogleFonts.plusJakartaSans(
            color: redText,
            fontSize: 12 / Constant.getTextScale(context),
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 20),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: const Color(0xFFF5F6F8),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            children: [
              Icon(Icons.info_outline, color: Colors.grey.shade600, size: 20),
              const SizedBox(width: 10),
              Text(
                "We’ll send you a verification code.",
                style: GoogleFonts.poppins(
                  fontSize: 12 / Constant.getTextScale(context),
                  color: Colors.grey.shade700,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 30),
      ],
    );
  }

  Widget button(BuildContext context) {
    return isLoading
        ? const SizedBox(
            height: 20,
            width: 20,
            child: CircularProgressIndicator(
              color: Color(0xFF001A2C),
              strokeWidth: 2,
            ),
          )
        : SizedBox(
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
                mobileError = '';
                loginBloc.add(LoginSubmitEvent(mobileController.text));
              },
              child: Text(
                "Get OTP",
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
