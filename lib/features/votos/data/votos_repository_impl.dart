import '../domain/voto_registrado.dart';
import '../domain/votos_repository.dart';
import 'votos_remote_data_source.dart';

class VotosRepositoryImpl implements VotosRepository {
  final VotosRemoteDataSource _remoteDataSource;

  VotosRepositoryImpl(this._remoteDataSource);

  @override
  Future<List<VotoRegistrado>> obtenerVotos() async {
    return await _remoteDataSource.fetchVotos();
  }

  @override
  Future<void> registrarVoto({
    required int estudianteId,
    int? listaElectoralId,
    required bool esVotoNulo,
  }) async {
    await _remoteDataSource.registrarVotoRpc(
      estudianteId: estudianteId,
      listaElectoralId: listaElectoralId,
      esVotoNulo: esVotoNulo,
    );
  }
}