import '../../../core/di/service_locator.dart';
import '../data/datasources/auth_remote_datasource.dart';
import '../data/repositories/auth_repository_impl.dart';

void setupAuthDI(ServiceLocator locator) {
  locator.authRemoteDataSource = AuthRemoteDataSource(apiClient: locator.apiClient);
  locator.authRepository = AuthRepositoryImpl(remoteDataSource: locator.authRemoteDataSource);
}