import 'candidato.dart';

abstract class CandidatosRepository {
  Future<List<Candidato>> obtenerCandidatos();

  Future<List<Candidato>> obtenerPorLista(int listaElectoralId);

  Future<void> registrarCandidato({
    required String nombres,
    required String apellidos,
    required String cargo,
    required String foto,
    required int listaElectoralId,
  });

  Future<void> actualizarCandidato({
    required int id,
    required String nombres,
    required String apellidos,
    required String cargo,
    required String foto,
    required int listaElectoralId,
  });

  Future<void> eliminarCandidato(int id);
}