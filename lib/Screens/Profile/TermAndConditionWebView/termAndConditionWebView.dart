import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:okji/Constant/colors.dart';
import 'package:okji/Constant/constant.dart';
import 'package:webview_flutter/webview_flutter.dart';

class TermAndConditionWebView extends StatefulWidget {
  const TermAndConditionWebView({super.key});

  @override
  State<TermAndConditionWebView> createState() =>
      _TermAndConditionWebViewState();
}

class _TermAndConditionWebViewState extends State<TermAndConditionWebView> {
  late final WebViewController controller;

  @override
  void initState() {
    super.initState();

    controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..loadRequest(Uri.parse("https://okjii.com/terms-and-conditions/"));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          "Term and Condition",
          style: GoogleFonts.poppins(
            fontSize: 16 / Constant.getTextScale(context),
          ),
        ),
        backgroundColor: whiteText,
      ),
      body: WebViewWidget(controller: controller),
    );
  }
}
