import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:provider/provider.dart';
import 'package:app_elecciones_flutter/features/auth/domain/auth_repository.dart';
import 'package:app_elecciones_flutter/features/auth/domain/auth_user.dart';
import 'package:app_elecciones_flutter/features/auth/presentation/auth_view_model.dart';
import 'package:app_elecciones_flutter/features/auth/presentation/login_screen.dart';

class MockAuthRepository extends Mock implements AuthRepository {}

void main() {
  testWidgets('LoginScreen renderiza formulario de acceso correctamente',
      (tester) async {
    final mockRepo = MockAuthRepository();
    when(() => mockRepo.currentUser).thenReturn(null);
    when(() => mockRepo.onAuthStateChanged)
        .thenAnswer((_) => const Stream<AuthUser?>.empty());

    final authVm = AuthViewModel(mockRepo);

    await tester.pumpWidget(
      ChangeNotifierProvider<AuthViewModel>.value(
        value: authVm,
        child: const MaterialApp(home: LoginScreen()),
      ),
    );

    expect(find.text('Elecciones Escolares'), findsOneWidget);
    expect(find.text('Iniciar sesión'), findsOneWidget);
  });
}