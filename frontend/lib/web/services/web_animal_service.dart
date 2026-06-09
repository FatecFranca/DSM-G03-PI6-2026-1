// lib/web/services/web_animal_service.dart
import '../../core/api_client.dart';

class WebAnimalService {
  final ApiClient _apiClient;

  WebAnimalService(this._apiClient);

  Future<List<Map<String, dynamic>>> listAnimals(String token) async {
    try {
      final response = await _apiClient.getJson('/animals', token: token);
      final data = response['data'] as List<dynamic>? ?? [];
      return data.whereType<Map<String, dynamic>>().toList();
    } catch (e) {
      print('Erro ao listar animais web: $e');
      return [];
    }
  }

  Future<Map<String, dynamic>?> getAnimal(String token, String id) async {
    try {
      final response = await _apiClient.getJson('/animals/$id', token: token);
      return response['data'] as Map<String, dynamic>?;
    } catch (e) {
      print('Erro ao buscar animal web: $e');
      return null;
    }
  }

  Future<Map<String, dynamic>> createAnimal(String token, Map<String, dynamic> data) async {
    final response = await _apiClient.postJson('/animals', body: data, token: token); 
    return response;
  }

  Future<Map<String, dynamic>> updateAnimal(String token, String id, Map<String, dynamic> data) async {
    final response = await _apiClient.putJson('/animals/$id', body: data, token: token);
    return response;
  }

  Future<void> deleteAnimal(String token, String id) async {
    await _apiClient.deleteJson('/animals/$id', token: token);
  }
}