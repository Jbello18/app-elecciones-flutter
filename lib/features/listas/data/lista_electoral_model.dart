import '../domain/lista_electoral.dart';

class ListaElectoralModel extends ListaElectoral {
  const ListaElectoralModel({
    required super.id,
    required super.nombre,
    required super.numero,
    required super.logo,
    super.descripcion,
    super.presidente,
    super.vicepresidente,
    required super.color,
    required super.estado,
  });

  factory ListaElectoralModel.fromEntity(ListaElectoral entity) {
    return ListaElectoralModel(
      id: entity.id,
      nombre: entity.nombre,
      numero: entity.numero,
      logo: entity.logo,
      descripcion: entity.descripcion,
      presidente: entity.presidente,
      vicepresidente: entity.vicepresidente,
      color: entity.color,
      estado: entity.estado,
    );
  }

  factory ListaElectoralModel.fromJson(Map<String, dynamic> json) {
    return ListaElectoralModel(
      id: (json['id'] as num).toInt(),
      nombre: json['nombre'] as String? ?? '',
      numero: (json['numero'] as num?)?.toInt() ?? 0,
      logo: json['logo'] as String? ?? '',
      descripcion: json['descripcion'] as String?,
      presidente: json['presidente'] as String?,
      vicepresidente: json['vicepresidente'] as String?,
      color: json['color'] as String? ?? '#2468F2',
      estado: json['estado'] as bool? ?? true,
    );
  }

  Map<String, dynamic> toPayload() {
    return {
      'nombre': nombre.trim(),
      'numero': numero,
      'logo': logo.trim(),
      'descripcion':
          descripcion?.trim().isEmpty == true ? null : descripcion?.trim(),
      'presidente':
          presidente?.trim().isEmpty == true ? null : presidente?.trim(),
      'vicepresidente': vicepresidente?.trim().isEmpty == true
          ? null
          : vicepresidente?.trim(),
      'color': color.trim(),
      'estado': estado,
    };
  }
}