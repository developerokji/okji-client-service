import 'package:equatable/equatable.dart';

class TransactionModel extends Equatable {
  final int id;
  final String paymentType;
  final String paymentFor;
  final int userId;
  final int bookingsId;
  final int subscriptionId;
  final int? clientId;
  final String? email;
  final String? phone;
  final String? workStatus;
  final double? bookingTotal;

  final String transactionId;

  final double amount;
  final double visitingFee;
  final double platformFee;
  final double finalPayment;

  final String? paymentMode;
  final String? gatewayReferenceNumber;
  final String? transactionMessage;

  final String cashAccount;
  final String paymentStatus;

  final String createdAt;
  final String updatedAt;

  final String gateway;
  final String gatewayOrderId;
  final String paymentSessionId;

  final GatewayResponseModel gatewayResponse;

  final int webhookProcessed;
  final int attemptNumber;

  final String? gatewayEvent;
  final String? error;

  const TransactionModel({
    required this.id,
    required this.paymentType,
    required this.paymentFor,
    required this.userId,
    required this.bookingsId,
    required this.subscriptionId,
    this.clientId,
    this.email,
    this.phone,
    this.workStatus,
    this.bookingTotal,
    required this.transactionId,
    required this.amount,
    required this.visitingFee,
    required this.platformFee,
    required this.finalPayment,
    this.paymentMode,
    this.gatewayReferenceNumber,
    this.transactionMessage,
    required this.cashAccount,
    required this.paymentStatus,
    required this.createdAt,
    required this.updatedAt,
    required this.gateway,
    required this.gatewayOrderId,
    required this.paymentSessionId,
    required this.gatewayResponse,
    required this.webhookProcessed,
    required this.attemptNumber,
    this.gatewayEvent,
    this.error,
  });

