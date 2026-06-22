import '../../../core/di/service_locator.dart';
import '../data/datasources/group_remote_datasource.dart';
import '../data/repositories/group_repository_impl.dart';

void setupGroupDI(ServiceLocator locator) {
  locator.groupRemoteDataSource = GroupRemoteDataSource(apiClient: locator.apiClient);
  locator.groupRepository = GroupRepositoryImpl(remoteDataSource: locator.groupRemoteDataSource);
}