import '../../domain/entities/agenda_entity.dart';

class AgendaModel extends AgendaEntity {
  AgendaModel({
    required super.id,
    required super.titulo,
    required super.descripcion,
    required super.tipo,
    super.media,
  });

  factory AgendaModel.fromJson(Map<String, dynamic> json) {
    return AgendaModel(
      id: json['id'] as int,
      titulo: json['titulo'] as String? ?? '',
      descripcion: json['descripcion'] as String? ?? '',

      // 🔥 2. CAMBIO CLAVE: Tu JSON manda "clase", no "tipo".
      tipo: json['clase'] as String? ?? 'tarea',

      // 🔥 3. Extraemos el media y le decimos a Dart que puede ser String o null
      media: json['media'] as String?,
    );
  }
}