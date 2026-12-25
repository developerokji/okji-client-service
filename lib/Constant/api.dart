import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class AppConstants {
  static const String appApiLink = "https://dev-api.okjii.com/api/v1";
  // static const String appApiLink = "http://localhost:5000/api/v1";
  // static const String appApiLink = "https://api.okjii.com/api/v1";
  static const String AUTH_TOKEN = '1234';
}

/// Automatic silent token-refreshing HTTP client for all API calls
class AuthHttpClient extends http.BaseClient {
  final http.Client _inner = http.Client();
  static Future<String?>? _refreshInFlight;

  static Future<String?> refreshAccessToken() async {
    if (_refreshInFlight != null) return _refreshInFlight;
    _refreshInFlight = _performRefresh().whenComplete(() {
      _refreshInFlight = null;
    });
    return _refreshInFlight;
  }

  static Future<String?> _performRefresh() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final refreshToken = prefs.getString('refreshToken');
      if (refreshToken == null || refreshToken.isEmpty) return null;

      final res = await http.post(
        Uri.parse('${AppConstants.appApiLink}/auth/refresh-token'),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({"refreshToken": refreshToken}),
      );

      if (res.statusCode == 200) {
        final decoded = jsonDecode(res.body);
        final newToken = decoded['data']?['token']?.toString();
        final newRefresh = decoded['data']?['refreshToken']?.toString();
        if (newToken != null && newToken.isNotEmpty) {
          await prefs.setString('token', newToken);
          if (newRefresh != null && newRefresh.isNotEmpty) {
            await prefs.setString('refreshToken', newRefresh);
          }
          return newToken;
        }
      }
    } catch (_) {}
    return null;
  }

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    http.Request? backup;
    if (request is http.Request) {
      backup = http.Request(request.method, request.url)
        ..followRedirects = request.followRedirects
        ..maxRedirects = request.maxRedirects
        ..persistentConnection = request.persistentConnection
        ..headers.addAll(request.headers)
        ..bodyBytes = request.bodyBytes;
    }

    final response = await _inner.send(request);

    if (response.statusCode == 401 &&
        backup != null &&
        !request.url.path.contains('/auth/')) {
      final newToken = await refreshAccessToken();
      if (newToken != null && newToken.isNotEmpty) {
        backup.headers['Authorization'] = 'Bearer $newToken';
        return _inner.send(backup);
      }
    }

    return response;
  }
}

class LoginFlowApi {
  var client = AuthHttpClient();

  Future<dynamic> loginApi(String number) async {
    var request = {"phone": number};

    var response = await client.post(
      Uri.parse('${AppConstants.appApiLink}/auth/send-otp'),

      headers: {"Content-Type": "application/json"},

      body: jsonEncode(request),
    );

    var returnResponse = jsonDecode(response.body);
    return returnResponse;
  }

  Future<dynamic> otpVerify(
    String mobile,
    String otp,
    String role,
    String deviceId,
  ) async {
    var request = {
      "phone": mobile,
      "otp": otp,
      "role": role,
      "deviceId": deviceId,
    };

    var response = await client.post(
      Uri.parse('${AppConstants.appApiLink}/auth/verify-otp'),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode(request),
    );

    var returnResponse = jsonDecode(response.body);
    if (returnResponse is Map && returnResponse['success'] == true) {
      final prefs = await SharedPreferences.getInstance();
      final tok = returnResponse['data']?['token']?.toString();
      final refTok = returnResponse['data']?['refreshToken']?.toString();
      if (tok != null && tok.isNotEmpty) {
        await prefs.setString('token', tok);
      }
      if (refTok != null && refTok.isNotEmpty) {
        await prefs.setString('refreshToken', refTok);
      }
    }
    return returnResponse;
  }

  Future<dynamic> refreshTokenApi() async {
    final newToken = await AuthHttpClient.refreshAccessToken();
    return {"success": newToken != null, "token": newToken};
  }
}

class HomeApi {
  var client = AuthHttpClient();