  factory TransactionModel.fromJson(Map<String, dynamic> json) {
    final rawBookingId =
        json['bookingId'] ?? json['booking_id'] ?? json['bookings_id'];
    final parsedBookingId = rawBookingId != null
        ? (int.tryParse(rawBookingId.toString()) ?? 0)
        : 0;

    final rawSubId = json['subscriptionId'] ?? json['subscription_id'];
    final parsedSubId = rawSubId != null
        ? (int.tryParse(rawSubId.toString()) ?? 0)
        : 0;

    final rawUserId = json['userId'] ?? json['user_id'];
    final parsedUserId = rawUserId != null
        ? (int.tryParse(rawUserId.toString()) ?? 0)
        : 0;

    final rawClientId = json['clientId'] ?? json['client_id'];
    final parsedClientId = rawClientId != null
        ? int.tryParse(rawClientId.toString())
        : null;

    final rawAmount = _toDouble(
      json['amount'] ?? json['booking_total'] ?? json['final_payment'],
    );
    final rawFinalPayment = _toDouble(
      json['final_payment'] ??
          json['finalPayment'] ??
          json['amount'] ??
          json['booking_total'],
    );

    String parsedPaymentFor =
        (json['payment_for'] ?? json['paymentFor'] ?? '').toString();
    if (parsedPaymentFor.isEmpty) {
      if (parsedSubId > 0) {
        parsedPaymentFor = 'Subscription';
      } else if (parsedBookingId > 0) {
        parsedPaymentFor = 'Booking';
      } else {
        parsedPaymentFor = 'Service Payment';
      }
    }

    String parsedPaymentType =
        (json['payment_type'] ?? json['paymentType'] ?? '').toString();
    if (parsedPaymentType.isEmpty) {
      parsedPaymentType = parsedPaymentFor;
    }

    return TransactionModel(
      id: json['id'] != null ? (int.tryParse(json['id'].toString()) ?? 0) : 0,

      paymentType: parsedPaymentType,
      paymentFor: parsedPaymentFor,

      userId: parsedUserId,
      bookingsId: parsedBookingId,
      subscriptionId: parsedSubId,
      clientId: parsedClientId,
      email: json['email']?.toString(),
      phone: json['phone']?.toString(),
      workStatus:
          json['work_status']?.toString() ?? json['workStatus']?.toString(),
      bookingTotal: _toDoubleNullable(
        json['booking_total'] ?? json['bookingTotal'],
      ),

      transactionId: (json['transactionId'] ??
              json['transaction_id'] ??
              json['id'] ??
              '')
          .toString(),

      amount: rawAmount > 0 ? rawAmount : rawFinalPayment,
      visitingFee: _toDouble(json['visiting_fee'] ?? json['visitingFee']),
      platformFee: _toDouble(json['platform_fee'] ?? json['platformFee']),
      finalPayment: rawFinalPayment > 0 ? rawFinalPayment : rawAmount,

      paymentMode: json['payment_mode']?.toString() ??
          json['paymentMode']?.toString() ??
          json['gateway']?.toString(),
      gatewayReferenceNumber: json['gateway_reference_number']?.toString() ??
          json['gatewayReferenceNumber']?.toString(),
      transactionMessage: json['transaction_message']?.toString() ??
          json['transactionMessage']?.toString() ??
          json['message']?.toString(),

      cashAccount:
          (json['cash_account'] ?? json['cashAccount'] ?? '').toString(),
      paymentStatus:
          (json['paymentStatus'] ?? json['payment_status'] ?? 'pending')
              .toString(),

      createdAt: (json['created_at'] ?? json['createdAt'] ?? '').toString(),
      updatedAt: (json['updated_at'] ?? json['updatedAt'] ?? '').toString(),

      gateway: (json['gateway'] ?? '').toString(),
      gatewayOrderId:
          (json['gatewayOrderId'] ?? json['gateway_order_id'] ?? '').toString(),
      paymentSessionId:
          (json['payment_session_id'] ?? json['paymentSessionId'] ?? '')
              .toString(),

      gatewayResponse: json['gateway_response'] != null ||
              json['gatewayResponse'] != null
          ? GatewayResponseModel.fromJson(
              json['gateway_response'] ?? json['gatewayResponse'] ?? {},
            )
          : const GatewayResponseModel(),

      webhookProcessed:
          json['webhook_processed'] ?? json['webhookProcessed'] ?? 0,

      attemptNumber: json['attempt_number'] ?? json['attemptNumber'] ?? 0,

      gatewayEvent: json['gateway_event']?.toString() ??
          json['gatewayEvent']?.toString(),
      error: json['error']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'payment_type': paymentType,
      'payment_for': paymentFor,
      'user_id': userId,
      'bookings_id': bookingsId,
      'subscription_id': subscriptionId,
      'client_id': clientId,
      'email': email,
      'phone': phone,
      'work_status': workStatus,
      'booking_total': bookingTotal,

      'transaction_id': transactionId,

      'amount': amount,
      'visiting_fee': visitingFee,
      'platform_fee': platformFee,
      'final_payment': finalPayment,

      'payment_mode': paymentMode,
      'gateway_reference_number': gatewayReferenceNumber,
      'transaction_message': transactionMessage,

      'cash_account': cashAccount,
      'payment_status': paymentStatus,

      'created_at': createdAt,
      'updated_at': updatedAt,

      'gateway': gateway,
      'gateway_order_id': gatewayOrderId,
      'payment_session_id': paymentSessionId,

      'gateway_response': gatewayResponse.toJson(),

      'webhook_processed': webhookProcessed,

      'attempt_number': attemptNumber,

      'gateway_event': gatewayEvent,
      'error': error,
    };
  }

  static double _toDouble(dynamic value) {
    if (value == null) return 0.0;

    if (value is num) {
      return value.toDouble();
    }

    return double.tryParse(value.toString()) ?? 0.0;
  }

  static double? _toDoubleNullable(dynamic value) {
    if (value == null) return null;

    if (value is num) {
      return value.toDouble();
    }

    return double.tryParse(value.toString());
  }

