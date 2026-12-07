import 'package:flutter_cashfree_pg_sdk/api/cferrorresponse/cferrorresponse.dart';
import 'package:flutter_cashfree_pg_sdk/api/cfpayment/cfwebcheckoutpayment.dart';
import 'package:flutter_cashfree_pg_sdk/api/cfpaymentgateway/cfpaymentgatewayservice.dart';
import 'package:flutter_cashfree_pg_sdk/api/cfsession/cfsession.dart';
import 'package:flutter_cashfree_pg_sdk/api/cftheme/cftheme.dart';
import 'package:flutter_cashfree_pg_sdk/utils/cfenums.dart';
import 'package:flutter_cashfree_pg_sdk/utils/cfexceptions.dart';
import 'package:okji/Model/PaymentSessionModel.dart';

class CashfreeService {
  static final CFPaymentGatewayService _gatewayService =
      CFPaymentGatewayService();

  /// Opens the Cashfree web checkout payment sheet.
  ///
  /// [session]      - PaymentSessionModel received from your backend API.
  /// [onAnyResult]  - Called with orderId on ANY SDK response:
  ///                  SUCCESS, PENDING, USER_DROPPED, or FAILED.
  ///                  Use this to always call verifyPayment on the backend.
  static void openPayment({
    required PaymentSessionModel session,
    required void Function(String orderId) onAnyResult,
  }) {
    // ─────────────────────────────────────────────────────────
    // Switch to CFEnvironment.PRODUCTION before going live.
    // ─────────────────────────────────────────────────────────
    final cfEnvironment = session.environment.toLowerCase() == 'production'
        ? CFEnvironment.PRODUCTION
        : CFEnvironment.SANDBOX;

    try {
      // 1. Build the payment session using orderId + paymentSessionId from backend
      final cfSession = CFSessionBuilder()
          .setEnvironment(cfEnvironment)
          .setOrderId(session.orderId)
          .setPaymentSessionId(session.paymentSessionId)
          .build();

      // 2. Build the checkout theme matching the app's primaryRed color
      final cfTheme = CFThemeBuilder()
          .setNavigationBarBackgroundColorColor('#C0392B')
          .setNavigationBarTextColor('#FFFFFF')
          .setPrimaryFont('Roboto')
          .setSecondaryFont('Roboto')
          .build();

      // 3. Build the web checkout payment object (current recommended approach)
      final cfWebCheckoutPayment = CFWebCheckoutPaymentBuilder()
          .setSession(cfSession)
          .setTheme(cfTheme)
          .build();

      // 4. Register callbacks BEFORE calling doPayment.
      //    Both onVerify (success) and onError (failure/cancel/dropped)
      //    call the same onAnyResult so backend always gets a verify call.
      _gatewayService.setCallback(
        // onVerify — SDK reports SUCCESS
        (String orderId) {
          onAnyResult(orderId);
        },
        // onError — SDK reports FAILED / USER_DROPPED / PENDING / CANCEL
        (CFErrorResponse errorResponse, String orderId) {
          onAnyResult(orderId);
        },
      );

      // 5. Launch the checkout sheet
      _gatewayService.doPayment(cfWebCheckoutPayment);
    } on CFException {
      // CFException means SDK couldn't even launch — orderId still known
      onAnyResult(session.orderId);
    }
  }
}
