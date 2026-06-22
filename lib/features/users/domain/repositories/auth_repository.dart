import 'package:agenda/features/users/domain/entities/user_entity.dart';

abstract class AuthRepository {
  Future<UserEntity> login(String usuario, String password); // Tu método actual
  // 🔥 Nuevo método:
  Future<bool> register(String nombre, String usuario, String correo, String password);
}
