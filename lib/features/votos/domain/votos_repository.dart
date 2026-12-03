import 'voto_registrado.dart';

abstract class VotosRepository {
  Future<List<VotoRegistrado>> obtenerVotos();

  Future<void> registrarVoto({
    required int estudianteId,
    int? listaElectoralId,
    required bool esVotoNulo,
  });
}