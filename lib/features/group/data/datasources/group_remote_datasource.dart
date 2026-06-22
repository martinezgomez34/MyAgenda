import 'dart:convert';
import '../../../../core/network/api_client.dart';
import '../models/group_model.dart';

class GroupRemoteDataSource {
  final ApiClient apiClient;

  GroupRemoteDataSource({required this.apiClient});

  Future<List<GroupModel>> getGroups() async {
    final response = await apiClient.get('/grupos/');

    if (response.statusCode == 200) {
      final List<dynamic> jsonList = jsonDecode(response.body);
      return jsonList.map((json) => GroupModel.fromJson(json)).toList();
    } else {
      throw Exception('Error al cargar los grupos');
    }
  }
}