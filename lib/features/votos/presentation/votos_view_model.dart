import 'package:flutter/foundation.dart';
import 'package:app_elecciones_flutter/core/error/error_handler.dart';
import 'package:app_elecciones_flutter/features/estudiantes/domain/estudiante.dart';
import 'package:app_elecciones_flutter/features/estudiantes/domain/estudiantes_repository.dart';
import 'package:app_elecciones_flutter/features/listas/domain/lista_electoral.dart';
import 'package:app_elecciones_flutter/features/listas/domain/listas_repository.dart';
import '../domain/registrar_voto_use_case.dart';
import '../domain/voto_registrado.dart';
import '../domain/votos_repository.dart';

class VotosViewModel extends ChangeNotifier {
  final VotosRepository _votosRepository;
  final EstudiantesRepository _estudiantesRepository;
  final ListasRepository _listasRepository;
  final RegistrarVotoUseCase _registrarVotoUseCase;

  VotosViewModel(
    this._votosRepository,
    this._estudiantesRepository,
    this._listasRepository,
    this._registrarVotoUseCase,
  );

  List<VotoRegistrado> _votos = [];
  List<Estudiante> _estudiantesHabilitados = [];
  List<ListaElectoral> _listasActivas = [];
  List<ListaElectoral> _todasListas = [];
  int _totalPadronActivo = 0;

  bool _isLoading = false;
  bool _isSubmitting = false;
  bool _votacionesAbiertas = true;
  String? _errorMessage;

  List<VotoRegistrado> get votos => _votos;
  List<Estudiante> get estudiantesHabilitados => _estudiantesHabilitados;
  List<ListaElectoral> get listasActivas => _listasActivas;
  List<ListaElectoral> get todasListas => _todasListas;
  int get totalPadronActivo => _totalPadronActivo;

  bool get isLoading => _isLoading;
  bool get isSubmitting => _isSubmitting;
  bool get votacionesAbiertas => _votacionesAbiertas;
  String? get errorMessage => _errorMessage;

  int get totalVotos => _votos.length;
  int get totalVotosNulos => _votos.where((v) => v.esVotoNulo).length;
  int get totalVotosValidos => totalVotos - totalVotosNulos;

  int get abstencion =>
      (_totalPadronActivo - totalVotos).clamp(0, _totalPadronActivo);

  double get porcentajeParticipacion => _totalPadronActivo == 0
      ? 0.0
      : (totalVotos / _totalPadronActivo) * 100.0;

  Map<int, int> get conteoPorLista {
    final map = <int, int>{};
    for (final v in _votos) {
      if (!v.esVotoNulo && v.listaElectoralId != null) {
        map[v.listaElectoralId!] = (map[v.listaElectoralId!] ?? 0) + 1;
      }
    }
    return map;
  }

  void setVotacionesAbiertas(bool abierta) {
    _votacionesAbiertas = abierta;
    notifyListeners();
  }

  Future<void> cargarDatosVotacion() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final results = await Future.wait([
        _votosRepository.obtenerVotos(),
        _estudiantesRepository.obtenerEstudiantes(),
        _listasRepository.obtenerListas(),
      ]);

      _votos = results[0] as List<VotoRegistrado>;
      final todosEstudiantes = results[1] as List<Estudiante>;
      _todasListas = results[2] as List<ListaElectoral>;

      _totalPadronActivo = todosEstudiantes.where((e) => e.estado).length;
      _estudiantesHabilitados =
          todosEstudiantes.where((e) => e.puedeVotar).toList();
      _listasActivas = _todasListas.where((l) => l.estado).toList();
    } catch (e) {
      _errorMessage = ErrorHandler.getMessage(e);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<String?> emitirVoto({
    required Estudiante estudiante,
    int? listaElectoralId,
    required bool esVotoNulo,
  }) async {
    if (!_votacionesAbiertas) {
      return 'Las votaciones se encuentran cerradas.';
    }

    _isSubmitting = true;
    notifyListeners();

    try {
      await _registrarVotoUseCase.execute(
        estudiante: estudiante,
        listaElectoralId: listaElectoralId,
        esVotoNulo: esVotoNulo,
      );
      await cargarDatosVotacion();
      return null;
    } catch (e) {
      return ErrorHandler.getMessage(e);
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }
}