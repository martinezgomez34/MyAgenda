import '../entities/agenda_entity.dart';
import 'dart:typed_data';

abstract class AgendaRepository {
  Future<List<AgendaEntity>> getAgendas();
  Future<AgendaEntity> createAgenda(String titulo, String descripcion, String tipo);
  Future<void> deleteAgenda(int id);
  // ... métodos anteriores (get, create, delete)
  Future<bool> uploadMedia(int agendaId, Uint8List bytes, String fileName);
  Future<void> updateAgenda(int id, String titulo, String descripcion, String tipo);
}