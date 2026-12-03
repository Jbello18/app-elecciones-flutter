import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:app_elecciones_flutter/features/estudiantes/domain/estudiante.dart';
import 'package:app_elecciones_flutter/features/votos/domain/registrar_voto_use_case.dart';
import 'package:app_elecciones_flutter/features/votos/domain/votos_repository.dart';

class MockVotosRepository extends Mock implements VotosRepository {}

void main() {
  late MockVotosRepository mockRepository;
  late RegistrarVotoUseCase useCase;

  const estudianteHabilitado = Estudiante(
    id: 1,
    cedula: '1310000001',
    nombre: 'Carlos',
    apellido: 'Mendoza',
    curso: '3ro BGU A',
    numeroLista: 1,
    voto: false,
    estado: true,
  );

  setUp(() {
    mockRepository = MockVotosRepository();
    useCase = RegistrarVotoUseCase(mockRepository);
  });

  group('RegistrarVotoUseCase - Reglas de negocio', () {
    test('lanza excepción si el estudiante está inhabilitado', () async {
      const inhabilitado = Estudiante(
        id: 2,
        cedula: '1310000002',
        nombre: 'Ana',
        apellido: 'Pérez',
        curso: '3ro BGU B',
        numeroLista: 2,
        voto: false,
        estado: false,
      );

      expect(
        () => useCase.execute(
          estudiante: inhabilitado,
          listaElectoralId: 1,
          esVotoNulo: false,
        ),
        throwsException,
      );
      verifyZeroInteractions(mockRepository);
    });

    test('lanza excepción si el estudiante ya emitió su voto', () async {
      const yaVoto = Estudiante(
        id: 3,
        cedula: '1310000003',
        nombre: 'Luis',
        apellido: 'Gómez',
        curso: '2do BGU A',
        numeroLista: 3,
        voto: true,
        estado: true,
      );

      expect(
        () => useCase.execute(
          estudiante: yaVoto,
          listaElectoralId: 1,
          esVotoNulo: false,
        ),
        throwsException,
      );
      verifyZeroInteractions(mockRepository);
    });

    test('lanza excepción si no es voto nulo y no se selecciona lista', () async {
      expect(
        () => useCase.execute(
          estudiante: estudianteHabilitado,
          listaElectoralId: null,
          esVotoNulo: false,
        ),
        throwsException,
      );
      verifyZeroInteractions(mockRepository);
    });

    test('registra voto válido cuando cumple todas las condiciones', () async {
      when(
        () => mockRepository.registrarVoto(
          estudianteId: 1,
          listaElectoralId: 10,
          esVotoNulo: false,
        ),
      ).thenAnswer((_) async {});

      await useCase.execute(
        estudiante: estudianteHabilitado,
        listaElectoralId: 10,
        esVotoNulo: false,
      );

      verify(
        () => mockRepository.registrarVoto(
          estudianteId: 1,
          listaElectoralId: 10,
          esVotoNulo: false,
        ),
      ).called(1);
    });

    test('envía listaElectoralId en null cuando se emite voto nulo', () async {
      when(
        () => mockRepository.registrarVoto(
          estudianteId: 1,
          listaElectoralId: null,
          esVotoNulo: true,
        ),
      ).thenAnswer((_) async {});

      await useCase.execute(
        estudiante: estudianteHabilitado,
        listaElectoralId: 10,
        esVotoNulo: true,
      );

      verify(
        () => mockRepository.registrarVoto(
          estudianteId: 1,
          listaElectoralId: null,
          esVotoNulo: true,
        ),
      ).called(1);
    });
  });
}