import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:app_elecciones_flutter/features/candidatos/domain/candidato.dart';
import 'package:app_elecciones_flutter/features/candidatos/domain/candidatos_repository.dart';
import 'package:app_elecciones_flutter/features/candidatos/presentation/candidatos_view_model.dart';
import 'package:app_elecciones_flutter/features/listas/domain/lista_electoral.dart';
import 'package:app_elecciones_flutter/features/listas/domain/listas_repository.dart';

class MockCandidatosRepository extends Mock implements CandidatosRepository {}

class MockListasRepository extends Mock implements ListasRepository {}

void main() {
  late MockCandidatosRepository candidatosRepo;
  late MockListasRepository listasRepo;
  late CandidatosViewModel viewModel;

  const lista1 = ListaElectoral(
    id: 1,
    nombre: 'Frente Estudiantil',
    numero: 1,
    logo: '',
    color: '#1565C0',
    estado: true,
  );

  const candidatoPresidente = Candidato(
    id: 10,
    nombres: 'María',
    apellidos: 'Zambrano',
    cargo: 'Presidente',
    listaElectoralId: 1,
    listaNombre: 'Frente Estudiantil',
    listaNumero: 1,
  );

  setUp(() {
    candidatosRepo = MockCandidatosRepository();
    listasRepo = MockListasRepository();
    viewModel = CandidatosViewModel(candidatosRepo, listasRepo);
  });

  test('rechaza registrar un segundo Presidente en la misma lista electoral',
      () async {
    when(() => candidatosRepo.obtenerCandidatos())
        .thenAnswer((_) async => [candidatoPresidente]);
    when(() => listasRepo.obtenerListas()).thenAnswer((_) async => [lista1]);

    await viewModel.cargarDatos();

    final error = await viewModel.guardarCandidato(
      nombres: 'Pedro',
      apellidos: 'Cedeño',
      cargo: 'Presidente',
      foto: '',
      listaElectoralId: 1,
    );

    expect(error, isNotNull);
    expect(error, contains('Presidente'));
    verifyNever(
      () => candidatosRepo.registrarCandidato(
        nombres: any(named: 'nombres'),
        apellidos: any(named: 'apellidos'),
        cargo: any(named: 'cargo'),
        foto: any(named: 'foto'),
        listaElectoralId: any(named: 'listaElectoralId'),
      ),
    );
  });

  test('permite registrar Vicepresidente en una lista que ya tiene Presidente',
      () async {
    when(() => candidatosRepo.obtenerCandidatos())
        .thenAnswer((_) async => [candidatoPresidente]);
    when(() => listasRepo.obtenerListas()).thenAnswer((_) async => [lista1]);
    when(
      () => candidatosRepo.registrarCandidato(
        nombres: 'Lucía',
        apellidos: 'Mera',
        cargo: 'Vicepresidente',
        foto: '',
        listaElectoralId: 1,
      ),
    ).thenAnswer((_) async {});

    await viewModel.cargarDatos();

    final error = await viewModel.guardarCandidato(
      nombres: 'Lucía',
      apellidos: 'Mera',
      cargo: 'Vicepresidente',
      foto: '',
      listaElectoralId: 1,
    );

    expect(error, isNull);
    verify(
      () => candidatosRepo.registrarCandidato(
        nombres: 'Lucía',
        apellidos: 'Mera',
        cargo: 'Vicepresidente',
        foto: '',
        listaElectoralId: 1,
      ),
    ).called(1);
  });
}