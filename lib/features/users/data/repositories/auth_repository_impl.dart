import '../../domain/entities/user_entity.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_datasource.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource remoteDataSource;

  AuthRepositoryImpl({required this.remoteDataSource});

  @override
  Future<UserEntity> login(String usuario, String password) async {
    return await remoteDataSource.login(usuario, password);
  }

  @override
  Future<bool> register(String nombre, String usuario, String correo, String password) async {
    return await remoteDataSource.register(nombre, usuario, correo, password);
  }
}