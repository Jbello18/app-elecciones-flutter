import 'package:flutter/foundation.dart';
import 'package:app_elecciones_flutter/core/error/error_handler.dart';
import 'package:app_elecciones_flutter/features/listas/domain/lista_electoral.dart';
import 'package:app_elecciones_flutter/features/listas/domain/listas_repository.dart';
import '../domain/candidato.dart';
import '../domain/candidatos_repository.dart';

class CandidatosViewModel extends ChangeNotifier {
  final CandidatosRepository _candidatosRepository;
  final ListasRepository _listasRepository;

  CandidatosViewModel(this._candidatosRepository, this._listasRepository);

  static const List<String> cargosDisponibles = [
    'Presidente',
    'Vicepresidente',
  ];

  List<Candidato> _candidatos = [];
  List<ListaElectoral> _listasActivas = [];
  bool _isLoading = false;
  bool _isSaving = false;
  String? _errorMessage;
  int? _filtroListaId;

  bool get isLoading => _isLoading;
  bool get isSaving => _isSaving;
  String? get errorMessage => _errorMessage;
  List<ListaElectoral> get listasActivas => _listasActivas;
  int? get filtroListaId => _filtroListaId;

  List<Candidato> get candidatos {
    if (_filtroListaId == null) return _candidatos;
    return _candidatos
        .where((c) => c.listaElectoralId == _filtroListaId)
        .toList();
  }

  Candidato? buscarPorId(int id) {
    for (final c in _candidatos) {
      if (c.id == id) return c;
    }
    return null;
  }

  void setFiltroLista(int? listaId) {
    _filtroListaId = listaId;
    notifyListeners();
  }

  Future<void> cargarDatos() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final results = await Future.wait([
        _candidatosRepository.obtenerCandidatos(),
        _listasRepository.obtenerListas(),
      ]);

      _candidatos = results[0] as List<Candidato>;
      final todasListas = results[1] as List<ListaElectoral>;
      _listasActivas = todasListas.where((l) => l.estado).toList();
    } catch (e) {
      _errorMessage = ErrorHandler.getMessage(e);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<String?> guardarCandidato({
    int? id,
    required String nombres,
    required String apellidos,
    required String cargo,
    required String foto,
    required int? listaElectoralId,
  }) async {
    if (nombres.trim().isEmpty ||
        apellidos.trim().isEmpty ||
        cargo.trim().isEmpty) {
      return 'Completa nombres, apellidos y cargo.';
    }
    if (listaElectoralId == null) {
      return 'Selecciona una lista electoral activa.';
    }

    final duplicado = _candidatos.any(
      (existente) =>
          existente.listaElectoralId == listaElectoralId &&
          existente.cargo.toLowerCase() == cargo.trim().toLowerCase() &&
          existente.id != id,
    );

    if (duplicado) {
      return 'Esta lista ya tiene un candidato con el cargo de $cargo.';
    }

    _isSaving = true;
    notifyListeners();

    try {
      if (id == null) {
        await _candidatosRepository.registrarCandidato(
          nombres: nombres,
          apellidos: apellidos,
          cargo: cargo,
          foto: foto,
          listaElectoralId: listaElectoralId,
        );
      } else {
        await _candidatosRepository.actualizarCandidato(
          id: id,
          nombres: nombres,
          apellidos: apellidos,
          cargo: cargo,
          foto: foto,
          listaElectoralId: listaElectoralId,
        );
      }
      await cargarDatos();
      return null;
    } catch (e) {
      return ErrorHandler.getMessage(e);
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }

  Future<String?> eliminarCandidato(int id) async {
    _isSaving = true;
    notifyListeners();

    try {
      await _candidatosRepository.eliminarCandidato(id);
      await cargarDatos();
      return null;
    } catch (e) {
      return ErrorHandler.getMessage(e);
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }
}