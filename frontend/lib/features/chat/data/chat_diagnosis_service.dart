import '../../../core/api_client.dart';
import '../../../core/session/session_manager.dart';

class ChatDiagnosisService {
  ChatDiagnosisService(this._client);

  final ApiClient _client;

  Future<List<SymptomQuestion>> getQuestions({String? token}) async {
    final json = await _client.getJson('/analytics/questions', token: token);
    final raw = json['questions'];
    if (raw is! List) return [];

    return raw
        .whereType<Map<String, dynamic>>()
        .map(SymptomQuestion.fromJson)
        .toList();
  }

  Future<List<DiagnosisSuggestion>> diagnose({
    required List<String> symptoms,
    List<String> excludedSymptoms = const [],
    String? token,
  }) async {
    final json = await _client.postJson(
      '/analytics/diagnose',
      token: token,
      body: {
        'symptoms': symptoms,
        'excludedSymptoms': excludedSymptoms,
      },
    );
    final raw = json['suggestions'];
    if (raw is! List) return [];

    return raw
        .whereType<Map<String, dynamic>>()
        .map(DiagnosisSuggestion.fromJson)
        .toList();
  }

  Future<void> saveAnalysisHistory({
    required String initialInput,
    required List<String> selectedSymptoms,
    required List<String> excludedSymptoms,
    required List<DiagnosisSuggestion> suggestions,
    required String finalDiagnosis,
    required List<Map<String, dynamic>> chatMessages,
    String? token,
  }) async {
    final resolvedToken = token ?? await SessionManager.getToken();
    await _client.postJson(
      '/analytics/history',
      token: resolvedToken,
      body: {
        'initialInput': initialInput,
        'selectedSymptoms': selectedSymptoms,
        'excludedSymptoms': excludedSymptoms,
        'suggestions': suggestions
            .map((s) => {
                  'id': s.id,
                  'name': s.name,
                  'symptoms': s.symptoms,
                  'probability': s.probability,
                  'score': s.score,
                })
            .toList(),
        'finalDiagnosis': finalDiagnosis,
        'chatMessages': chatMessages
            .map((m) => {
                  'tipo': m['tipo']?.toString() ?? 'usuario',
                  'texto': m['texto']?.toString() ?? '',
                  'hora': (m['hora'] is DateTime)
                      ? (m['hora'] as DateTime).toIso8601String()
                      : DateTime.now().toIso8601String(),
                })
            .toList(),
      },
    );
  }

  Future<List<AnalysisHistoryItem>> listAnalysisHistory({String? token}) async {
    final resolvedToken = token ?? await SessionManager.getToken();
    final json = await _client.getJson('/analytics/history', token: resolvedToken);
    final raw = json['data'];
    if (raw is! List) return [];
    return raw
        .whereType<Map<String, dynamic>>()
        .map(AnalysisHistoryItem.fromJson)
        .toList();
  }
}

class SymptomQuestion {
  SymptomQuestion({
    required this.key,
    required this.question,
    required this.description,
  });

  final String key;
  final String question;
  final String description;

  factory SymptomQuestion.fromJson(Map<String, dynamic> json) {
    return SymptomQuestion(
      key: (json['key'] ?? '').toString(),
      question: (json['question'] ?? '').toString(),
      description: (json['description'] ?? '').toString(),
    );
  }
}

class DiagnosisSuggestion {
  DiagnosisSuggestion({
    required this.id,
    required this.name,
    required this.symptoms,
    required this.probability,
    required this.score,
  });

  final String id;
  final String name;
  final List<String> symptoms;
  final double probability;
  final int score;

  factory DiagnosisSuggestion.fromJson(Map<String, dynamic> json) {
    final rawSymptoms = json['symptoms'];
    return DiagnosisSuggestion(
      id: (json['id'] ?? '').toString(),
      name: (json['name'] ?? '').toString(),
      symptoms: rawSymptoms is List ? rawSymptoms.map((e) => e.toString()).toList() : <String>[],
      probability: (json['probability'] as num?)?.toDouble() ?? 0,
      score: (json['score'] as num?)?.toInt() ?? 0,
    );
  }
}

class AnalysisHistoryItem {
  AnalysisHistoryItem({
    required this.id,
    required this.initialInput,
    required this.finalDiagnosis,
    required this.createdAt,
  });

  final String id;
  final String initialInput;
  final String finalDiagnosis;
  final DateTime createdAt;

  factory AnalysisHistoryItem.fromJson(Map<String, dynamic> json) {
    return AnalysisHistoryItem(
      id: (json['id'] ?? '').toString(),
      initialInput: (json['initialInput'] ?? '').toString(),
      finalDiagnosis: (json['finalDiagnosis'] ?? '').toString(),
      createdAt: DateTime.tryParse((json['createdAt'] ?? '').toString()) ?? DateTime.now(),
    );
  }
}
