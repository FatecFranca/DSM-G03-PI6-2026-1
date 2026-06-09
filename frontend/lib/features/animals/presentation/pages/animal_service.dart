import '../../../../core/api_client.dart';

class AnimalService {
  AnimalService(this._client);

  final ApiClient _client;
  
  Map<String, dynamic> _normalizeAnimal(Map<String, dynamic> raw) {
    final normalized = Map<String, dynamic>.from(raw);
    final id = normalized['id'] ?? normalized['_id'];
    if (id != null) {
      normalized['id'] = id.toString();
    }
    return normalized;
  }

  Future<List<Map<String, dynamic>>> listAnimals(String token) async {
    final json = await _client.getJson('/animals', token: token);
    final data = json['data'];
    if (data is List) {
      return data
          .whereType<Map<String, dynamic>>()
          .map(_normalizeAnimal)
          .toList();
    }
    return [];
  }

  Future<Map<String, dynamic>> getAnimal(String token, String id) async {
    final json = await _client.getJson('/animals/$id', token: token);
    final raw = (json['data'] as Map<String, dynamic>?) ?? json;
    return _normalizeAnimal(raw);
  }

  Future<Map<String, dynamic>> createAnimal(
    String token, Map<String, Object?> animalData, {
    required String identifier,
    String? name,
    String? species,
    String? breed,
    String? farm,
    String? lot,
    double? weight,
    double? production,
    DateTime? acquisitionDate,
    String? color,
    String? mother,
    String? father,
    DateTime? birthDate, double? temperature, String? notes, String? gender, String? purchaseStatus, String? healthStatus,
  }) async {
    final json = await _client.postJson(
      '/animals',
      token: token,
      body: {
        'identifier': identifier,
        if (name != null && name.isNotEmpty) 'name': name,
        if (species != null && species.isNotEmpty) 'species': species,
        if (breed != null && breed.isNotEmpty) 'breed': breed,
        if (farm != null && farm.isNotEmpty) 'farm': farm,
        if (lot != null && lot.isNotEmpty) 'lot': lot,
        if (weight != null) 'weight': weight,
        if (production != null) 'production': production,
        if (birthDate != null) 'birthDate': birthDate.toIso8601String(),
      },
    );
    return _normalizeAnimal(json);
  }


Future<Map<String, dynamic>> updateAnimal(
  String token,
  String id,
  Map<String, dynamic> data,
) async {
  // Remove apenas campos verdadeiramente não enviados (chave inexistente)
  // NÃO remove campos com valor null — o backend já trata isso
  final json = await _client.putJson('/animals/$id', token: token, body: data);
  return _normalizeAnimal(json);
}


Future<void> deleteAnimal(String token, String id) async {
    try {
      await _client.deleteJson('/animals/$id', token: token);
      print('Animal $id deletado com sucesso');
    } catch (e) {
      print('Erro ao deletar animal: $e');
      rethrow;
    }
  }
  Future<void> addHealthRecord(String token, String id, Map<String, dynamic> record) async {
  await _client.postJson(
    '/animals/$id/health',
    token: token,
    body: record,
  );
}
}