import 'dart:convert';
import '../../../../core/network/api_client.dart';
import '../models/agenda_model.dart';
import 'dart:typed_data';
import 'package:http/http.dart' as http;

class AgendaRemoteDataSource {
  final ApiClient apiClient;

  AgendaRemoteDataSource({required this.apiClient});

  Future<List<AgendaModel>> getAgendas() async {
    // 💥 TRUCO CACHE-BUSTER: Agregamos el timestamp actual al final de la URL
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final response = await apiClient.get('/agenda/?t=$timestamp');

    if (response.statusCode == 200) {
      final List<dynamic> jsonList = jsonDecode(response.body);
      return jsonList.map((json) => AgendaModel.fromJson(json)).toList();
    } else {
      throw Exception('Error al cargar las agendas');
    }
  }

  Future<AgendaModel> createAgenda(String titulo, String descripcion, String tipo) async {
    final response = await apiClient.post('/agenda/', body: {
      'titulo': titulo,
      'descripcion': descripcion,
      'clase': tipo,
    });

    if (response.statusCode == 200 || response.statusCode == 201) {
      return AgendaModel.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('Error al crear agenda');
    }
  }


  Future<void> deleteAgenda(int id) async {
    final response = await apiClient.delete('/agenda/$id');

    // Asumimos que 200 o 204 es éxito en tu API FastAPI
    if (response.statusCode != 200 && response.statusCode != 204) {
      throw Exception('Error al eliminar la agenda');
    }
  }

  Future<bool> uploadMedia(int agendaId, Uint8List bytes, String fileName) async {
    // 🚀 Cambiamos 'fileField' a 'archivo' para que coincida exactamente con lo que pide tu FastAPI
    final response = await apiClient.postMultipartBytes(
      '/agenda/$agendaId/media',
      bytes,
      fileName,
      fileField: 'archivo', // 🔥 ¡ESTA ES LA LLAVE DE LA VICTORIA!
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      return true;
    } else {
      print('🚨 FASTAPI RECHAZÓ EL ARCHIVO. MOTIVO: ${response.body}');
      throw Exception('Error al subir el archivo al servidor: ${response.statusCode}');
    }
  }

  Future<void> updateAgenda(int id, String titulo, String descripcion, String tipo) async {
    // Usamos apiClient en lugar de http directo
    final response = await apiClient.put('/agenda/$id', body: {
      'titulo': titulo,
      'descripcion': descripcion,
      'clase': tipo,
    });

    // Asumimos que 200 o 204 es éxito
    if (response.statusCode != 200 && response.statusCode != 204) {
      throw Exception('Error al actualizar la agenda: ${response.statusCode}');
    }
  }

}