  Future getBanners() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String accessToken = prefs.getString('token').toString();
    final response = await client.get(
      Uri.parse('${AppConstants.appApiLink}/banners'),
      headers: {"Authorization": "Bearer $accessToken"},
    );
    return jsonDecode(response.body);
  }

  Future<dynamic> getServices() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String accessToken = prefs.getString('token').toString();

    final response = await client.get(
      Uri.parse('${AppConstants.appApiLink}/categories'),
      headers: {"Authorization": "Bearer $accessToken"},
    );
    return jsonDecode(response.body);
  }

  Future<dynamic> getServicesWithCategory() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String accessToken = prefs.getString('token').toString();

    final response = await client.get(
      Uri.parse('${AppConstants.appApiLink}/categories?include=subcategories'),
      headers: {"Authorization": "Bearer $accessToken"},
    );
    return jsonDecode(response.body);
  }

  Future<dynamic> getSubCategoryById(int categoryId) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String accessToken = prefs.getString('token') ?? '';

    final response = await client.get(
      Uri.parse(
        '${AppConstants.appApiLink}/sub-categories/category/$categoryId',
      ),
      headers: {"Authorization": "Bearer $accessToken"},
    );

    return jsonDecode(response.body);
  }

  Future<dynamic> getServiceById(int subCategoryId) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String accessToken = prefs.getString('token') ?? '';

    final response = await client.get(
      Uri.parse(
        '${AppConstants.appApiLink}/services/sub-category/$subCategoryId',
      ),
      headers: {"Authorization": "Bearer $accessToken"},
    );

    return jsonDecode(response.body);
  }

  Future<dynamic> getServiceDetails(int serviceId) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String accessToken = prefs.getString('token') ?? '';

    final response = await client.get(
      Uri.parse('${AppConstants.appApiLink}/services/$serviceId'),
      headers: {"Authorization": "Bearer $accessToken"},
    );
    return jsonDecode(response.body);
  }

  Future<dynamic> getSearchServices(String serviceName) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String accessToken = prefs.getString('token') ?? '';

    final response = await client.get(
      Uri.parse('${AppConstants.appApiLink}/services/search?q=$serviceName'),
      headers: {
        "Content-Type": "application/json",
        "Authorization": "Bearer $accessToken",
      },
    );

    return jsonDecode(response.body);
  }

  Future<dynamic> notificationApi(
    String fcmToken,
    String deviceTyp, [
    String? deviceId,
  ]) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String accessToken = prefs.getString('token') ?? '';

    var request = {
      "fcmToken": fcmToken,
      "deviceType": deviceTyp,
      if (deviceId != null && deviceId.isNotEmpty) "deviceId": deviceId,
    };

    var response = await client.post(
      Uri.parse('${AppConstants.appApiLink}/notifications/device-token'),
      headers: {
        "Content-Type": "application/json",
        "Authorization": "Bearer $accessToken",
      },
      body: jsonEncode(request),
    );
    var notificationResponse = jsonDecode(response.body);
    return notificationResponse;
  }
}

class CartApi {
  var client = AuthHttpClient();

