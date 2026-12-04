import 'package:equatable/equatable.dart';

class SubCategoryModel extends Equatable {
  final int id;
  final String subCategoryName;
  final String subCategoryImage;
  final String status;
  final int categoryId;
  final String categoryName;

  const SubCategoryModel({
    required this.id,
    required this.subCategoryName,
    required this.subCategoryImage,
    required this.status,
    required this.categoryId,
    required this.categoryName,
  });

  factory SubCategoryModel.fromJson(Map<String, dynamic> json) {
    return SubCategoryModel(
      id: json['id'] ?? 0,
      subCategoryName: json['name'] ?? '',
      subCategoryImage: json['imagePath'] ?? '',
      status: json['status'] ?? '',
      categoryId: json['categoryId'] ?? 0,
      categoryName: json['categoryName'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "id": id,
      "name": subCategoryName,
      "image_path": subCategoryImage,
      "status": status,
      "categoryId": categoryId,
      "categoryName": categoryName,
    };
  }

  SubCategoryModel copyWith({
    int? id,
    String? subCategoryName,
    String? subCategoryImage,
    String? status,
    int? categoryId,
    String? categoryName,
  }) {
    return SubCategoryModel(
      id: id ?? this.id,
      subCategoryName: subCategoryName ?? this.subCategoryName,
      subCategoryImage: subCategoryImage ?? this.subCategoryImage,
      status: status ?? this.status,
      categoryId: categoryId ?? this.categoryId,
      categoryName: categoryName ?? this.categoryName,
    );
  }

  @override
  List<Object?> get props => [
    id,
    subCategoryName,
    subCategoryImage,
    status,
    categoryId,
    categoryName,
  ];
}
