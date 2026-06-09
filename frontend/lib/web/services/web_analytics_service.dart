// lib/web/services/web_analytics_service.dart
import '../../core/api_client.dart';

class WebAnalyticsService {
  final ApiClient _apiClient;

  WebAnalyticsService(this._apiClient);

  Future<Map<String, dynamic>> getDashboardStats(String token) async {
    try {
      print('🔵 Buscando dados do dashboard...');
      
      final animalsResponse = await _apiClient.getJson('/animals', token: token);
      print('🔵 Animals response: ${animalsResponse['data'] is List ? 'List com ${(animalsResponse['data'] as List).length} itens' : 'Não é lista'}');
      
      final healthResponse = await _apiClient.getJson('/health-records', token: token);
      print('🔵 Health response: ${healthResponse['data'] is List ? 'List com ${(healthResponse['data'] as List).length} itens' : 'Não é lista'}');
      
      final animalsList = (animalsResponse['data'] as List<dynamic>? ?? [])
          .whereType<Map<String, dynamic>>()
          .toList();
          
      final healthList = (healthResponse['data'] as List<dynamic>? ?? [])
          .whereType<Map<String, dynamic>>()
          .toList();

      print('🔵 Animais encontrados: ${animalsList.length}');
      print('🔵 Registros de saúde encontrados: ${healthList.length}');

      final result = {
        'totalAnimals': animalsList.length,
        'activeTreatments': healthList.where((r) {
          final status = (r['status'] ?? r['healthStatus'] ?? '').toString().toLowerCase();
          return status == 'active' || status == 'treatment' || status == 'em tratamento';
        }).length,
        'alerts': healthList.where((r) {
          final status = (r['status'] ?? r['healthStatus'] ?? '').toString().toLowerCase();
          return status == 'critical' || status == 'observation' || status == 'em observação';
        }).length,
        'recovered': healthList.where((r) {
          final status = (r['status'] ?? r['healthStatus'] ?? '').toString().toLowerCase();
          return status == 'recovered' || status == 'healthy' || status == 'recuperado' || status == 'saudável';
        }).length,
        'animals': animalsList,
        'healthRecords': healthList,
      };
      
      print('📊 Dashboard stats: ${result['totalAnimals']} animais, ${result['activeTreatments']} tratamentos ativos');
      return result;
    } catch (e, stack) {
      print('❌ Erro ao buscar stats do dashboard web: $e');
      print('❌ Stack: $stack');
      return {
        'totalAnimals': 0,
        'activeTreatments': 0,
        'alerts': 0,
        'recovered': 0,
        'animals': [],
        'healthRecords': [],
      };
    }
  }

  Future<Map<String, dynamic>> getMonthlyStats(String token) async {
  try {
    // Calcular dos registros de saúde diretamente (sem chamar a API que não existe)
    final healthResponse = await _apiClient.getJson('/health-records', token: token);
    final healthList = (healthResponse['data'] as List<dynamic>? ?? [])
        .whereType<Map<String, dynamic>>()
        .toList();
        
    // Agrupar por mês
    final months = ['Jan', 'Fev', 'Mar', 'Abr', 'Mai', 'Jun', 'Jul', 'Ago', 'Set', 'Out', 'Nov', 'Dez'];
    final cases = List.filled(12, 0);
    
    for (var record in healthList) {
      final dateStr = record['date'] ?? record['createdAt'];
      if (dateStr != null) {
        try {
          final date = DateTime.parse(dateStr.toString());
          cases[date.month - 1]++;
        } catch (e) {
          // Ignorar datas inválidas
        }
      }
    }
    
    return {
      'months': months,
      'cases': cases,
    };
  } catch (e) {
    print('❌ Erro ao buscar stats mensais web: $e');
    return {
      'months': ['Jan', 'Fev', 'Mar', 'Abr', 'Mai', 'Jun', 'Jul', 'Ago', 'Set', 'Out', 'Nov', 'Dez'],
      'cases': [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0],
    };
  }
} }