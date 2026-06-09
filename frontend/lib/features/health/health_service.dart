// features/health/health_service.dart
import '../../core/api_client.dart';

class HealthService {
  HealthService(this._client);

  final ApiClient _client;

  Future<List<Map<String, dynamic>>> listHealthRecords(String token) async {
    final json = await _client.getJson('/health-records', token: token);
    final data = json['data'];
    if (data is List) {
      return data.cast<Map<String, dynamic>>();
    }
    return [];
  }

  Future<Map<String, dynamic>> createHealthRecord(
    String token,
    Map<String, dynamic> data,
  ) async {
    final json = await _client.postJson(
      '/health-records',
      token: token,
      body: data,
    );
    return json;
  }

  Future<void> updateHealthRecord(
    String token,
    String recordId,
    Map<String, dynamic> data,
  ) async {
    await _client.putJson(
      '/health-records/$recordId',
      token: token,
      body: data,
    );
  }

  Future<void> createOccurrence(String token, Map<String, dynamic> data) async {
    await createHealthRecord(token, data);
  }
}