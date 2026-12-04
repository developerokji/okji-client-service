import 'package:equatable/equatable.dart';
import 'SubCategoryModel.dart';

class CategoryModel extends Equatable {
  final int id;
  final String name;
  final String imagePath;
  final String status;
  final List<SubCategoryModel> subCategories;

  const CategoryModel({
    required this.id,
    required this.name,
    required this.imagePath,
    required this.status,
    required this.subCategories,
  });

  factory CategoryModel.fromJson(Map<String, dynamic> json) {
    return CategoryModel(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      imagePath: json['imagePath'] ?? '',
      status: json['status'] ?? '',
      subCategories: (json['subCategories'] as List? ?? [])
          .map((e) => SubCategoryModel.fromJson(e))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "id": id,
      "name": name,
      "imagePath": imagePath,
      "status": status,
      "subCategories": subCategories.map((e) => e.toJson()).toList(),
    };
  }

  CategoryModel copyWith({
    int? id,
    String? name,
    String? category,
    String? imagePath,
    String? status,
    List<SubCategoryModel>? subCategories,
  }) {
    return CategoryModel(
      id: id ?? this.id,
      name: name ?? this.name,
      imagePath: imagePath ?? this.imagePath,
      status: status ?? this.status,
      subCategories: subCategories ?? this.subCategories,
    );
  }

  @override
  List<Object?> get props => [id, name, imagePath, status, subCategories];
}
