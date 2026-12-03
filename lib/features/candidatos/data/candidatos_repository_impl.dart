import '../domain/candidato.dart';
import '../domain/candidatos_repository.dart';
import 'candidato_model.dart';
import 'candidatos_remote_data_source.dart';

class CandidatosRepositoryImpl implements CandidatosRepository {
  final CandidatosRemoteDataSource _remoteDataSource;

  CandidatosRepositoryImpl(this._remoteDataSource);

  @override
  Future<List<Candidato>> obtenerCandidatos() async {
    return await _remoteDataSource.fetchCandidatos();
  }

  @override
  Future<List<Candidato>> obtenerPorLista(int listaElectoralId) async {
    return await _remoteDataSource.fetchByLista(listaElectoralId);
  }

  @override
  Future<void> registrarCandidato({
    required String nombres,
    required String apellidos,
    required String cargo,
    required String foto,
    required int listaElectoralId,
  }) async {
    final model = CandidatoModel(
      id: 0,
      nombres: nombres,
      apellidos: apellidos,
      cargo: cargo,
      foto: foto,
      listaElectoralId: listaElectoralId,
    );
    await _remoteDataSource.insertCandidato(model);
  }

  @override
  Future<void> actualizarCandidato({
    required int id,
    required String nombres,
    required String apellidos,
    required String cargo,
    required String foto,
    required int listaElectoralId,
  }) async {
    final model = CandidatoModel(
      id: id,
      nombres: nombres,
      apellidos: apellidos,
      cargo: cargo,
      foto: foto,
      listaElectoralId: listaElectoralId,
    );
    await _remoteDataSource.updateCandidato(model);
  }

  @override
  Future<void> eliminarCandidato(int id) async {
    await _remoteDataSource.deleteCandidato(id);
  }
}