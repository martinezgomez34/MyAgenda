import '../../domain/entities/agenda_entity.dart';
import '../../domain/repositories/agenda_repository.dart';
import '../datasources/agenda_remote_datasource.dart';
import 'dart:typed_data';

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

  @override
  Future<bool> uploadMedia(int agendaId, Uint8List bytes, String fileName) async {
    // Se los pasamos directamente al remote data source
    return await remoteDataSource.uploadMedia(agendaId, bytes, fileName);
  }

  @override
  Future<void> updateAgenda(int id, String titulo, String descripcion, String tipo) async {
    // Simplemente delegamos la tarea al origen de datos
    await remoteDataSource.updateAgenda(id, titulo, descripcion, tipo);
  }
}