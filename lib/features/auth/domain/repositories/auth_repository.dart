import '../entities/user.dart';

abstract class AuthRepository {
  Future<(String token, UserEntity user)> login({
    required String email,
    required String password,
  });

  Future<(String token, UserEntity user)> register({
    required String name,
    required String email,
    required String password,
    required String passwordConfirmation,
  });

  Future<UserEntity> me();

  Future<UserEntity> updateProfile({
    required String name,
    required String email,
  });

  Future<void> logout();
}
