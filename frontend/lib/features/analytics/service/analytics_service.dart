// features/analytics/analytics_service.dart
import 'dart:convert';
import 'package:agro_diagnostico/core/api_client.dart';


class AnalyticsService {
  final ApiClient _apiClient;

  AnalyticsService(this._apiClient);

  Future<AnalyticsSummary> getSummary(String token) async {
    try {
      // Mude de '/analytics/summary' para '/api/analytics/summary'
      final response = await _apiClient.getJson('/api/analytics/summary', token: token);
      return AnalyticsSummary.fromJson(response);
    } catch (e) {
      print('Erro ao buscar summary: $e');
      return AnalyticsSummary(
        totalCases: 0,
        totalTreatments: 0,
        successRate: 0,
        monitoredAnimals: 0,
      );
    }
  }

  Future<List<MonthlyOccurrence>> getMonthlyOccurrences(String token) async {
    try {
      final response = await _apiClient.getJson('/api/analytics/monthly', token: token);
      final list = response['data'] as List<dynamic>? ?? [];
      return list.map((item) => MonthlyOccurrence.fromJson(item)).toList();
    } catch (e) {
      print('Erro ao buscar monthly: $e');
      return [];
    }
  }

  Future<List<DiseaseDistribution>> getDiseaseDistribution(String token) async {
    try {
      final response = await _apiClient.getJson('/api/analytics/diseases', token: token);
      final list = response['data'] as List<dynamic>? ?? [];
      return list.map((item) => DiseaseDistribution.fromJson(item)).toList();
    } catch (e) {
      print('Erro ao buscar diseases: $e');
      return [];
    }
  }

  Future<List<RecoveryTime>> getRecoveryTimes(String token) async {
    try {
      final response = await _apiClient.getJson('/api/analytics/recovery', token: token);
      final list = response['data'] as List<dynamic>? ?? [];
      return list.map((item) => RecoveryTime.fromJson(item)).toList();
    } catch (e) {
      print('Erro ao buscar recovery: $e');
      return [];
    }
  }

  Future<List<SeasonalPattern>> getSeasonalPatterns(String token) async {
    try {
      final response = await _apiClient.getJson('/api/analytics/seasonal', token: token);
      final list = response['data'] as List<dynamic>? ?? [];
      return list.map((item) => SeasonalPattern.fromJson(item)).toList();
    } catch (e) {
      print('Erro ao buscar seasonal: $e');
      return [];
    }
  }

  Future<List<AffectedAnimal>> getMostAffectedAnimals(String token) async {
    try {
      final response = await _apiClient.getJson('/api/analytics/most-affected', token: token);
      final list = response['data'] as List<dynamic>? ?? [];
      return list.map((item) => AffectedAnimal.fromJson(item)).toList();
    } catch (e) {
      print('Erro ao buscar most-affected: $e');
      return [];
    }
  }

  Future<List<PredictionAlert>> getPredictionAlerts(String token) async {
    try {
      final response = await _apiClient.getJson('/api/analytics/predictions', token: token);
      final list = response['data'] as List<dynamic>? ?? [];
      return list.map((item) => PredictionAlert.fromJson(item)).toList();
    } catch (e) {
      print('Erro ao buscar predictions: $e');
      return [
        PredictionAlert(
          level: 'low',
          title: 'Análise Disponível',
          description: 'Registre mais ocorrências de saúde para gerar análises preditivas',
        )
      ];
    }
  }
}
// Modelos
class AnalyticsSummary {
  final int totalCases;
  final int totalTreatments;
  final double successRate;
  final int monitoredAnimals;
  final String? mainInsight;
  final String? mainInsightDetail;
  final String? secondaryInsight;
  final String? secondaryInsightDetail;
  final String? tertiaryInsight;
  final String? tertiaryInsightDetail;

  AnalyticsSummary({
    required this.totalCases,
    required this.totalTreatments,
    required this.successRate,
    required this.monitoredAnimals,
    this.mainInsight,
    this.mainInsightDetail,
    this.secondaryInsight,
    this.secondaryInsightDetail,
    this.tertiaryInsight,
    this.tertiaryInsightDetail,
  });

  factory AnalyticsSummary.fromJson(Map<String, dynamic> json) {
    return AnalyticsSummary(
      totalCases: json['totalCases'] ?? 0,
      totalTreatments: json['totalTreatments'] ?? 0,
      successRate: (json['successRate'] ?? 0).toDouble(),
      monitoredAnimals: json['monitoredAnimals'] ?? 0,
      mainInsight: json['mainInsight'],
      mainInsightDetail: json['mainInsightDetail'],
      secondaryInsight: json['secondaryInsight'],
      secondaryInsightDetail: json['secondaryInsightDetail'],
      tertiaryInsight: json['tertiaryInsight'],
      tertiaryInsightDetail: json['tertiaryInsightDetail'],
    );
  }
}

class MonthlyOccurrence {
  final String month;
  final int total;
  final Map<String, int> diseases;

  MonthlyOccurrence({
    required this.month,
    required this.total,
    required this.diseases,
  });

  factory MonthlyOccurrence.fromJson(Map<String, dynamic> json) {
    return MonthlyOccurrence(
      month: json['month'] ?? '',
      total: json['total'] ?? 0,
      diseases: Map<String, int>.from(json['diseases'] ?? {}),
    );
  }
}

class DiseaseDistribution {
  final String name;
  final int count;

  DiseaseDistribution({required this.name, required this.count});

  factory DiseaseDistribution.fromJson(Map<String, dynamic> json) {
    return DiseaseDistribution(
      name: json['name'] ?? 'Desconhecido',
      count: json['count'] ?? 0,
    );
  }
}

class RecoveryTime {
  final String disease;
  final int days;

  RecoveryTime({required this.disease, required this.days});

  factory RecoveryTime.fromJson(Map<String, dynamic> json) {
    return RecoveryTime(
      disease: json['disease'] ?? 'Doença',
      days: json['days'] ?? 0,
    );
  }
}

class SeasonalPattern {
  final String season;
  final int count;
  final String? insight;

  SeasonalPattern({required this.season, required this.count, this.insight});

  factory SeasonalPattern.fromJson(Map<String, dynamic> json) {
    return SeasonalPattern(
      season: json['season'] ?? '',
      count: json['count'] ?? 0,
      insight: json['insight'],
    );
  }
}

class AffectedAnimal {
  final String id;
  final String name;
  final String? identifier;
  final int diseaseCount;

  AffectedAnimal({
    required this.id,
    required this.name,
    this.identifier,
    required this.diseaseCount,
  });

  factory AffectedAnimal.fromJson(Map<String, dynamic> json) {
    return AffectedAnimal(
      id: json['id'] ?? '',
      name: json['name'] ?? json['identifier'] ?? 'Animal',
      identifier: json['identifier'],
      diseaseCount: json['diseaseCount'] ?? 0,
    );
  }
}

class PredictionAlert {
  final String level; // high, medium, low
  final String title;
  final String description;

  PredictionAlert({
    required this.level,
    required this.title,
    required this.description,
  });

  factory PredictionAlert.fromJson(Map<String, dynamic> json) {
    return PredictionAlert(
      level: json['level'] ?? 'low',
      title: json['title'] ?? 'Informação',
      description: json['description'] ?? 'Sem alertas no momento',
    );
  }
}