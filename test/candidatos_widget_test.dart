import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:provider/provider.dart';
import 'package:app_elecciones_flutter/features/candidatos/domain/candidato.dart';
import 'package:app_elecciones_flutter/features/candidatos/domain/candidatos_repository.dart';
import 'package:app_elecciones_flutter/features/candidatos/presentation/candidatos_screen.dart';
import 'package:app_elecciones_flutter/features/candidatos/presentation/candidatos_view_model.dart';
import 'package:app_elecciones_flutter/features/listas/domain/lista_electoral.dart';
import 'package:app_elecciones_flutter/features/listas/domain/listas_repository.dart';

class MockCandidatosRepository extends Mock implements CandidatosRepository {}

class MockListasRepository extends Mock implements ListasRepository {}

void main() {
  testWidgets('CandidatosScreen muestra listado y chips de filtro por lista',
      (tester) async {
    final candidatosRepo = MockCandidatosRepository();
    final listasRepo = MockListasRepository();

    when(() => candidatosRepo.obtenerCandidatos()).thenAnswer(
      (_) async => const [
        Candidato(
          id: 1,
          nombres: 'Andrés',
          apellidos: 'Delgado',
          cargo: 'Presidente',
          listaElectoralId: 1,
          listaNombre: 'Innovación',
          listaNumero: 1,
          listaColor: '#1565C0',
        ),
      ],
    );

    when(() => listasRepo.obtenerListas()).thenAnswer(
      (_) async => const [
        ListaElectoral(
          id: 1,
          nombre: 'Innovación',
          numero: 1,
          logo: '',
          color: '#1565C0',
          estado: true,
        ),
      ],
    );

    final vm = CandidatosViewModel(candidatosRepo, listasRepo);

    await tester.pumpWidget(
      ChangeNotifierProvider<CandidatosViewModel>.value(
        value: vm,
        child: const MaterialApp(home: CandidatosScreen()),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('Andrés Delgado'), findsOneWidget);
    expect(find.text('Presidente'), findsOneWidget);
    expect(find.text('Todas las listas'), findsOneWidget);
    expect(find.text('Lista #1'), findsOneWidget);
  });
}