  Future<dynamic> getCart() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String accessToken = prefs.getString('token').toString();
    final response = await client.get(
      Uri.parse('${AppConstants.appApiLink}/carts'),
      headers: {"Authorization": "Bearer $accessToken"},
    );
    return jsonDecode(response.body);
  }

  Future<dynamic> getDates() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String accessToken = prefs.getString('token').toString();
    final response = await client.get(
      Uri.parse('${AppConstants.appApiLink}/bookings/available-dates'),
      headers: {"Authorization": "Bearer $accessToken"},
    );
    return jsonDecode(response.body);
  }

  Future<dynamic> getAvailableSlots({
    required int cartId,
    required String workDate,
  }) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String accessToken = prefs.getString('token') ?? "";

    var response = await client.get(
      Uri.parse(
        '${AppConstants.appApiLink}/bookings/available-slots?workDate=$workDate&cartId=$cartId',
      ),
      headers: {
        "Content-Type": "application/json",
        "Authorization": "Bearer $accessToken",
      },
    );
    var userResponse = jsonDecode(response.body);
    return userResponse;
  }

  Future<dynamic> addToCart(serviceId, quantity) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String accessToken = prefs.getString('token').toString();

    var request = {"serviceId": serviceId, "qty": quantity};

    var response = await client.post(
      Uri.parse('${AppConstants.appApiLink}/carts'),
      headers: {
        "Content-Type": "application/json",
        "Authorization": "Bearer $accessToken",
      },
      body: jsonEncode(request),
    );
    var userResponse = jsonDecode(response.body);
    return userResponse;
  }

  Future<dynamic> removeService(serviceId) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String accessToken = prefs.getString('token').toString();

    final response = await client.delete(
      Uri.parse('${AppConstants.appApiLink}/carts/$serviceId'),
      headers: {"Authorization": "Bearer $accessToken"},
    );

    return jsonDecode(response.body);
  }

  Future<dynamic> deleteCart() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String accessToken = prefs.getString('token').toString();

    final response = await client.delete(
      Uri.parse('${AppConstants.appApiLink}/carts'),
      headers: {"Authorization": "Bearer $accessToken"},
    );

    return jsonDecode(response.body);
  }

  Future<dynamic> updateCart({
    required int cartId,
    required int quantity,
  }) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();

    String accessToken = prefs.getString('token') ?? "";

    var response = await client.patch(
      Uri.parse('${AppConstants.appApiLink}/carts/$cartId'),
      headers: {
        "Content-Type": "application/json",
        "Authorization": "Bearer $accessToken",
      },
      body: jsonEncode({"qty": quantity}),
    );

    var userResponse = jsonDecode(response.body);
    return userResponse;
  }

  Future<dynamic> createBooking(cartId, workDate, workTime) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String accessToken = prefs.getString('token').toString();

    var request = {
      "cartId": cartId,
      "workDate": workDate,
      "workTime": workTime,
    };

    var response = await client.post(
      Uri.parse('${AppConstants.appApiLink}/bookings'),
      headers: {
        "Content-Type": "application/json",
        "Authorization": "Bearer $accessToken",
      },
      body: jsonEncode(request),
    );
    var userResponse = jsonDecode(response.body);
    return userResponse;
  }
}

class BookingsApi {
  var client = AuthHttpClient();

  Future<dynamic> getBookings({int page = 1, int? limit}) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String accessToken = prefs.getString('token').toString();

    String url = '${AppConstants.appApiLink}/bookings?page=$page';
    if (limit != null) {
      url += '&limit=$limit';
    }

    final response = await client.get(
      Uri.parse(url),
      headers: {"Authorization": "Bearer $accessToken"},
    );
    return jsonDecode(response.body);
  }

  Future<dynamic> getBookingsDetails(bookingId) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String accessToken = prefs.getString('token').toString();
    final response = await client.get(
      Uri.parse('${AppConstants.appApiLink}/bookings/$bookingId'),
      headers: {"Authorization": "Bearer $accessToken"},
    );
    return jsonDecode(response.body);
  }

  Future<dynamic> cancelBookingsDetails(
    int bookingId,
    String cancelStatus,
  ) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String accessToken = prefs.getString('token').toString();

    var request = {"workStatus": cancelStatus};

    final response = await client.patch(
      Uri.parse('${AppConstants.appApiLink}/bookings/$bookingId'),
      headers: {
        "Authorization": "Bearer $accessToken",
        "Content-Type": "application/json",
      },
      body: jsonEncode(request),
    );

    return jsonDecode(response.body);
  }

  Future<dynamic> bookingsPayment(int bookingId) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String accessToken = prefs.getString('token').toString();

    var request = {"bookingId": bookingId};

    final response = await client.post(
      Uri.parse('${AppConstants.appApiLink}/payments/create'),
      headers: {
        "Authorization": "Bearer $accessToken",
        "Content-Type": "application/json",
      },
      body: jsonEncode(request),
    );

    return jsonDecode(response.body);
  }

  Future<dynamic> verifyPayment(String orderId) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String accessToken = prefs.getString('token').toString();

    final response = await client.get(
      Uri.parse('${AppConstants.appApiLink}/payments/verify/$orderId'),
      headers: {
        "Authorization": "Bearer $accessToken",
        "Content-Type": "application/json",
      },
    );

    return jsonDecode(response.body);
  }

  Future<dynamic> refundPayment(int bookingId, String reason) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String accessToken = prefs.getString('token').toString();

    final response = await client.post(
      Uri.parse('${AppConstants.appApiLink}/payments/refund/$bookingId'),
      headers: {
        "Authorization": "Bearer $accessToken",
        "Content-Type": "application/json",
      },
      body: jsonEncode({"reason": reason}),
    );

    return jsonDecode(response.body);
  }
}

