import '../../domain/entities/group_entity.dart';

class GroupModel extends GroupEntity {
  GroupModel({
    required super.id,
    required super.nombre,
    required super.descripcion,
  });

  factory GroupModel.fromJson(Map<String, dynamic> json) {
    return GroupModel(
      id: json['id'],
      nombre: json['nombre'],
      // Si la descripción es nula en tu API, ponemos un string vacío
      descripcion: json['descripcion'] ?? '',
    );
  }
}