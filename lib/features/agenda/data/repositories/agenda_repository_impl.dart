import '../../domain/entities/agenda_entity.dart';
import '../../domain/repositories/agenda_repository.dart';
import '../datasources/agenda_remote_datasource.dart';

class AgendaRepositoryImpl implements AgendaRepository {
  final AgendaRemoteDataSource remoteDataSource;

  AgendaRepositoryImpl({required this.remoteDataSource});

  @override
  Future<List<AgendaEntity>> getAgendas() async {
    return await remoteDataSource.getAgendas();
  }

  @override
  Future<AgendaEntity> createAgenda(String titulo, String descripcion, String tipo) async {
    return await remoteDataSource.createAgenda(titulo, descripcion, tipo);
  }

  @override
  Future<void> deleteAgenda(int id) async {
    await remoteDataSource.deleteAgenda(id);
  }

  // Aquí está el método uploadMedia que faltaba
  @override
  Future<bool> uploadMedia(int agendaId, String filePath) async {
    return await remoteDataSource.uploadMedia(agendaId, filePath);
  }
}