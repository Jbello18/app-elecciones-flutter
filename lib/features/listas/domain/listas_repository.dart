import 'lista_electoral.dart';

abstract class ListasRepository {
  Future<List<ListaElectoral>> obtenerListas();
  Future<ListaElectoral> obtenerListaPorId(int id);
  Future<void> crearLista(ListaElectoral lista);
  Future<void> actualizarLista(ListaElectoral lista);
}