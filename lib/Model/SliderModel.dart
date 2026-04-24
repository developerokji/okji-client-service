import 'package:equatable/equatable.dart';

class SliderModel extends Equatable {
  final int id;
  final String imagesLink;

  const SliderModel({required this.id, required this.imagesLink});

  factory SliderModel.fromJson(Map<String, dynamic> json) {
    return SliderModel(
      id: json['id'] ?? 0,
      imagesLink: json['banner_img_path'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {"id": id, "banner_img_path": imagesLink};
  }

  // 🔥 VERY IMPORTANT (used in real apps)
  SliderModel copyWith({int? id, String? imagesLink}) {
    return SliderModel(
      id: id ?? this.id,
      imagesLink: imagesLink ?? this.imagesLink,
    );
  }

  @override
  List<Object?> get props => [id, imagesLink];
}
