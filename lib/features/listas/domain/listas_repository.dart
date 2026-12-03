import 'lista_electoral.dart';

abstract class ListasRepository {
  Future<List<ListaElectoral>> obtenerListas();
  Future<ListaElectoral> obtenerListaPorId(int id);
}