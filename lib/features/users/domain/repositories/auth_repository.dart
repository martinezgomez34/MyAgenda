import 'package:agenda/features/users/domain/entities/user_entity.dart';

abstract class AuthRepository {
  Future<UserEntity> login(String usuario, String password);
}