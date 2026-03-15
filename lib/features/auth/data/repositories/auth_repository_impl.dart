import '../../domain/entities/user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_datasource.dart';

class AuthRepositoryImpl implements AuthRepository {
  const AuthRepositoryImpl(this._remoteDataSource);

  final AuthRemoteDataSource _remoteDataSource;

  @override
  Future<(String token, UserEntity user)> login({
    required String email,
    required String password,
  }) async {
    final result = await _remoteDataSource.login(
      email: email,
      password: password,
    );
    return (result.token, result.user);
  }

  @override
  Future<(String token, UserEntity user)> register({
    required String name,
    required String email,
    required String password,
    required String passwordConfirmation,
  }) async {
    final result = await _remoteDataSource.register(
      name: name,
      email: email,
      password: password,
      passwordConfirmation: passwordConfirmation,
    );

    return (result.token, result.user);
  }

  @override
  Future<UserEntity> me() {
    return _remoteDataSource.me();
  }

  @override
  Future<UserEntity> updateProfile({
    required String name,
    required String email,
  }) {
    return _remoteDataSource.updateProfile(name: name, email: email);
  }

  @override
  Future<void> logout() {
    return _remoteDataSource.logout();
  }
}
