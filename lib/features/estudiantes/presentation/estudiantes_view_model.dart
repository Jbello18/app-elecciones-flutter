import 'package:flutter/foundation.dart';
import 'package:app_elecciones_flutter/core/error/error_handler.dart';
import '../domain/estudiante.dart';
import '../domain/estudiantes_repository.dart';

class EstudiantesViewModel extends ChangeNotifier {
  final EstudiantesRepository _repository;

  EstudiantesViewModel(this._repository);

  List<Estudiante> _estudiantes = [];
  bool _isLoading = false;
  bool _isSaving = false;
  String? _errorMessage;
  String _searchQuery = '';

  bool get isLoading => _isLoading;
  bool get isSaving => _isSaving;
  String? get errorMessage => _errorMessage;
  String get searchQuery => _searchQuery;

  int get totalPadron => _estudiantes.length;
  int get totalHabilitados =>
      _estudiantes.where((e) => e.estado && !e.voto).length;
  int get totalVotaron => _estudiantes.where((e) => e.voto).length;
  int get totalInhabilitados => _estudiantes.where((e) => !e.estado).length;

  List<Estudiante> get estudiantes {
    if (_searchQuery.trim().isEmpty) return _estudiantes;
    final q = _searchQuery.toLowerCase().trim();
    return _estudiantes.where((e) {
      return e.nombreCompleto.toLowerCase().contains(q) ||
          e.cedula.contains(q) ||
          e.curso.toLowerCase().contains(q);
    }).toList();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  Future<void> cargarEstudiantes() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _estudiantes = await _repository.obtenerEstudiantes();
    } catch (e) {
      _errorMessage = ErrorHandler.getMessage(e);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<String?> registrarEstudiante({
    required String cedula,
    required String nombre,
    required String apellido,
    required String curso,
    required int numeroLista,
    bool estado = true,
  }) async {
    _isSaving = true;
    notifyListeners();

    try {
      await _repository.registrarEstudiante(
        cedula: cedula,
        nombre: nombre,
        apellido: apellido,
        curso: curso,
        numeroLista: numeroLista,
        estado: estado,
      );
      await cargarEstudiantes();
      return null;
    } catch (e) {
      return ErrorHandler.getMessage(e);
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }

  Future<String?> actualizarEstudiante({
    required int id,
    required String cedula,
    required String nombre,
    required String apellido,
    required String curso,
    required int numeroLista,
    required bool estado,
  }) async {
    _isSaving = true;
    notifyListeners();

    try {
      await _repository.actualizarEstudiante(
        id: id,
        cedula: cedula,
        nombre: nombre,
        apellido: apellido,
        curso: curso,
        numeroLista: numeroLista,
        estado: estado,
      );
      await cargarEstudiantes();
      return null;
    } catch (e) {
      return ErrorHandler.getMessage(e);
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }

  Future<String?> eliminarEstudiante(Estudiante estudiante) async {
    if (estudiante.voto) {
      return 'No se puede eliminar a un estudiante que ya emitió su voto.';
    }

    _isSaving = true;
    notifyListeners();

    try {
      await _repository.eliminarEstudiante(estudiante.id);
      await cargarEstudiantes();
      return null;
    } catch (e) {
      return ErrorHandler.getMessage(e);
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }
}