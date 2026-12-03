import 'package:supabase_flutter/supabase_flutter.dart';

class AuthRemoteDataSource {
  final SupabaseClient _client;

  AuthRemoteDataSource(this._client);

  User? get currentUser => _client.auth.currentUser;

  Stream<User?> get onAuthStateChange =>
      _client.auth.onAuthStateChange.map((event) => event.session?.user);

  Future<User> signIn({
    required String email,
    required String password,
  }) async {
    final response = await _client.auth.signInWithPassword(
      email: email.trim(),
      password: password,
    );
    final user = response.user;
    if (user == null) {
      throw Exception('No se pudo obtener la sesión del usuario.');
    }
    return user;
  }

  Future<User> signUp({
    required String email,
    required String password,
    required String fullName,
  }) async {
    final response = await _client.auth.signUp(
      email: email.trim(),
      password: password,
      data: {'full_name': fullName.trim()},
    );
    final user = response.user;
    if (user == null) {
      throw Exception('No se pudo completar el registro.');
    }
    return user;
  }

  Future<void> signOut() async {
    await _client.auth.signOut();
  }
}