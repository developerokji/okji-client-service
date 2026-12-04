import 'package:equatable/equatable.dart';

class ServiceCartModel extends Equatable {
  final String name;
  final double price;
  final double salePrice;
  final double activePrice;
  final String image;

  const ServiceCartModel({
    required this.name,
    required this.price,
    required this.salePrice,
    required this.activePrice,
    required this.image,
  });

  factory ServiceCartModel.fromJson(Map<String, dynamic>? json) {
    return ServiceCartModel(
      name: json?['name'] ?? '',
      price: (json?['price'] ?? 0).toDouble(),
      salePrice: (json?['salePrice'] ?? 0).toDouble(),
      activePrice: (json?['activePrice'] ?? 0).toDouble(),
      image: json?['image'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "name": name,
      "price": price,
      "salePrice": salePrice,
      "activePrice": activePrice,
      "image": image,
    };
  }

  ServiceCartModel copyWith({
    String? name,
    double? price,
    double? salePrice,
    double? activePrice,
    String? image,
  }) {
    return ServiceCartModel(
      name: name ?? this.name,
      price: price ?? this.price,
      salePrice: salePrice ?? this.salePrice,
      activePrice: activePrice ?? this.activePrice,
      image: image ?? this.image,
    );
  }

  @override
  List<Object?> get props => [name, price, salePrice, activePrice, image];
}
