import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:app_elecciones_flutter/features/auth/domain/auth_repository.dart';
import 'package:app_elecciones_flutter/features/auth/domain/auth_user.dart';
import 'package:app_elecciones_flutter/features/auth/presentation/auth_view_model.dart';

class MockAuthRepository extends Mock implements AuthRepository {}

void main() {
  const usuario = AuthUser(id: '1', email: 'a@b.com', fullName: 'Ana');

  late MockAuthRepository repo;
  late StreamController<AuthUser?> sesion;
  late AuthViewModel viewModel;

  setUp(() {
    repo = MockAuthRepository();
    sesion = StreamController<AuthUser?>.broadcast();
    when(() => repo.currentUser).thenReturn(null);
    when(() => repo.onAuthStateChanged).thenAnswer((_) => sesion.stream);
    viewModel = AuthViewModel(repo);
  });

  tearDown(() async {
    viewModel.dispose();
    await sesion.close();
  });

  void stubSignUp() {
    when(
      () => repo.signUp(
        email: any(named: 'email'),
        password: any(named: 'password'),
        fullName: any(named: 'fullName'),
      ),
    ).thenAnswer((_) async => usuario);
  }

  test('signUp sin sesión (correo por confirmar) no autentica al usuario',
      () async {
    stubSignUp(); // Supabase devuelve el usuario, pero no emite sesión

    final ok = await viewModel.signUp(
      email: 'a@b.com',
      password: '123456',
      fullName: 'Ana',
    );

    expect(ok, isTrue);
    expect(viewModel.isAuthenticated, isFalse);
  });

  test('signUp con sesión real autentica al usuario vía el listener', () async {
    stubSignUp();

    await viewModel.signUp(
      email: 'a@b.com',
      password: '123456',
      fullName: 'Ana',
    );
    sesion.add(usuario); // Supabase emite la sesión
    await Future<void>.delayed(Duration.zero);

    expect(viewModel.isAuthenticated, isTrue);
    expect(viewModel.user?.email, 'a@b.com');
  });

  test('signUp con error devuelve false y guarda el mensaje', () async {
    when(
      () => repo.signUp(
        email: any(named: 'email'),
        password: any(named: 'password'),
        fullName: any(named: 'fullName'),
      ),
    ).thenThrow(Exception('fallo'));

    final ok = await viewModel.signUp(
      email: 'a@b.com',
      password: '123456',
      fullName: 'Ana',
    );

    expect(ok, isFalse);
    expect(viewModel.errorMessage, isNotNull);
    expect(viewModel.isAuthenticated, isFalse);
  });
}
