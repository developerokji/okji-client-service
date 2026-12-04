// import 'package:equatable/equatable.dart';
//
// class DefaultAddressModel extends Equatable {
//   final int id;
//   final int userId;
//   final String secondaryName;
//   final String state;
//   final String city;
//   final String address;
//   final String houseFlat;
//   final String landmark;
//   final String pincode;
//   final double latitude;
//   final double longitude;
//   final String tag;
//   final int isDefault;
//   final String createdAt;
//   final String updatedAt;
//
//   const DefaultAddressModel({
//     required this.id,
//     required this.userId,
//     required this.secondaryName,
//     required this.state,
//     required this.city,
//     required this.address,
//     required this.houseFlat,
//     required this.landmark,
//     required this.pincode,
//     required this.latitude,
//     required this.longitude,
//     required this.tag,
//     required this.isDefault,
//     required this.createdAt,
//     required this.updatedAt,
//   });
//
//   factory DefaultAddressModel.fromJson(Map<String, dynamic> json) {
//     return DefaultAddressModel(
//       id: json['id'] ?? 0,
//       userId: json['user_id'] ?? 0,
//       secondaryName: json['secondary_name'] ?? '',
//       state: json['state'] ?? '',
//       city: json['city'] ?? '',
//       address: json['address'] ?? '',
//       houseFlat: json['house_flat'] ?? '',
//       landmark: json['landmark'] ?? '',
//       pincode: json['pincode'] ?? '',
//       latitude: json['latitude'] ?? 0.0,
//       longitude: json['longitude'] ?? 0.0,
//       tag: json['tag'] ?? '',
//       isDefault: json['is_default'] ?? 0,
//       createdAt: json['created_at'] ?? '',
//       updatedAt: json['updated_at'] ?? '',
//     );
//   }
//
//   factory DefaultAddressModel.object() {
//     return const DefaultAddressModel(
//       id: 0,
//       userId: 0,
//       secondaryName: '',
//       state: '',
//       city: '',
//       address: '',
//       houseFlat: '',
//       landmark: '',
//       pincode: '',
//       latitude: 0.0,
//       longitude: 0.0,
//       tag: '',
//       isDefault: 0,
//       createdAt: '',
//       updatedAt: '',
//     );
//   }
//
//   Map<String, dynamic> toJson() {
//     return {
//       "id": id,
//       "user_id": userId,
//       "secondary_name": secondaryName,
//       "state": state,
//       "city": city,
//       "address": address,
//       "house_flat": houseFlat,
//       "landmark": landmark,
//       "pincode": pincode,
//       "latitude": latitude,
//       "longitude": longitude,
//       "tag": tag,
//       "is_default": isDefault,
//       "created_at": createdAt,
//       "updated_at": updatedAt,
//     };
//   }
//
//   DefaultAddressModel copyWith({
//     int? id,
//     int? userId,
//     String? secondaryName,
//     String? state,
//     String? city,
//     String? address,
//     String? houseFlat,
//     String? landmark,
//     String? pincode,
//     String? latitude,
//     String? longitude,
//     String? tag,
//     int? isDefault,
//     String? createdAt,
//     String? updatedAt,
//   }) {
//     return DefaultAddressModel(
//       id: id ?? this.id,
//       userId: userId ?? this.userId,
//       secondaryName: secondaryName ?? this.secondaryName,
//       state: state ?? this.state,
//       city: city ?? this.city,
//       address: address ?? this.address,
//       houseFlat: houseFlat ?? this.houseFlat,
//       landmark: landmark ?? this.landmark,
//       pincode: pincode ?? this.pincode,
//       latitude: latitude ?? this.latitude,
//       longitude: longitude ?? this.longitude,
//       tag: tag ?? this.tag,
//       isDefault: isDefault ?? this.isDefault,
//       createdAt: createdAt ?? this.createdAt,
//       updatedAt: updatedAt ?? this.updatedAt,
//     );
//   }
//
//   @override
//   List<Object?> get props => [
//     id,
//     userId,
//     secondaryName,
//     state,
//     city,
//     address,
//     houseFlat,
//     landmark,
//     pincode,
//     latitude,
//     longitude,
//     tag,
//     isDefault,
//     createdAt,
//     updatedAt,
//   ];
// }

