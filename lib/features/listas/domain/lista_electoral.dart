class ListaElectoral {
  final int id;
  final String nombre;
  final int numero;
  final String logo;
  final String? descripcion;
  final String? presidente;
  final String? vicepresidente;
  final String color;
  final bool estado;

  const ListaElectoral({
    required this.id,
    required this.nombre,
    required this.numero,
    required this.logo,
    this.descripcion,
    this.presidente,
    this.vicepresidente,
    required this.color,
    required this.estado,
  });
}