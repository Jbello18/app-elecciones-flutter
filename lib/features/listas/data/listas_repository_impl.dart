import '../domain/lista_electoral.dart';
import '../domain/listas_repository.dart';
import 'listas_remote_data_source.dart';

class ListasRepositoryImpl implements ListasRepository {
  final ListasRemoteDataSource _remoteDataSource;

  ListasRepositoryImpl(this._remoteDataSource);

  @override
  Future<List<ListaElectoral>> obtenerListas() async {
    return await _remoteDataSource.fetchListas();
  }

  @override
  Future<ListaElectoral> obtenerListaPorId(int id) async {
    return await _remoteDataSource.fetchListaById(id);
  }
}