class ProfileApi {
  var client = AuthHttpClient();

  Future<dynamic> getProfile() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String accessToken = prefs.getString('token').toString();
    final response = await client.get(
      Uri.parse('${AppConstants.appApiLink}/users/me'),
      headers: {"Authorization": "Bearer $accessToken"},
    );
    return jsonDecode(response.body);
  }

  Future<dynamic> updateProfile(String fullName, String mail) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String accessToken = prefs.getString('token').toString();

    var request = {"name": fullName, "email": mail};

    var response = await client.patch(
      Uri.parse('${AppConstants.appApiLink}/users/me'),
      headers: {
        "Content-Type": "application/json",
        "Authorization": "Bearer $accessToken",
      },
      body: jsonEncode(request),
    );
    var userResponse = jsonDecode(response.body);
    return userResponse;
  }
}

class TransactionApi {
  var client = AuthHttpClient();

  Future<dynamic> getTransactions() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String accessToken = prefs.getString('token').toString();
    final response = await client.get(
      Uri.parse('${AppConstants.appApiLink}/users/transactions'),
      headers: {"Authorization": "Bearer $accessToken"},
    );
    return jsonDecode(response.body);
  }

  Future<dynamic> getTransactionDetails(int transactionId) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();

    String accessToken = prefs.getString('token').toString();

    final response = await client.get(
      Uri.parse('${AppConstants.appApiLink}/users/transactions/$transactionId'),
      headers: {"Authorization": "Bearer $accessToken"},
    );

    return jsonDecode(response.body);
  }
}

class AddressApi {
  var client = AuthHttpClient();

  Future<dynamic> getAddress() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String accessToken = prefs.getString('token').toString();
    final response = await client.get(
      Uri.parse('${AppConstants.appApiLink}/users/addresses'),
      headers: {"Authorization": "Bearer $accessToken"},
    );
    return jsonDecode(response.body);
  }

  Future<dynamic> addAddress(
    double latitude,
    double longitude,
    String state,
    String city,
    String address,
    String pincode,
    String name,
    String flatHouse,
    String landmark,
    bool isDefault,
    String tag,
  ) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String accessToken = prefs.getString('token').toString();

    var request = {
      "latitude": latitude.toString(),
      "longitude": longitude.toString(),
      "state": state,
      "city": city,
      "address": address,
      "pincode": pincode,
      "secondaryName": name,
      "houseFlat": flatHouse,
      "landmark": landmark,
      "isDefault": isDefault,
      "tag": tag,
    };

    var response = await client.post(
      Uri.parse('${AppConstants.appApiLink}/users/addresses'),
      headers: {
        "Content-Type": "application/json",
        "Authorization": "Bearer $accessToken",
      },
      body: jsonEncode(request),
    );
    var userResponse = jsonDecode(response.body);
    return userResponse;
  }

  Future<dynamic> editAddress({
    required int addressId,
    required String latitude,
    required String longitude,
    required String state,
    required String city,
    required String address,
    required String pincode,
    required String secondaryName,
    required String houseFlat,
    required String landmark,
    required bool isDefault,
    required String tag,
  }) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String accessToken = prefs.getString('token') ?? "";

    var response = await client.patch(
      Uri.parse('${AppConstants.appApiLink}/users/addresses/$addressId'),
      headers: {
        "Content-Type": "application/json",
        "Authorization": "Bearer $accessToken",
      },
      body: jsonEncode({
        "latitude": latitude,
        "longitude": longitude,
        "state": state,
        "city": city,
        "address": address,
        "pincode": pincode,
        "secondaryName": secondaryName,
        "houseFlat": houseFlat,
        "landmark": landmark,
        "isDefault": isDefault,
        "tag": tag,
      }),
    );

    return jsonDecode(response.body);
  }

  Future<dynamic> makeDefaultAddress({
    required int addressId,
    required bool isDefault,
  }) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();

    String accessToken = prefs.getString('token') ?? "";

    final response = await client.patch(
      Uri.parse('${AppConstants.appApiLink}/users/addresses/$addressId'),
      headers: {
        "Content-Type": "application/json",
        "Authorization": "Bearer $accessToken",
      },
      body: jsonEncode({"isDefault": isDefault}),
    );

    return jsonDecode(response.body);
  }
}
