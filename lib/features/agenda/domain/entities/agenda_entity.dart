class AgendaEntity {
  final int id;
  final String titulo;
  final String descripcion;
  final String tipo; // "tarea", "apunte", "investigación", "personalizado"
  final String? media; // URL de la imagen o archivo adjuntado

  AgendaEntity({
    required this.id,
    required this.titulo,
    required this.descripcion,
    required this.tipo,
    this.media,
  });

  factory AgendaEntity.fromJson(Map<String, dynamic> json) {
    return AgendaEntity(
      id: json['id'],
      titulo: json['titulo'],
      descripcion: json['descripcion'],
      // 🔥 Cambia 'tipo' por 'clase' si así viene de tu API
      tipo: json['clase'] ?? json['tipo'] ?? 'tarea',
      media: json['media'],
    );
  }
}