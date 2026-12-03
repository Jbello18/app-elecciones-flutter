import '../domain/estudiante.dart';

class EstudianteModel extends Estudiante {
  const EstudianteModel({
    required super.id,
    required super.cedula,
    required super.nombre,
    required super.apellido,
    required super.curso,
    required super.numeroLista,
    required super.voto,
    required super.estado,
  });

  factory EstudianteModel.fromJson(Map<String, dynamic> json) {
    return EstudianteModel(
      id: (json['id'] as num).toInt(),
      cedula: json['cedula'] as String? ?? '',
      nombre: json['nombre'] as String? ?? '',
      apellido: json['apellido'] as String? ?? '',
      curso: json['curso'] as String? ?? '',
      numeroLista: (json['numero_lista'] as num?)?.toInt() ?? 0,
      voto: json['voto'] as bool? ?? false,
      estado: json['estado'] as bool? ?? true,
    );
  }

  Map<String, dynamic> toInsertJson() {
    return {
      'cedula': cedula.trim(),
      'nombre': nombre.trim(),
      'apellido': apellido.trim(),
      'curso': curso.trim(),
      'numero_lista': numeroLista,
      'voto': voto,
      'estado': estado,
    };
  }

  Map<String, dynamic> toUpdateJson() {
    return {
      'cedula': cedula.trim(),
      'nombre': nombre.trim(),
      'apellido': apellido.trim(),
      'curso': curso.trim(),
      'numero_lista': numeroLista,
      'estado': estado,
    };
  }
}