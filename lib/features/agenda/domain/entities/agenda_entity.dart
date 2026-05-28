class AgendaEntity {
  final int id;
  final String titulo;
  final String descripcion;
  final String tipo; // "tarea", "apunte", "investigación", "personalizado"

  AgendaEntity({
    required this.id,
    required this.titulo,
    required this.descripcion,
    required this.tipo,
  });
}