import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiClient {
  final http.Client _client;

  // Nota candidata: Si usas el emulador de Android, usa 'http://10.0.2.2:8000'
  // Si pruebas desde Brave (Web) o iOS, usa 'http://127.0.0.1:8000'
  final String baseUrl = 'http://127.0.0.1:8000';

  String? _jwtToken;

  ApiClient({required http.Client client}) : _client = client;

  // Método para inyectar el token una vez que el usuario hace login
  void setToken(String token) {
    _jwtToken = token;
  }

  // Getter privado para los headers comunes
  Map<String, String> get _headers {
    final headers = {'Content-Type': 'application/json'};
    if (_jwtToken != null) {
      headers['Authorization'] = 'Bearer $_jwtToken';
    }
    return headers;
  }

  // Envoltorio para GET
  Future<http.Response> get(String endpoint) async {
    return await _client.get(Uri.parse('$baseUrl$endpoint'), headers: _headers);
  }

  // Envoltorio para POST
  Future<http.Response> post(String endpoint, {Map<String, dynamic>? body}) async {
    return await _client.post(
      Uri.parse('$baseUrl$endpoint'),
      headers: _headers,
      body: body != null ? jsonEncode(body) : null,
    );
  }

  // ... código anterior de ApiClient ...

  // Nuevo método para subir archivos (Multipart)
  Future<http.StreamedResponse> postMultipart(String endpoint, String filePath, {String fileField = 'file'}) async {
    final request = http.MultipartRequest(
        'POST',
        Uri.parse('$baseUrl$endpoint')
    );

    // Agregamos los headers, incluyendo el Token JWT que ya tenemos guardado
    request.headers.addAll(_headers);

    // Adjuntamos el archivo desde la ruta local del dispositivo
    request.files.add(
        await http.MultipartFile.fromPath(
          fileField,
          filePath,
        )
    );

    // Enviamos la petición
    return await request.send();
  }

  Future<http.Response> delete(String endpoint) async {
    return await _client.delete(
      Uri.parse('$baseUrl$endpoint'),
      headers: _headers, // Usa el JWT inyectado automáticamente
    );
  }

// Puedes agregar put() y delete() siguiendo el mismo patrón...
}