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

  // Añade esto en tu AuthRemoteDataSource
  Future<bool> register(String nombre, String usuario, String correo, String password) async {
    final response = await apiClient.post('/usuarios/registro', body: {
      "nombre": nombre,
      "usuario": usuario,
      "correo": correo,
      "contraseña": password // Ojo: tu API espera la "ñ" según la documentación
    });

    if (response.statusCode == 200 || response.statusCode == 201) {
      return true;
    } else {
      // Si la API devuelve error (ej. usuario ya existe), lo capturamos
      throw Exception('Error al registrar: verifica tus datos o el usuario ya existe');
    }
  }
}