import 'package:equatable/equatable.dart';

class AddressModel extends Equatable {
  final int id;
  final int userId;
  final String state;
  final String city;
  final String? secondaryName;
  final String? houseFlat;
  final String? landmark;
  final String address;
  final String pincode;
  final String latitude;
  final String longitude;
  final String? tag;
  final bool? isDefault;
  final String createdAt;
  final String updatedAt;

  const AddressModel({
    required this.id,
    required this.userId,
    required this.state,
    required this.city,
    this.secondaryName,
    this.houseFlat,
    this.landmark,
    required this.address,
    required this.pincode,
    required this.latitude,
    required this.longitude,
    this.tag,
    this.isDefault,
    required this.createdAt,
    required this.updatedAt,
  });

  factory AddressModel.fromJson(Map<String, dynamic> json) {
    return AddressModel(
      id: json['id'] ?? 0,
      userId: json['userId'] ?? 0,
      secondaryName: json['secondaryName'],
      state: json['state'] ?? '',
      city: json['city'] ?? '',
      address: json['address'] ?? '',
      houseFlat: json['houseFlat'],
      landmark: json['landmark'],
      pincode: json['pincode'] ?? '',
      latitude: json['latitude'] ?? '',
      longitude: json['longitude'] ?? '',
      tag: json['tag'],
      isDefault: json['isDefault'] ?? false,
      createdAt: json['createdAt'] ?? '',
      updatedAt: json['updatedAt'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "id": id,
      "userId": userId,
      "secondaryName": secondaryName,
      "state": state,
      "city": city,
      "address": address,
      "houseFlat": houseFlat,
      "landmark": landmark,
      "pincode": pincode,
      "latitude": latitude,
      "longitude": longitude,
      "tag": tag,
      "isDefault": isDefault,
      "createdAt": createdAt,
      "updatedAt": updatedAt,
    };
  }

  // 🔥 VERY IMPORTANT (used in real apps)
  AddressModel copyWith({
    int? id,
    int? userId,

    String? secondaryName,
    String? houseFlat,
    String? landmark,

    String? state,
    String? city,
    String? address,
    String? pincode,
    String? latitude,
    String? longitude,
    String? tag,
    bool? isDefault,
    String? createdAt,
    String? updatedAt,
  }) {
    return AddressModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,

      secondaryName: secondaryName ?? this.secondaryName,
      houseFlat: houseFlat ?? this.houseFlat,
      landmark: landmark ?? this.landmark,

      state: state ?? this.state,
      city: city ?? this.city,
      address: address ?? this.address,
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
    state,
    city,
    address,
    pincode,
    latitude,
    longitude,
    tag,
    isDefault,
    createdAt,
    updatedAt,
  ];
}
