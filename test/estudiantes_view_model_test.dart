import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:app_elecciones_flutter/features/estudiantes/domain/estudiante.dart';
import 'package:app_elecciones_flutter/features/estudiantes/domain/estudiantes_repository.dart';
import 'package:app_elecciones_flutter/features/estudiantes/presentation/estudiantes_view_model.dart';

class MockEstudiantesRepository extends Mock implements EstudiantesRepository {}

void main() {
  late MockEstudiantesRepository repository;
  late EstudiantesViewModel viewModel;

  const estHabilitado = Estudiante(
    id: 1,
    cedula: '1310000001',
    nombre: 'Carlos',
    apellido: 'Mendoza',
    curso: '3ro BGU A',
    numeroLista: 1,
    voto: false,
    estado: true,
  );

  const estYaVoto = Estudiante(
    id: 2,
    cedula: '1310000002',
    nombre: 'Elena',
    apellido: 'Paredes',
    curso: '3ro BGU B',
    numeroLista: 2,
    voto: true,
    estado: true,
  );

  setUp(() {
    repository = MockEstudiantesRepository();
    viewModel = EstudiantesViewModel(repository);
  });

  test('filtra estudiantes por búsqueda y calcula resumen del padrón',
      () async {
    when(() => repository.obtenerEstudiantes())
        .thenAnswer((_) async => [estHabilitado, estYaVoto]);

    await viewModel.cargarEstudiantes();

    expect(viewModel.totalPadron, 2);
    expect(viewModel.totalHabilitados, 1);
    expect(viewModel.totalVotaron, 1);

    viewModel.setSearchQuery('1310000002');
    expect(viewModel.estudiantes.length, 1);
    expect(viewModel.estudiantes.first.nombre, 'Elena');
  });

  test('impide eliminar un estudiante que ya emitió su sufragio', () async {
    final error = await viewModel.eliminarEstudiante(estYaVoto);

    expect(error, isNotNull);
    verifyZeroInteractions(repository);
  });
}