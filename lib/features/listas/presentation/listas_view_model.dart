import 'package:flutter/foundation.dart';
import 'package:app_elecciones_flutter/core/error/error_handler.dart';
import '../domain/lista_electoral.dart';
import '../domain/listas_repository.dart';

class ListasViewModel extends ChangeNotifier {
  final ListasRepository _repository;

  ListasViewModel(this._repository);

  List<ListaElectoral> _listas = [];
  bool _isLoading = false;
  String? _errorMessage;

  ListaElectoral? _selectedLista;
  bool _isLoadingDetail = false;
  String? _detailError;

  List<ListaElectoral> get listas => _listas;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  ListaElectoral? get selectedLista => _selectedLista;
  bool get isLoadingDetail => _isLoadingDetail;
  String? get detailError => _detailError;

  Future<void> cargarListas() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _listas = await _repository.obtenerListas();
    } catch (e) {
      _errorMessage = ErrorHandler.getMessage(e);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> cargarDetalleLista(int id) async {
    _isLoadingDetail = true;
    _detailError = null;
    _selectedLista = null;
    notifyListeners();

    try {
      _selectedLista = await _repository.obtenerListaPorId(id);
    } catch (e) {
      _detailError = ErrorHandler.getMessage(e);
    } finally {
      _isLoadingDetail = false;
      notifyListeners();
    }
  }
}