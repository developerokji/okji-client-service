import 'package:equatable/equatable.dart';

class ProfileModel extends Equatable {
  final int id;
  final String name;
  final String mail;
  final String avatar;
  final String phone;

  const ProfileModel({
    required this.id,
    required this.name,
    required this.mail,
    required this.avatar,
    required this.phone,
  });

  factory ProfileModel.fromJson(Map<String, dynamic> json) {
    return ProfileModel(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      mail: json['email'] ?? '',
      avatar: json['avatar'] ?? '',
      phone: json['phone'] ?? '',
    );
  }

  factory ProfileModel.object() {
    return ProfileModel(id: 0, name: '', mail: '', avatar: '', phone: '');
  }

  Map<String, dynamic> toJson() {
    return {
      "id": id,
      "name": name,
      "mail": mail,
      "avatar": avatar,
      "phone": phone,
    };
  }

  ProfileModel copyWith({
    int? id,
    String? name,
    String? mail,
    String? avatar,
    String? phone,
  }) {
    return ProfileModel(
      id: id ?? this.id,
      name: name ?? this.name,
      mail: mail ?? this.mail,
      avatar: avatar ?? this.avatar,
      phone: phone ?? this.phone,
    );
  }

  @override
  List<Object?> get props => [id, name, mail, avatar, phone];
}
