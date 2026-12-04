import 'package:equatable/equatable.dart';

class CartSummaryModel extends Equatable {
  final double subtotal;
  final double platformFee;
  final double visitingFee;
  final double total;

  const CartSummaryModel({
    required this.subtotal,
    required this.platformFee,
    required this.visitingFee,
    required this.total,
  });

  factory CartSummaryModel.fromJson(Map<String, dynamic> json) {
    return CartSummaryModel(
      subtotal: (json['subtotal'] ?? 0).toDouble(),
      platformFee: (json['platformFee'] ?? 0).toDouble(),
      visitingFee: (json['visitingFee'] ?? 0).toDouble(),
      total: (json['grandTotal'] ?? 0).toDouble(),
    );
  }

  factory CartSummaryModel.object() {
    return CartSummaryModel(
      subtotal: 0.0,
      platformFee: 0.0,
      visitingFee: 0.0,
      total: 0.0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "subtotal": subtotal,
      "platformFee": platformFee,
      "visitingFee": visitingFee,
      "total": total,
    };
  }

  CartSummaryModel copyWith({
    double? subtotal,
    double? platformFee,
    double? visitingFee,
    double? total,
  }) {
    return CartSummaryModel(
      subtotal: subtotal ?? this.subtotal,
      platformFee: platformFee ?? this.platformFee,
      visitingFee: visitingFee ?? this.visitingFee,
      total: total ?? this.total,
    );
  }

  @override
  List<Object?> get props => [subtotal, platformFee, visitingFee, total];
}
