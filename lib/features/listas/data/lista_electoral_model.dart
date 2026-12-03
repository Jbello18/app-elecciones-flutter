import '../domain/lista_electoral.dart';

class ListaElectoralModel extends ListaElectoral {
  const ListaElectoralModel({
    required super.id,
    required super.nombre,
    required super.numero,
    required super.logo,
    super.descripcion,
    required super.color,
    required super.estado,
  });

  factory ListaElectoralModel.fromJson(Map<String, dynamic> json) {
    return ListaElectoralModel(
      id: (json['id'] as num).toInt(),
      nombre: json['nombre'] as String? ?? '',
      numero: (json['numero'] as num?)?.toInt() ?? 0,
      logo: json['logo'] as String? ?? '',
      descripcion: json['descripcion'] as String?,
      color: json['color'] as String? ?? '#1565C0',
      estado: json['estado'] as bool? ?? true,
    );
  }
}