import 'package:equatable/equatable.dart';
import 'package:okji/Model/ServiceCartModel.dart';

class CartItemModel extends Equatable {
  final int id;
  final int clientId;
  final int serviceId;
  final int qty;
  final ServiceCartModel service;
  final double itemTotal;
  final String createdAt;

  const CartItemModel({
    required this.id,
    required this.clientId,
    required this.serviceId,
    required this.qty,
    required this.service,
    required this.itemTotal,
    required this.createdAt,
  });

  factory CartItemModel.fromJson(Map<String, dynamic> json) {
    return CartItemModel(
      id: json['id'] ?? 0,
      clientId: json['clientId'] ?? 0,
      serviceId: json['serviceId'] ?? 0,
      qty: json['qty'] ?? 0,
      service: ServiceCartModel.fromJson(json['service']),
      itemTotal: (json['itemTotal'] ?? 0).toDouble(),
      createdAt: json['createdAt'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "id": id,
      "clientId": clientId,
      "serviceId": serviceId,
      "qty": qty,
      "service": service.toJson(),
      "itemTotal": itemTotal,
      "createdAt": createdAt,
    };
  }

  CartItemModel copyWith({
    int? id,
    int? clientId,
    int? serviceId,
    int? qty,
    ServiceCartModel? service,
    double? itemTotal,
    String? createdAt,
  }) {
    return CartItemModel(
      id: id ?? this.id,
      clientId: clientId ?? this.clientId,
      serviceId: serviceId ?? this.serviceId,
      qty: qty ?? this.qty,
      service: service ?? this.service,
      itemTotal: itemTotal ?? this.itemTotal,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  List<Object?> get props => [
    id,
    clientId,
    serviceId,
    qty,
    service,
    itemTotal,
    createdAt,
  ];
}
