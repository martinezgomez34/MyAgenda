import 'dart:convert';
import '../../../../core/network/api_client.dart';
import '../models/user_model.dart';

class AuthRemoteDataSource {
  // 1. Cambiamos http.Client por nuestro ApiClient
  final ApiClient apiClient;

  // 2. Actualizamos el nombre del parámetro requerido
  AuthRemoteDataSource({required this.apiClient});

  Future<UserModel> login(String usuario, String password) async {
    // 3. Usamos nuestro apiClient. Como ya tiene la baseUrl,
    // solo le pasamos el endpoint '/usuarios/login'
    final response = await apiClient.post(
      '/usuarios/login',
      body: {
        'usuario': usuario,
        'contraseña': password,
      },
    );

    if (response.statusCode == 200) {
      final user = UserModel.fromJson(jsonDecode(response.body));

      // ¡Súper importante! Guardamos el token en el ApiClient
      // para que las futuras peticiones (como el CRUD) ya vayan autorizadas
      apiClient.setToken(user.token);

      return user;
    } else {
      throw Exception('Error al iniciar sesión: Credenciales inválidas');
    }
  }
}