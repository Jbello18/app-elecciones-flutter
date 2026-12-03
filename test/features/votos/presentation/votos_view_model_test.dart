import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:app_elecciones_flutter/features/estudiantes/domain/estudiante.dart';
import 'package:app_elecciones_flutter/features/estudiantes/domain/estudiantes_repository.dart';
import 'package:app_elecciones_flutter/features/listas/domain/lista_electoral.dart';
import 'package:app_elecciones_flutter/features/listas/domain/listas_repository.dart';
import 'package:app_elecciones_flutter/features/votos/domain/registrar_voto_use_case.dart';
import 'package:app_elecciones_flutter/features/votos/domain/voto_registrado.dart';
import 'package:app_elecciones_flutter/features/votos/domain/votos_repository.dart';
import 'package:app_elecciones_flutter/features/votos/presentation/votos_view_model.dart';

class MockVotosRepository extends Mock implements VotosRepository {}
class MockEstudiantesRepository extends Mock implements EstudiantesRepository {}
class MockListasRepository extends Mock implements ListasRepository {}

void main() {
  late MockVotosRepository votosRepo;
  late MockEstudiantesRepository estudiantesRepo;
  late MockListasRepository listasRepo;
  late VotosViewModel viewModel;

  setUp(() {
    votosRepo = MockVotosRepository();
    estudiantesRepo = MockEstudiantesRepository();
    listasRepo = MockListasRepository();
    viewModel = VotosViewModel(
      votosRepo,
      estudiantesRepo,
      listasRepo,
      RegistrarVotoUseCase(votosRepo),
    );
  });

  test('cargarDatosVotacion filtra estudiantes habilitados y calcula conteo', () async {
    when(() => votosRepo.obtenerVotos()).thenAnswer(
      (_) async => [
        VotoRegistrado(
          id: 1,
          listaElectoralId: 1,
          listaNombre: 'Lista A',
          listaNumero: 1,
          esVotoNulo: false,
          fechaHora: DateTime(2026, 12, 3, 10, 0),
        ),
        VotoRegistrado(
          id: 2,
          listaElectoralId: null,
          esVotoNulo: true,
          fechaHora: DateTime(2026, 12, 3, 10, 5),
        ),
      ],
    );

    when(() => estudiantesRepo.obtenerEstudiantes()).thenAnswer(
      (_) async => const [
        Estudiante(
          id: 1,
          cedula: '1311111111',
          nombre: 'Juan',
          apellido: 'Vera',
          curso: '3ro A',
          numeroLista: 1,
          voto: false,
          estado: true,
        ),
        Estudiante(
          id: 2,
          cedula: '1322222222',
          nombre: 'María',
          apellido: 'Solís',
          curso: '3ro A',
          numeroLista: 2,
          voto: true,
          estado: true,
        ),
      ],
    );

    when(() => listasRepo.obtenerListas()).thenAnswer(
      (_) async => const [
        ListaElectoral(
          id: 1,
          nombre: 'Lista A',
          numero: 1,
          logo: '',
          color: '#1565C0',
          estado: true,
        ),
      ],
    );

    await viewModel.cargarDatosVotacion();

    expect(viewModel.errorMessage, isNull);
    expect(viewModel.estudiantesHabilitados.length, 1);
    expect(viewModel.estudiantesHabilitados.first.nombre, 'Juan');
    expect(viewModel.conteoPorLista[1], 1);
    expect(viewModel.totalVotosNulos, 1);
  });

  test('cargarDatosVotacion expone error legible si falla la consulta remota', () async {
    when(() => votosRepo.obtenerVotos()).thenThrow(Exception('SocketException'));
    when(() => estudiantesRepo.obtenerEstudiantes()).thenAnswer((_) async => []);
    when(() => listasRepo.obtenerListas()).thenAnswer((_) async => []);

    await viewModel.cargarDatosVotacion();

    expect(viewModel.errorMessage, isNotNull);
    expect(viewModel.isLoading, isFalse);
  });
}