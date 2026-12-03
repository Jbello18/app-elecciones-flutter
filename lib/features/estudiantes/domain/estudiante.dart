class Estudiante {
  final int id;
  final String cedula;
  final String nombre;
  final String apellido;
  final String curso;
  final int numeroLista;
  final bool voto;
  final bool estado;

  const Estudiante({
    required this.id,
    required this.cedula,
    required this.nombre,
    required this.apellido,
    required this.curso,
    required this.numeroLista,
    required this.voto,
    required this.estado,
  });

  String get nombreCompleto => '$nombre $apellido';
  bool get puedeVotar => estado && !voto;
}