import 'dart:convert';
import 'package:http/http.dart' as http;
import 'dart:typed_data';
import 'package:http_parser/http_parser.dart';

class ApiClient {
  final http.Client _client;

  // Nota candidata: Si usas el emulador de Android, usa 'http://10.0.2.2:8000'
  // Si pruebas desde Brave (Web) o iOS, usa 'http://127.0.0.1:8000'
  final String baseUrl = 'http://107.23.198.50';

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

  // PUT request para actualizar datos
  Future<http.Response> put(String path, {Map<String, dynamic>? body}) async {
    final url = Uri.parse('$baseUrl$path');

    // 🔄 Cambiado 'http.put' por '_client.put' y 'headers' por '_headers'
    final response = await _client.put(
      url,
      headers: _headers, // 🔥 El guion bajo soluciona el error
      body: body != null ? jsonEncode(body) : null,
    );

    return response;
  }

  Future<http.Response> postMultipartBytes(String endpoint, Uint8List bytes, String fileName, {String fileField = 'file'}) async {
    final request = http.MultipartRequest(
        'POST',
        Uri.parse('$baseUrl$endpoint')
    );

    // 🔥 1. SOLO INYECTAMOS EL TOKEN (Evitamos el application/json que causa el 415)
    if (_jwtToken != null) {
      request.headers['Authorization'] = 'Bearer $_jwtToken';
    }

    final extension = fileName.split('.').last.toLowerCase();
    MediaType mediaType;

    switch (extension) {
      case 'pdf': mediaType = MediaType('application', 'pdf'); break;
      case 'jpg':
      case 'jpeg': mediaType = MediaType('image', 'jpeg'); break;
      case 'png': mediaType = MediaType('image', 'png'); break;
      case 'gif': mediaType = MediaType('image', 'gif'); break;
      case 'webp': mediaType = MediaType('image', 'webp'); break;
      default: mediaType = MediaType('application', 'octet-stream');
    }

    request.files.add(
        http.MultipartFile.fromBytes(
          fileField,
          bytes,
          filename: fileName,
          contentType: mediaType,
        )
    );

    final streamedResponse = await request.send();
    return await http.Response.fromStream(streamedResponse);
  }

}