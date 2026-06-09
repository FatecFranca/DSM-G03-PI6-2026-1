// lib/web/pages/web_animal_detail_page.dart
import 'package:agro_diagnostico/web/pages/web_animal_form_page.dart';
import 'package:flutter/material.dart';
import '../../../core/api_client.dart';
import '../../../core/config/theme.dart';
import '../services/web_animal_service.dart';

class WebAnimalDetailPage extends StatefulWidget {
  const WebAnimalDetailPage({
    super.key,
    required this.token,
    required this.animalId,
  });

  final String token;
  final String animalId;

  @override
  State<WebAnimalDetailPage> createState() => _WebAnimalDetailPageState();
}

class _WebAnimalDetailPageState extends State<WebAnimalDetailPage> {
  late final WebAnimalService _animalService;
  Map<String, dynamic>? _animal;
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _animalService = WebAnimalService(ApiClient());
    _loadAnimal();
  }

  Future<void> _loadAnimal() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final animal = await _animalService.getAnimal(widget.token, widget.animalId);
      setState(() {
        _animal = animal;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _errorMessage = e.toString();
        _isLoading = false;
      });
    }
  }

  String _getStatusColor(String? status) {
    final statusLower = (status ?? '').toLowerCase();
    if (statusLower == 'saudável' || statusLower == 'healthy') return '#10b981';
    if (statusLower == 'em tratamento' || statusLower == 'treatment') return '#f59e0b';
    if (statusLower == 'em observação' || statusLower == 'observation') return '#3b82f6';
    if (statusLower == 'doente' || statusLower == 'sick') return '#ef4444';
    return '#6b7280';
  }

  String _getStatusText(String? status) {
    final statusLower = (status ?? '').toLowerCase();
    if (statusLower == 'healthy') return 'Saudável';
    if (statusLower == 'treatment') return 'Em tratamento';
    if (statusLower == 'observation') return 'Em observação';
    if (statusLower == 'sick') return 'Doente';
    return status ?? 'Saudável';
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF0F172A) : const Color(0xFFF1F5F9),
      appBar: AppBar(
        title: const Text('Detalhes do Animal'),
        backgroundColor: AppTheme.primaryGreen,
        foregroundColor: Colors.white,
        centerTitle: false,
        actions: [
          IconButton(
            onPressed: _loadAnimal,
            icon: const Icon(Icons.refresh),
            tooltip: 'Atualizar',
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _errorMessage != null
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.error_outline, size: 64, color: Colors.red),
                      const SizedBox(height: 16),
                      Text('Erro: $_errorMessage'),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: _loadAnimal,
                        child: const Text('Tentar novamente'),
                      ),
                    ],
                  ),
                )
              : _animal == null
                  ? const Center(child: Text('Animal não encontrado'))
                  : SingleChildScrollView(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Header com identificador
                          Container(
                            padding: const EdgeInsets.all(24),
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: [Color(0xFF10b981), Color(0xFF059669)],
                              ),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(16),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withOpacity(0.2),
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                  child: const Icon(
                                    Icons.pets,
                                    size: 40,
                                    color: Colors.white,
                                  ),
                                ),
                                const SizedBox(width: 20),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        _animal?['name'] ?? 'Sem nome',
                                        style: const TextStyle(
                                          fontSize: 24,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.white,
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      Text(
                                        'ID: ${_animal?['identifier'] ?? '-'}',
                                        style: TextStyle(
                                          fontSize: 14,
                                          color: Colors.white.withOpacity(0.8),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                  decoration: BoxDecoration(
                                    color: Color(int.parse('0xFF${_getStatusColor(_animal?['healthStatus'] ?? _animal?['status'])}')).withOpacity(0.2),
                                    borderRadius: BorderRadius.circular(20),
                                    border: Border.all(
                                      color: Color(int.parse('0xFF${_getStatusColor(_animal?['healthStatus'] ?? _animal?['status'])}')),
                                    ),
                                  ),
                                  child: Text(
                                    _getStatusText(_animal?['healthStatus'] ?? _animal?['status']),
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: Color(int.parse('0xFF${_getStatusColor(_animal?['healthStatus'] ?? _animal?['status'])}')),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 24),

                          // Informações em grid
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: _buildInfoCard(
                                  title: 'Informações Gerais',
                                  icon: Icons.info_outline,
                                  children: [
                                    _buildInfoRow('Espécie', _animal?['species'] ?? '-'),
                                    _buildInfoRow('Raça', _animal?['breed'] ?? '-'),
                                    _buildInfoRow('Sexo', _animal?['gender'] ?? '-'),
                                    _buildInfoRow('Cor', _animal?['color'] ?? '-'),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 20),
                              Expanded(
                                child: _buildInfoCard(
                                  title: 'Características Físicas',
                                  icon: Icons.fitness_center,
                                  children: [
                                    _buildInfoRow('Peso', _animal?['weight'] != null ? '${_animal?['weight']} kg' : '-'),
                                    _buildInfoRow('Peso ao nascer', _animal?['birthWeight'] != null ? '${_animal?['birthWeight']} kg' : '-'),
                                    _buildInfoRow('Temperatura', _animal?['temperature'] != null ? '${_animal?['temperature']} °C' : '-'),
                                    _buildInfoRow('Produção', _animal?['production'] != null ? '${_animal?['production']} L/dia' : '-'),
                                  ],
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 20),

                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: _buildInfoCard(
                                  title: 'Genealogia',
                                  icon: Icons.family_restroom,
                                  children: [
                                    _buildInfoRow('Mãe', _animal?['mother'] ?? '-'),
                                    _buildInfoRow('Pai', _animal?['father'] ?? '-'),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 20),
                              Expanded(
                                child: _buildInfoCard(
                                  title: 'Datas',
                                  icon: Icons.calendar_today,
                                  children: [
                                    _buildInfoRow('Nascimento', _formatDate(_animal?['birthDate'])),
                                    _buildInfoRow('Aquisição', _formatDate(_animal?['acquisitionDate'])),
                                  ],
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 20),

                          // Localização
                          _buildInfoCard(
                            title: 'Localização',
                            icon: Icons.location_on,
                            children: [
                              _buildInfoRow('Fazenda', _animal?['farm'] ?? '-'),
                              _buildInfoRow('Lote', _animal?['lot'] ?? '-'),
                            ],
                          ),

                          const SizedBox(height: 20),

                          // Observações
                          if (_animal?['notes'] != null && _animal!['notes'].toString().isNotEmpty)
                            _buildInfoCard(
                              title: 'Observações',
                              icon: Icons.note_outlined,
                              children: [
                                Padding(
                                  padding: const EdgeInsets.all(12),
                                  child: Text(
                                    _animal?['notes'] ?? '',
                                    style: TextStyle(
                                      fontSize: 14,
                                      color: isDark ? Colors.grey[300] : Colors.grey[700],
                                    ),
                                  ),
                                ),
                              ],
                            ),

                          const SizedBox(height: 24),

                          // Botões de ação
                          Row(
                            children: [
                              Expanded(
                                child: OutlinedButton.icon(
                                  onPressed: () => Navigator.pop(context),
                                  icon: const Icon(Icons.arrow_back),
                                  label: const Text('Voltar'),
                                  style: OutlinedButton.styleFrom(
                                    padding: const EdgeInsets.symmetric(vertical: 12),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: ElevatedButton.icon(
                                  onPressed: () {
                                    // Navegar para edição
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) => WebAnimalFormPage(
                                          token: widget.token,
                                          animalId: widget.animalId,
                                          existingAnimal: _animal,
                                        ),
                                      ),
                                    );
                                  },
                                  icon: const Icon(Icons.edit),
                                  label: const Text('Editar'),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: AppTheme.primaryGreen,
                                    padding: const EdgeInsets.symmetric(vertical: 12),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
    );
  }

  Widget _buildInfoCard({
    required String title,
    required IconData icon,
    required List<Widget> children,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Icon(icon, size: 20, color: AppTheme.primaryGreen),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          ...children,
          const SizedBox(height: 8),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              label,
              style: TextStyle(
                fontSize: 13,
                color: isDark ? Colors.grey[400] : Colors.grey[600],
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: isDark ? Colors.white : Colors.black87,
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _formatDate(dynamic date) {
    if (date == null) return 'Não informado';
    try {
      final parsedDate = DateTime.parse(date.toString());
      return '${parsedDate.day.toString().padLeft(2, '0')}/${parsedDate.month.toString().padLeft(2, '0')}/${parsedDate.year}';
    } catch (e) {
      return date.toString();
    }
  }
}