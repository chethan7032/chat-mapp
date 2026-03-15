import '../../domain/entities/user.dart';

class UserModel extends UserEntity {
  const UserModel({
    required super.id,
    required super.name,
    required super.email,
    super.avatar,
    super.activeStatus,
    super.darkMode,
    super.messengerColor,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      name: (json['name'] as String?) ?? '',
      email: (json['email'] as String?) ?? '',
      avatar: json['avatar'] as String?,
      activeStatus: json['active_status'] == true || json['active_status'] == 1,
      darkMode: json['dark_mode'] == true || json['dark_mode'] == 1,
      messengerColor: json['messenger_color'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'avatar': avatar,
      'active_status': activeStatus,
      'dark_mode': darkMode,
      'messenger_color': messengerColor,
    };
  }
}
