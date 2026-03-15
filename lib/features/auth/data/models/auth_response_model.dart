import 'user_model.dart';

class AuthResponseModel {
  const AuthResponseModel({
    required this.token,
    required this.tokenType,
    required this.user,
  });

  final String token;
  final String tokenType;
  final UserModel user;

  factory AuthResponseModel.fromJson(Map<String, dynamic> json) {
    return AuthResponseModel(
      token: (json['token'] as String?) ?? '',
      tokenType: (json['token_type'] as String?) ?? 'Bearer',
      user: UserModel.fromJson((json['user'] as Map<String, dynamic>?) ?? {}),
    );
  }
}