  @override
  List<Object?> get props => [
    id,
    paymentType,
    paymentFor,
    userId,
    bookingsId,
    subscriptionId,
    clientId,
    email,
    phone,
    workStatus,
    bookingTotal,
    transactionId,
    amount,
    visitingFee,
    platformFee,
    finalPayment,
    paymentMode,
    gatewayReferenceNumber,
    transactionMessage,
    cashAccount,
    paymentStatus,
    createdAt,
    updatedAt,
    gateway,
    gatewayOrderId,
    paymentSessionId,
    gatewayResponse,
    webhookProcessed,
    attemptNumber,
    gatewayEvent,
    error,
  ];
}

// ============================================================
// GATEWAY RESPONSE
// ============================================================

class GatewayResponseModel extends Equatable {
  final String? entity;
  final String? authId;
  final String? orderId;

  final bool? isCaptured;
  final double? orderAmount;

  final String? paymentTime;
  final String? authorization;

  final String? cfPaymentId;
  final String? errorDetails;

  final String? paymentGroup;
  final String? bankReference;

  final double? paymentAmount;

  final PaymentMethodModel? paymentMethod;

  final dynamic paymentOffers;

  final String? paymentStatus;
  final String? paymentMessage;
  final String? paymentCurrency;
  final String? paymentCompletionTime;

  final PaymentGatewayDetailsModel? paymentGatewayDetails;

  final String? paymentSessionId;

  const GatewayResponseModel({
    this.entity,
    this.authId,
    this.orderId,
    this.isCaptured,
    this.orderAmount,
    this.paymentTime,
    this.authorization,
    this.cfPaymentId,
    this.errorDetails,
    this.paymentGroup,
    this.bankReference,
    this.paymentAmount,
    this.paymentMethod,
    this.paymentOffers,
    this.paymentStatus,
    this.paymentMessage,
    this.paymentCurrency,
    this.paymentCompletionTime,
    this.paymentGatewayDetails,
    this.paymentSessionId,
  });

  factory GatewayResponseModel.fromJson(Map<String, dynamic> json) {
    return GatewayResponseModel(
      entity: json['entity'],
      authId: json['auth_id'],
      orderId: json['order_id'] ?? json['orderId'],

      isCaptured: json['is_captured'],

      orderAmount: _toDoubleNullable(json['order_amount']),

      paymentTime: json['payment_time'],
      authorization: json['authorization'],

      cfPaymentId: json['cf_payment_id']?.toString(),

      errorDetails: json['error_details'],

      paymentGroup: json['payment_group'],

      bankReference: json['bank_reference'],

      paymentAmount: _toDoubleNullable(json['payment_amount']),

      paymentMethod: json['payment_method'] != null
          ? PaymentMethodModel.fromJson(json['payment_method'])
          : null,

      paymentOffers: json['payment_offers'],

      paymentStatus: json['payment_status'],

      paymentMessage: json['payment_message'],

      paymentCurrency: json['payment_currency'],

      paymentCompletionTime: json['payment_completion_time'],

      paymentGatewayDetails: json['payment_gateway_details'] != null
          ? PaymentGatewayDetailsModel.fromJson(json['payment_gateway_details'])
          : null,

      paymentSessionId: json['paymentSessionId'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'entity': entity,
      'auth_id': authId,
      'order_id': orderId,
      'is_captured': isCaptured,
      'order_amount': orderAmount,
      'payment_time': paymentTime,
      'authorization': authorization,
      'cf_payment_id': cfPaymentId,
      'error_details': errorDetails,
      'payment_group': paymentGroup,
      'bank_reference': bankReference,
      'payment_amount': paymentAmount,
      'payment_method': paymentMethod?.toJson(),
      'payment_offers': paymentOffers,
      'payment_status': paymentStatus,
      'payment_message': paymentMessage,
      'payment_currency': paymentCurrency,
      'payment_completion_time': paymentCompletionTime,
      'payment_gateway_details': paymentGatewayDetails?.toJson(),
      'paymentSessionId': paymentSessionId,
    };
  }

  static double? _toDoubleNullable(dynamic value) {
    if (value == null) return null;

    if (value is num) {
      return value.toDouble();
    }

    return double.tryParse(value.toString());
  }

  @override
  List<Object?> get props => [
    entity,
    authId,
    orderId,
    isCaptured,
    orderAmount,
    paymentTime,
    authorization,
    cfPaymentId,
    errorDetails,
    paymentGroup,
    bankReference,
    paymentAmount,
    paymentMethod,
    paymentOffers,
    paymentStatus,
    paymentMessage,
    paymentCurrency,
    paymentCompletionTime,
    paymentGatewayDetails,
    paymentSessionId,
  ];
}

// ============================================================
// PAYMENT METHOD
// ============================================================

class PaymentMethodModel extends Equatable {
  final NetBankingModel? netbanking;

