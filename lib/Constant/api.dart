import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class AppConstants {
  static const String appApiLink = "http://13.234.214.196:5000/api/v1";
  static const String AUTH_TOKEN = '1234';
}

class LoginFlowApi {
  var client = http.Client();

  Future<dynamic> loginApi(String number) async {
    var request = {"phone": number};

    var response = await client.post(
      Uri.parse('${AppConstants.appApiLink}/users/send-otp'),

      headers: {"Content-Type": "application/json"},

      body: jsonEncode(request),
    );

    if (response.body != null) {
      var returnResponse = jsonDecode(response.body);
      return returnResponse;
    } else {
      return false;
    }
  }

  Future<dynamic> otpVerify(String mobile, String otp) async {
    var request = {"phone": mobile, "otp": otp};

    var response = await client.post(
      Uri.parse('${AppConstants.appApiLink}/users/verify-otp'),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode(request),
    );

    if (response.body != null) {
      var returnResponse = jsonDecode(response.body);
      return returnResponse;
    } else {
      return false;
    }
  }
}

class HomeApi {
  var client = http.Client();

  Future getBanners() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String accessToken = prefs.getString('token').toString();
    final response = await client.get(
      Uri.parse('${AppConstants.appApiLink}/banners'),
      headers: {"Authorization": "Bearer $accessToken"},
    );

    return jsonDecode(response.body);
  }
}
