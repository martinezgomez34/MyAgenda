import '../../domain/entities/agenda_entity.dart';

class AgendaModel extends AgendaEntity {
  AgendaModel({
    required super.id,
    required super.titulo,
    required super.descripcion,
    required super.tipo,
  });

  factory AgendaModel.fromJson(Map<String, dynamic> json) {
    return AgendaModel(
      id: json['id'],
      titulo: json['titulo'],
      descripcion: json['descripcion'] ?? '',
      tipo: json['tipo'],
    );
  }
}