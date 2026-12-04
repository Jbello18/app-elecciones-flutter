import 'estudiante.dart';

abstract class EstudiantesRepository {
  Future<List<Estudiante>> obtenerEstudiantes();

  Future<void> registrarEstudiante({
    required String cedula,
    required String nombre,
    required String apellido,
    required String curso,
    required int numeroLista,
    bool estado = true,
  });

  Future<void> actualizarEstudiante({
    required int id,
    required String cedula,
    required String nombre,
    required String apellido,
    required String curso,
    required int numeroLista,
    required bool estado,
  });

  Future<void> eliminarEstudiante(int id);
}