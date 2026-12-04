import 'package:equatable/equatable.dart';
import 'package:okji/Model/CartAddressModel.dart';
import 'package:okji/Model/CartItemModel.dart';
import 'package:okji/Model/CartSummaryModel.dart';

class CartModel extends Equatable {
  final int id;
  final int userId;
  final int totalItems;
  final List<CartItemModel> items;
  final DefaultAddressModel defaultAddress;
  final CartSummaryModel summary;
  final String createdAt;
  final String updatedAt;

  const CartModel({
    required this.id,
    required this.userId,
    required this.totalItems,
    required this.items,
    required this.defaultAddress,
    required this.summary,
    required this.createdAt,
    required this.updatedAt,
  });

  factory CartModel.fromJson(Map<String, dynamic> json) {
    return CartModel(
      id: json['id'] ?? 0,
      userId: json['userId'] ?? 0,
      totalItems: json['totalItems'] ?? 0,

      items: (json['items'] as List<dynamic>? ?? [])
          .map((e) => CartItemModel.fromJson(e))
          .toList(),

      defaultAddress: json['defaultAddress'] != {}
          ? DefaultAddressModel.fromJson(json['defaultAddress'])
          : DefaultAddressModel.object(),

      summary: json['summary'] != {}
          ? CartSummaryModel.fromJson(json['summary'])
          : CartSummaryModel.object(),

      createdAt: json['createdAt'] ?? '',
      updatedAt: json['updatedAt'] ?? '',
    );
  }

  factory CartModel.object() {
    return CartModel(
      id: 0,
      userId: 0,
      totalItems: 0,
      items: const [],
      defaultAddress: DefaultAddressModel.object(),
      summary: CartSummaryModel.object(),
      createdAt: '',
      updatedAt: '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "id": id,
      "userId": userId,
      "totalItems": totalItems,
      "items": items.map((e) => e.toJson()).toList(),
      "defaultAddress": defaultAddress.toJson(),
      "summary": summary.toJson(),
      "createdAt": createdAt,
      "updatedAt": updatedAt,
    };
  }

  CartModel copyWith({
    int? id,
    int? userId,
    int? totalItems,
    List<CartItemModel>? items,
    DefaultAddressModel? defaultAddress,
    CartSummaryModel? summary,
    String? createdAt,
    String? updatedAt,
  }) {
    return CartModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      totalItems: totalItems ?? this.totalItems,
      items: items ?? this.items,
      defaultAddress: defaultAddress ?? this.defaultAddress,
      summary: summary ?? this.summary,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  List<Object?> get props => [
    id,
    userId,
    totalItems,
    items,
    defaultAddress,
    summary,
    createdAt,
    updatedAt,
  ];
}
