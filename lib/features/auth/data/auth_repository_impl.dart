import 'package:supabase_flutter/supabase_flutter.dart' show User;
import '../domain/auth_repository.dart';
import '../domain/auth_user.dart';
import 'auth_remote_data_source.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource _remoteDataSource;

  AuthRepositoryImpl(this._remoteDataSource);

  AuthUser? _mapUser(User? user) {
    if (user == null) return null;
    final metaName = user.userMetadata?['full_name'] as String?;
    final metaRole = user.userMetadata?['role'] as String?;
    final normalizedRole = (metaRole == null || metaRole.trim().isEmpty)
        ? 'estudiante'
        : metaRole.trim().toLowerCase();

    return AuthUser(
      id: user.id,
      email: user.email ?? '',
      fullName: metaName,
      role: normalizedRole,
    );
  }

  @override
  AuthUser? get currentUser => _mapUser(_remoteDataSource.currentUser);

  @override
  Stream<AuthUser?> get onAuthStateChanged =>
      _remoteDataSource.onAuthStateChange.map(_mapUser);

  @override
  Future<AuthUser> signIn({
    required String email,
    required String password,
  }) async {
    final user = await _remoteDataSource.signIn(
      email: email,
      password: password,
    );
    return _mapUser(user)!;
  }

  @override
  Future<AuthUser> signUp({
    required String email,
    required String password,
    required String fullName,
  }) async {
    final user = await _remoteDataSource.signUp(
      email: email,
      password: password,
      fullName: fullName,
    );
    return _mapUser(user)!;
  }

  @override
  Future<void> signOut() => _remoteDataSource.signOut();
}