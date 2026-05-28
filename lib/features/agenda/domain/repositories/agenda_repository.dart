import '../entities/agenda_entity.dart';

abstract class AgendaRepository {
  Future<List<AgendaEntity>> getAgendas();
  Future<AgendaEntity> createAgenda(String titulo, String descripcion, String tipo);
  Future<void> deleteAgenda(int id);
  // ... métodos anteriores (get, create, delete)
  Future<bool> uploadMedia(int agendaId, String filePath);
// Aquí puedes agregar updateAgenda después
}