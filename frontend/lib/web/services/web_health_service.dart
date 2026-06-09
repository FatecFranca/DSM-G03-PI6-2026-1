// lib/web/services/web_health_service.dart
import '../../core/api_client.dart';

class WebHealthService {
  final ApiClient _apiClient;

  WebHealthService(this._apiClient);

  Future<List<Map<String, dynamic>>> listHealthRecords(String token) async {
    try {
      final response = await _apiClient.getJson('/health-records', token: token);
      final data = response['data'] as List<dynamic>? ?? [];
      return data.whereType<Map<String, dynamic>>().toList();
    } catch (e) {
      print('Erro ao listar registros de saúde web: $e');
      return [];
    }
  }

  Future<Map<String, dynamic>> getHealthStats(String token) async {
    try {
      final records = await listHealthRecords(token);
      
      final Map<String, int> byType = {};
      final Map<String, int> byStatus = {};
      final Map<String, int> byMonth = {};
      
      for (var record in records) {
        // Por tipo
        final type = record['type']?.toString() ?? 'outro';
        byType[type] = (byType[type] ?? 0) + 1;
        
        // Por status
        final status = record['status']?.toString() ?? 'unknown';
        byStatus[status] = (byStatus[status] ?? 0) + 1;
        
        // Por mês
        final dateStr = record['date'] ?? record['createdAt'];
        if (dateStr != null) {
          try {
            final date = DateTime.parse(dateStr.toString());
            final monthKey = '${date.month}/${date.year}';
            byMonth[monthKey] = (byMonth[monthKey] ?? 0) + 1;
          } catch (e) {}
        }
      }
      
      return {
        'total': records.length,
        'byType': byType,
        'byStatus': byStatus,
        'byMonth': byMonth,
        'records': records,
      };
    } catch (e) {
      print('Erro ao buscar stats de saúde: $e');
      return {
        'total': 0,
        'byType': {},
        'byStatus': {},
        'byMonth': {},
        'records': [],
      };
    }
  }
}