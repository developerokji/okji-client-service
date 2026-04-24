class ServiceModel {
  String id;
  String title;
  String image;

  ServiceModel({required this.id, required this.title, required this.image});
}

// factory ServiceModel.fromJson(Map<String, dynamic> json) {
//   return ServiceModel(
//     id: json['id'],
//     name: json['name'],
//     imageUrl: json['imageUrl'],
//   );
// }
//
// Map<String, dynamic> toJson() {
//   return {'id': id, 'name': name, 'imageUrl': imageUrl};
// }
