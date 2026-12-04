import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:okji/Constant/colors.dart';
import 'package:okji/Constant/constant.dart';
import 'package:webview_flutter/webview_flutter.dart';

class HelpSupportWebView extends StatefulWidget {
  const HelpSupportWebView({super.key});

  @override
  State<HelpSupportWebView> createState() => _HelpSupportWebViewState();
}

class _HelpSupportWebViewState extends State<HelpSupportWebView> {
  late final WebViewController controller;

  @override
  void initState() {
    super.initState();

    controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..loadRequest(Uri.parse("https://okjii.com/contact/"));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: whiteText,
      appBar: AppBar(
        title: Text(
          "Help & Support",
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
