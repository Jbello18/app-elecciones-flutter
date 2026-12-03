class Candidato {
  final int id;
  final String nombres;
  final String apellidos;
  final String cargo;
  final String foto;
  final int listaElectoralId;
  final String? listaNombre;
  final int? listaNumero;
  final String? listaColor;

  const Candidato({
    required this.id,
    required this.nombres,
    required this.apellidos,
    required this.cargo,
    this.foto = '',
    required this.listaElectoralId,
    this.listaNombre,
    this.listaNumero,
    this.listaColor,
  });

  String get nombreCompleto => '$nombres $apellidos'.trim();

  String get iniciales {
    final n = nombres.trim().isNotEmpty ? nombres.trim()[0] : '';
    final a = apellidos.trim().isNotEmpty ? apellidos.trim()[0] : '';
    final res = '$n$a'.toUpperCase();
    return res.isEmpty ? 'C' : res;
  }
}