class VotoRegistrado {
  final int id;
  final int? listaElectoralId;
  final String? listaNombre;
  final int? listaNumero;
  final String? listaColor;
  final bool esVotoNulo;
  final DateTime fechaHora;

  const VotoRegistrado({
    required this.id,
    this.listaElectoralId,
    this.listaNombre,
    this.listaNumero,
    this.listaColor,
    required this.esVotoNulo,
    required this.fechaHora,
  });

  String get etiqueta =>
      esVotoNulo ? 'Voto Nulo' : 'Lista #${listaNumero ?? '-'} - ${listaNombre ?? 'Sin nombre'}';
}