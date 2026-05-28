import 'dart:convert';
import '../../../../core/network/api_client.dart';
import '../models/agenda_model.dart';

class AgendaRemoteDataSource {
  final ApiClient apiClient;

  AgendaRemoteDataSource({required this.apiClient});

  Future<List<AgendaModel>> getAgendas() async {
    final response = await apiClient.get('/agenda/');

    if (response.statusCode == 200) {
      final List<dynamic> jsonList = jsonDecode(response.body);
      return jsonList.map((json) => AgendaModel.fromJson(json)).toList();
    } else {
      throw Exception('Error al cargar agendas');
    }
  }

  Future<AgendaModel> createAgenda(String titulo, String descripcion, String tipo) async {
    final response = await apiClient.post('/agenda/', body: {
      'titulo': titulo,
      'descripcion': descripcion,
      'tipo': tipo,
    });

    if (response.statusCode == 200 || response.statusCode == 201) {
      return AgendaModel.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('Error al crear agenda');
    }
  }

  // ... (código anterior)

  Future<void> deleteAgenda(int id) async {
    final response = await apiClient.delete('/agenda/$id');

    // Asumimos que 200 o 204 es éxito en tu API FastAPI
    if (response.statusCode != 200 && response.statusCode != 204) {
      throw Exception('Error al eliminar la agenda');
    }
  }
  // ... métodos anteriores (get, create, delete)

  Future<bool> uploadMedia(int agendaId, String filePath) async {
    // Usamos el endpoint que definiste en la API: /agenda/{id}/media
    final response = await apiClient.postMultipart('/agenda/$agendaId/media', filePath);

    // Evaluamos el status code (Requisito de 5 pts en Cliente HTTP)
    if (response.statusCode == 200 || response.statusCode == 201) {
      return true; // Subida exitosa
    } else if (response.statusCode == 413) {
      throw Exception('El archivo es demasiado grande (Máximo 10MB)');
    } else {
      throw Exception('Error al subir el archivo');
    }
  }

// Agrega el delete aquí usando apiClient.delete() si lo agregaste al ApiClient
}