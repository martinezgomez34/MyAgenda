import 'package:agenda/features/agenda/data/datasources/agenda_remote_datasource.dart';
import 'package:agenda/features/agenda/data/repositories/agenda_repository_impl.dart';
import 'package:agenda/features/agenda/domain/repositories/agenda_repository.dart';
import 'package:http/http.dart' as http;
import '../network/api_client.dart';
import '../../features/users/data/datasources/auth_remote_datasource.dart';
import '../../features/users/data/repositories/auth_repository_impl.dart';
import '../../features/users/domain/repositories/auth_repository.dart';

class ServiceLocator {
  static final ServiceLocator _instance = ServiceLocator._internal();
  factory ServiceLocator() => _instance;
  ServiceLocator._internal();

  // Core
  late final ApiClient apiClient;

  // DataSources
  late final AuthRemoteDataSource authRemoteDataSource;
  late final AgendaRemoteDataSource agendaRemoteDataSource; // NUEVO

  // Repositories
  late final AuthRepository authRepository;
  late final AgendaRepository agendaRepository; // NUEVO

  void setup() {
    final httpClient = http.Client();
    apiClient = ApiClient(client: httpClient);

    // Auth
    authRemoteDataSource = AuthRemoteDataSource(apiClient: apiClient);
    authRepository = AuthRepositoryImpl(remoteDataSource: authRemoteDataSource);

    // Agenda (NUEVO)
    agendaRemoteDataSource = AgendaRemoteDataSource(apiClient: apiClient);
    agendaRepository = AgendaRepositoryImpl(remoteDataSource: agendaRemoteDataSource);
  }
}