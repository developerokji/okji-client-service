import 'package:equatable/equatable.dart';

class ServiceModel extends Equatable {
  final int id;
  final String name;
  final String imagePath;
  final int subCategoryId;
  final String serviceDescription;
  final String serviceIncluded;
  final String serviceExcluded;
  final double price;
  final double salePrice;
  final String status;
  final String createdAt;
  final int categoryId;
  final String subCategoryName;
  final String categoryName;

  const ServiceModel({
    required this.id,
    required this.name,
    required this.imagePath,
    required this.subCategoryId,
    required this.serviceDescription,
    required this.serviceIncluded,
    required this.serviceExcluded,
    required this.price,
    required this.salePrice,
    required this.status,
    required this.createdAt,
    required this.categoryId,
    required this.subCategoryName,
    required this.categoryName,
  });

  // 🔥 FROM JSON
  factory ServiceModel.fromJson(Map<String, dynamic> json) {
    return ServiceModel(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      imagePath: json['imagePath'] ?? '', // null safe
      subCategoryId: json['subCategoryId'] ?? 0,
      serviceDescription: json['serviceDescription'] ?? '',
      serviceIncluded: json['serviceIncluded'] ?? '',
      serviceExcluded: json['serviceExcluded'] ?? '',
      price: (json['price'] ?? 0).toDouble(),
      salePrice: (json['salePrice'] ?? 0).toDouble(),
      status: json['status'] ?? '',
      createdAt: json['createdAt'] ?? '',
      categoryId: json['categoryId'] ?? 0,
      subCategoryName: json['subCategoryName'] ?? '',
      categoryName: json['categoryName'] ?? '',
    );
  }

  // 🔥 TO JSON
  Map<String, dynamic> toJson() {
    return {
      "id": id,
      "name": name,
      "imagePath": imagePath,
      "subCategoryId": subCategoryId,
      "serviceDescription": serviceDescription,
      "serviceIncluded": serviceIncluded,
      "serviceExcluded": serviceExcluded,
      "price": price,
      "salePrice": salePrice,
      "status": status,
      "createdAt": createdAt,
      "categoryId": categoryId,
      "subCategoryName": subCategoryName,
      "categoryName": categoryName,
    };
  }

  // 🔥 COPY WITH
  ServiceModel copyWith({
    int? id,
    String? name,
    String? imagePath,
    int? subCategoryId,
    String? serviceDescription,
    String? serviceIncluded,
    String? serviceExcluded,
    double? price,
    double? salePrice,
    String? status,
    String? createdAt,
    int? categoryId,
    String? subCategoryName,
    String? categoryName,
  }) {
    return ServiceModel(
      id: id ?? this.id,
      name: name ?? this.name,
      imagePath: imagePath ?? this.imagePath,
      subCategoryId: subCategoryId ?? this.subCategoryId,
      serviceDescription: serviceDescription ?? this.serviceDescription,
      serviceIncluded: serviceIncluded ?? this.serviceIncluded,
      serviceExcluded: serviceExcluded ?? this.serviceExcluded,
      price: price ?? this.price,
      salePrice: salePrice ?? this.salePrice,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      categoryId: categoryId ?? this.categoryId,
      subCategoryName: subCategoryName ?? this.subCategoryName,
      categoryName: categoryName ?? this.categoryName,
    );
  }

  @override
  List<Object?> get props => [
    id,
    name,
    imagePath,
    subCategoryId,
    serviceDescription,
    serviceIncluded,
    serviceExcluded,
    price,
    salePrice,
    status,
    createdAt,
    categoryId,
    subCategoryName,
    categoryName,
  ];
}
