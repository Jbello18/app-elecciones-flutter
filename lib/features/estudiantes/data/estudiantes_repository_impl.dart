import '../domain/estudiante.dart';
import '../domain/estudiantes_repository.dart';
import 'estudiante_model.dart';
import 'estudiantes_remote_data_source.dart';

class EstudiantesRepositoryImpl implements EstudiantesRepository {
  final EstudiantesRemoteDataSource _remoteDataSource;

  EstudiantesRepositoryImpl(this._remoteDataSource);

  @override
  Future<List<Estudiante>> obtenerEstudiantes() async {
    return await _remoteDataSource.fetchEstudiantes();
  }

  @override
  Future<void> registrarEstudiante({
    required String cedula,
    required String nombre,
    required String apellido,
    required String curso,
    required int numeroLista,
    bool estado = true,
  }) async {
    final model = EstudianteModel(
      id: 0,
      cedula: cedula,
      nombre: nombre,
      apellido: apellido,
      curso: curso,
      numeroLista: numeroLista,
      voto: false,
      estado: estado,
    );
    await _remoteDataSource.insertEstudiante(model);
  }

  @override
  Future<void> actualizarEstudiante({
    required int id,
    required String cedula,
    required String nombre,
    required String apellido,
    required String curso,
    required int numeroLista,
    required bool estado,
  }) async {
    final model = EstudianteModel(
      id: id,
      cedula: cedula,
      nombre: nombre,
      apellido: apellido,
      curso: curso,
      numeroLista: numeroLista,
      voto: false,
      estado: estado,
    );
    await _remoteDataSource.updateEstudiante(model);
  }

  @override
  Future<void> eliminarEstudiante(int id) async {
    await _remoteDataSource.deleteEstudiante(id);
  }
}