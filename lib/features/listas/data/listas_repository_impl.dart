import '../domain/lista_electoral.dart';
import '../domain/listas_repository.dart';
import 'lista_electoral_model.dart';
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

  @override
  Future<void> crearLista(ListaElectoral lista) async {
    await _remoteDataSource.insertLista(ListaElectoralModel.fromEntity(lista));
  }

  @override
  Future<void> actualizarLista(ListaElectoral lista) async {
    await _remoteDataSource.updateLista(ListaElectoralModel.fromEntity(lista));
  }
}