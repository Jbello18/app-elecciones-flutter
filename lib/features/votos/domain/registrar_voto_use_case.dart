import 'package:app_elecciones_flutter/features/estudiantes/domain/estudiante.dart';
import 'votos_repository.dart';

/// Caso de uso con reglas de negocio reutilizables antes de enviar la transacción
class RegistrarVotoUseCase {
  final VotosRepository _repository;

  RegistrarVotoUseCase(this._repository);

  Future<void> execute({
    required Estudiante estudiante,
    int? listaElectoralId,
    required bool esVotoNulo,
  }) async {
    if (!estudiante.estado) {
      throw Exception('El estudiante ${estudiante.nombreCompleto} no está habilitado.');
    }
    if (estudiante.voto) {
      throw Exception('El estudiante ${estudiante.nombreCompleto} ya emitió su voto.');
    }
    if (!esVotoNulo && listaElectoralId == null) {
      throw Exception('Selecciona una lista electoral o marca la opción de voto nulo.');
    }

    await _repository.registrarVoto(
      estudianteId: estudiante.id,
      listaElectoralId: esVotoNulo ? null : listaElectoralId,
      esVotoNulo: esVotoNulo,
    );
  }
}