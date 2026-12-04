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

  bool _isSaving = false;
  String? _saveError;

  List<ListaElectoral> get listas => _listas;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  ListaElectoral? get selectedLista => _selectedLista;
  bool get isLoadingDetail => _isLoadingDetail;
  String? get detailError => _detailError;

  bool get isSaving => _isSaving;
  String? get saveError => _saveError;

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

  Future<bool> guardarLista(ListaElectoral lista) async {
    _isSaving = true;
    _saveError = null;
    notifyListeners();

    try {
      if (lista.id == 0) {
        await _repository.crearLista(lista);
      } else {
        await _repository.actualizarLista(lista);
        _selectedLista = lista;
      }
      _listas = await _repository.obtenerListas();
      return true;
    } catch (e) {
      _saveError = ErrorHandler.getMessage(e);
      return false;
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }
}