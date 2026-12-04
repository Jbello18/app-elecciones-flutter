import '../domain/candidato.dart';

class CandidatoModel extends Candidato {
  const CandidatoModel({
    required super.id,
    required super.nombres,
    required super.apellidos,
    required super.cargo,
    super.foto = '',
    required super.listaElectoralId,
    super.listaNombre,
    super.listaNumero,
    super.listaColor,
  });

  factory CandidatoModel.fromJson(Map<String, dynamic> json) {
    final listaMap = json['lista_electoral'] as Map<String, dynamic>?;
    return CandidatoModel(
      id: (json['id'] as num).toInt(),
      nombres: json['nombres'] as String? ?? '',
      apellidos: json['apellidos'] as String? ?? '',
      cargo: json['cargo'] as String? ?? '',
      foto: json['foto'] as String? ?? '',
      listaElectoralId: (json['lista_electoral_id'] as num).toInt(),
      listaNombre: listaMap?['nombre'] as String?,
      listaNumero: (listaMap?['numero'] as num?)?.toInt(),
      listaColor: listaMap?['color'] as String?,
    );
  }

  Map<String, dynamic> toPayloadJson() {
    return {
      'nombres': nombres.trim(),
      'apellidos': apellidos.trim(),
      'cargo': cargo.trim(),
      'foto': foto.trim(),
      'lista_electoral_id': listaElectoralId,
    };
  }
}