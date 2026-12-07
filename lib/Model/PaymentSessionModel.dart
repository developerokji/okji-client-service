import 'package:equatable/equatable.dart';

class PaymentSessionModel extends Equatable {
  final int transactionId;
  final String paymentSessionId;
  final String orderId;
  final double amount;
  final String environment;
  final bool isNew;

  const PaymentSessionModel({
    required this.transactionId,
    required this.paymentSessionId,
    required this.orderId,
    required this.amount,
    this.environment = 'sandbox',
    required this.isNew,
  });

  factory PaymentSessionModel.fromJson(Map<String, dynamic> json) {
    return PaymentSessionModel(
      transactionId: json['transactionId'] ?? 0,
      paymentSessionId: json['paymentSessionId'] ?? '',
      orderId: json['orderId'] ?? '',
      amount: double.tryParse((json['amount'] ?? 0).toString()) ?? 0.0,
      environment: (json['environment'] ?? 'sandbox').toString(),
      isNew: json['isNew'] ?? false,
    );
  }

  factory PaymentSessionModel.object() {
    return const PaymentSessionModel(
      transactionId: 0,
      paymentSessionId: '',
      orderId: '',
      amount: 0.0,
      environment: 'sandbox',
      isNew: false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "transactionId": transactionId,
      "paymentSessionId": paymentSessionId,
      "orderId": orderId,
      "amount": amount,
      "isNew": isNew,
    };
  }

  PaymentSessionModel copyWith({
    int? transactionId,
    String? paymentSessionId,
    String? orderId,
    double? amount,
    bool? isNew,
  }) {
    return PaymentSessionModel(
      transactionId: transactionId ?? this.transactionId,
      paymentSessionId: paymentSessionId ?? this.paymentSessionId,
      orderId: orderId ?? this.orderId,
      amount: amount ?? this.amount,
      isNew: isNew ?? this.isNew,
    );
  }

  @override
  List<Object?> get props => [
    transactionId,
    paymentSessionId,
    orderId,
    amount,
    isNew,
  ];
}