  const PaymentMethodModel({this.netbanking});

  factory PaymentMethodModel.fromJson(Map<String, dynamic> json) {
    return PaymentMethodModel(
      netbanking: json['netbanking'] != null
          ? NetBankingModel.fromJson(json['netbanking'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {'netbanking': netbanking?.toJson()};
  }

  @override
  List<Object?> get props => [netbanking];
}

// ============================================================
// NET BANKING
// ============================================================

class NetBankingModel extends Equatable {
  final String? channel;
  final String? netbankingIfsc;
  final dynamic netbankingBankCode;
  final String? netbankingBankName;
  final String? netbankingAccountNumber;

  const NetBankingModel({
    this.channel,
    this.netbankingIfsc,
    this.netbankingBankCode,
    this.netbankingBankName,
    this.netbankingAccountNumber,
  });

  factory NetBankingModel.fromJson(Map<String, dynamic> json) {
    return NetBankingModel(
      channel: json['channel'],
      netbankingIfsc: json['netbanking_ifsc'],
      netbankingBankCode: json['netbanking_bank_code'],
      netbankingBankName: json['netbanking_bank_name'],
      netbankingAccountNumber: json['netbanking_account_number'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'channel': channel,
      'netbanking_ifsc': netbankingIfsc,
      'netbanking_bank_code': netbankingBankCode,
      'netbanking_bank_name': netbankingBankName,
      'netbanking_account_number': netbankingAccountNumber,
    };
  }

  @override
  List<Object?> get props => [
    channel,
    netbankingIfsc,
    netbankingBankCode,
    netbankingBankName,
    netbankingAccountNumber,
  ];
}

// ============================================================
// PAYMENT GATEWAY DETAILS
// ============================================================

class PaymentGatewayDetailsModel extends Equatable {
  final String? gatewayName;
  final String? gatewayOrderId;
  final String? gatewayPaymentId;
  final String? gatewaySettlement;
  final String? gatewayStatusCode;
  final String? gatewayOrderReferenceId;

  const PaymentGatewayDetailsModel({
    this.gatewayName,
    this.gatewayOrderId,
    this.gatewayPaymentId,
    this.gatewaySettlement,
    this.gatewayStatusCode,
    this.gatewayOrderReferenceId,
  });

  factory PaymentGatewayDetailsModel.fromJson(Map<String, dynamic> json) {
    return PaymentGatewayDetailsModel(
      gatewayName: json['gateway_name'],
      gatewayOrderId: json['gateway_order_id'],
      gatewayPaymentId: json['gateway_payment_id'],
      gatewaySettlement: json['gateway_settlement'],
      gatewayStatusCode: json['gateway_status_code'],
      gatewayOrderReferenceId: json['gateway_order_reference_id'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'gateway_name': gatewayName,
      'gateway_order_id': gatewayOrderId,
      'gateway_payment_id': gatewayPaymentId,
      'gateway_settlement': gatewaySettlement,
      'gateway_status_code': gatewayStatusCode,
      'gateway_order_reference_id': gatewayOrderReferenceId,
    };
  }

  @override
  List<Object?> get props => [
    gatewayName,
    gatewayOrderId,
    gatewayPaymentId,
    gatewaySettlement,
    gatewayStatusCode,
    gatewayOrderReferenceId,
  ];
}