import 'package:equatable/equatable.dart';

class DefaultAddressModel extends Equatable {
  final int id;
  final int userId;
  final String secondaryName;
  final String state;
  final String city;
  final String address;
  final String houseFlat;
  final String landmark;
  final String pincode;
  final double latitude;
  final double longitude;
  final String tag;
  final int isDefault;
  final String createdAt;
  final String updatedAt;

  const DefaultAddressModel({
    required this.id,
    required this.userId,
    required this.secondaryName,
    required this.state,
    required this.city,
    required this.address,
    required this.houseFlat,
    required this.landmark,
    required this.pincode,
    required this.latitude,
    required this.longitude,
    required this.tag,
    required this.isDefault,
    required this.createdAt,
    required this.updatedAt,
  });

  factory DefaultAddressModel.fromJson(Map<String, dynamic> json) {
    return DefaultAddressModel(
      id: json['id'] ?? 0,
      userId: json['userId'] ?? json['user_id'] ?? 0,
      secondaryName: json['secondaryName'] ?? json['secondary_name'] ?? '',
      state: json['state'] ?? '',
      city: json['city'] ?? '',
      address: json['address'] ?? '',
      houseFlat: json['houseFlat'] ?? json['house_flat'] ?? '',
      landmark: json['landmark'] ?? '',
      pincode: json['pincode']?.toString() ?? '',
      latitude: json['latitude'] is num
          ? (json['latitude'] as num).toDouble()
          : double.tryParse(json['latitude']?.toString() ?? '0') ?? 0.0,
      longitude: json['longitude'] is num
          ? (json['longitude'] as num).toDouble()
          : double.tryParse(json['longitude']?.toString() ?? '0') ?? 0.0,
      tag: json['tag'] ?? '',
      isDefault: json['is_default'] is int
          ? json['is_default']
          : (json['isDefault'] == true || json['is_default'] == 1 ? 1 : 0),
      createdAt: json['createdAt'] ?? json['created_at'] ?? '',
      updatedAt: json['updatedAt'] ?? json['updated_at'] ?? '',
    );
  }

  factory DefaultAddressModel.object() {
    return const DefaultAddressModel(
      id: 0,
      userId: 0,
      secondaryName: '',
      state: '',
      city: '',
      address: '',
      houseFlat: '',
      landmark: '',
      pincode: '',
      latitude: 0.0,
      longitude: 0.0,
      tag: '',
      isDefault: 0,
      createdAt: '',
      updatedAt: '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "id": id,
      "user_id": userId,
      "secondary_name": secondaryName,
      "state": state,
      "city": city,
      "address": address,
      "house_flat": houseFlat,
      "landmark": landmark,
      "pincode": pincode,
      "latitude": latitude,
      "longitude": longitude,
      "tag": tag,
      "is_default": isDefault,
      "created_at": createdAt,
      "updated_at": updatedAt,
    };
  }

  DefaultAddressModel copyWith({
    int? id,
    int? userId,
    String? secondaryName,
    String? state,
    String? city,
    String? address,
    String? houseFlat,
    String? landmark,
    String? pincode,
    double? latitude,
    double? longitude,
    String? tag,
    int? isDefault,
    String? createdAt,
    String? updatedAt,
  }) {
    return DefaultAddressModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      secondaryName: secondaryName ?? this.secondaryName,
      state: state ?? this.state,
      city: city ?? this.city,
      address: address ?? this.address,
      houseFlat: houseFlat ?? this.houseFlat,
      landmark: landmark ?? this.landmark,
      pincode: pincode ?? this.pincode,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      tag: tag ?? this.tag,
      isDefault: isDefault ?? this.isDefault,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  List<Object?> get props => [
    id,
    userId,
    secondaryName,
    state,
    city,
    address,
    houseFlat,
    landmark,
    pincode,
    latitude,
    longitude,
    tag,
    isDefault,
    createdAt,
    updatedAt,
  ];
}
