import '../domain/voto_registrado.dart';

class VotoModel extends VotoRegistrado {
  const VotoModel({
    required super.id,
    super.listaElectoralId,
    super.listaNombre,
    super.listaNumero,
    super.listaColor,
    required super.esVotoNulo,
    required super.fechaHora,
  });

  factory VotoModel.fromJson(Map<String, dynamic> json) {
    final listaMap = json['lista_electoral'] as Map<String, dynamic>?;
    return VotoModel(
      id: (json['id'] as num).toInt(),
      listaElectoralId: (json['lista_electoral_id'] as num?)?.toInt(),
      listaNombre: listaMap?['nombre'] as String?,
      listaNumero: (listaMap?['numero'] as num?)?.toInt(),
      listaColor: listaMap?['color'] as String?,
      esVotoNulo: json['es_voto_nulo'] as bool? ?? false,
      fechaHora: DateTime.tryParse(json['fecha_hora'] as String? ?? '')?.toLocal() ??
          DateTime.now(),
    );
  }
}