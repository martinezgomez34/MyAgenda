import '../../../core/di/service_locator.dart';
import '../data/datasources/agenda_remote_datasource.dart';
import '../data/repositories/agenda_repository_impl.dart';

void setupAgendaDI(ServiceLocator locator) {
  locator.agendaRemoteDataSource = AgendaRemoteDataSource(apiClient: locator.apiClient);
  locator.agendaRepository = AgendaRepositoryImpl(remoteDataSource: locator.agendaRemoteDataSource);
}