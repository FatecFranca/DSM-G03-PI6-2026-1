// lib/features/animals/presentation/pages/animal_detail_page.dart
import 'package:agro_diagnostico/shared/widgets/ag_dialog.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/api_client.dart';
import '../../../../core/dialogs.dart';
import '../../../../core/config/theme.dart';
import '../widgets/animal_header.dart';
import 'animal_service.dart';

class AnimalDetailPage extends StatefulWidget {
  const AnimalDetailPage({
    super.key,
    required this.token,
    required this.animalId,
  });

  final String token;
  final String animalId;

  @override
  State<AnimalDetailPage> createState() => _AnimalDetailPageState();
}

class _AnimalDetailPageState extends State<AnimalDetailPage> {
  late final AnimalService _service;
  Map<String, dynamic>? _animal;
  bool _loading = true;
  String? _error;
  
  get _currentNotes => _animal?['notes'] as List<dynamic>? ?? [];

  @override
  void initState() {
    super.initState();
    _service = AnimalService(ApiClient());
    _loadAnimal();
  }
  Future<void> _reloadAnimal() async {
    await _loadAnimal();
   if (mounted) setState(() {});
}
  Future<void> _loadAnimal() async {
  setState(() {
    _loading = true;
    _error = null;
  });

  try {
    final animal = await _service.getAnimal(widget.token, widget.animalId);
    print('Animal carregado: $animal'); // Debug
    setState(() => _animal = animal);
  } catch (e) {
    print('Erro detalhado: $e');
    setState(() => _error = e.toString());
    if (mounted) {
      await showErrorDialog(context, 'Erro ao carregar animal: $e');
    }
  } finally {
    if (mounted) {
      setState(() => _loading = false);
    }
  }
}

  String _formatDate(dynamic value) {
    if (value == null) return '-';
    try {
      final dt = DateTime.parse(value.toString());
      return '${dt.day.toString().padLeft(2, '0')}/${dt.month.toString().padLeft(2, '0')}/${dt.year}';
    } catch (_) {
      return value.toString();
    }
  }

  Color _getStatusColor(String status) {
    final normalized = status.trim().toLowerCase();
    switch (normalized) {
      case 'healthy':
      case 'saudável':
        return AppTheme.primaryGreen;
      case 'sick':
      case 'doente':
        return AppTheme.errorRed;
      case 'treatment':
      case 'em tratamento':
        return AppTheme.warningOrange;
      case 'observation':
      case 'em observação':
        return AppTheme.secondaryBlue;
      case 'recuperado':
        return Colors.teal;
      default:
        return Colors.grey;
    }
  }

  String _getStatusText(String status) {
    final normalized = status.trim().toLowerCase();
    switch (normalized) {
      case 'healthy':
      case 'saudável':
        return 'Saudável';
      case 'sick':
      case 'doente':
        return 'Doente';
      case 'treatment':
      case 'em tratamento':
        return 'Em Tratamento';
      case 'observation':
      case 'em observação':
        return 'Em Observação';
      case 'recuperado':
        return 'Recuperado';
      default:
        return status;
    }
  }

  String _resolveStatus() {
    final value = _animal?['healthStatus'] ?? _animal?['status'];
    return value?.toString() ?? 'saudável';
  }

  String _getAnimalEmoji(String species) {
  if (species.isEmpty) return '🐾';
  
  final normalized = species.trim().toLowerCase();
  
  if (normalized.contains('bov') || normalized == 'bovino') return '🐄';
  if (normalized.contains('suí') || normalized == 'suino') return '🐷';
  if (normalized.contains('equ') || normalized == 'equino' || normalized == 'horse') return '🐴';
  if (normalized.contains('ovin') || normalized == 'ovino') return '🐑';
  if (normalized.contains('capr') || normalized == 'caprino') return '🐐';
  if (normalized.contains('av') || normalized == 'ave') return '🐔';
  
  // Fallback por raça comum
  if (normalized.contains('nelore') || normalized.contains('holand')) return '🐄';
  if (normalized.contains('mangalarga') || normalized.contains('quart')) return '🐴';
  if (normalized.contains('hampsh') || normalized.contains('landrace')) return '🐷';
  
  return '🐾';
}

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              '$label:',
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: Colors.grey,
              ),
            ),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              '$label:',
              style: const TextStyle(
                fontWeight: FontWeight.w500,
                color: Colors.grey,
              ),
            ),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }

  Widget _buildDetailCard({
    required String title,
    required IconData icon,
    required List<Widget> children,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      decoration: BoxDecoration(
        color: isDark ? Colors.grey[800] : Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 20, color: AppTheme.primaryGreen),
              const SizedBox(width: 8),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ...children,
        ],
      ),
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 24),
            const SizedBox(height: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: color,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  void _adicionarObservacao() {
  final observacaoController = TextEditingController();

  showDialog(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('Adicionar Observação'),
      content: TextField(
        controller: observacaoController,
        decoration: const InputDecoration(
          hintText: 'Digite sua observação...',
          border: OutlineInputBorder(),
        ),
        maxLines: 3,
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancelar'),
        ),
        ElevatedButton(
          onPressed: () async {
            final observacao = observacaoController.text.trim();
            
            if (observacao.isEmpty) {
              AgDialog.showError(context, message: "Por favor, digite uma observação");
              return;
            }
            
            try {
              // Opção 1: Se o backend suporta append (adicionar à lista existente)
              await _service.updateAnimal(widget.token, widget.animalId, {
                'notes': [..._currentNotes, observacao] // precisa ter as notas atuais
              });
              
              Navigator.pop(context); // Fecha o dialog de observação
              
              // Mostra mensagem de sucesso
             if (context.mounted) {
              AgDialog.showSuccess(context, message: 'Observação adicionada!');
              await _reloadAnimal();
              if (mounted) {
                context.pop(true); // ✅ Retorna true indicando que houve alteração
              }
            }
              
              _loadAnimal(); // Recarrega a tela para mostrar a alteração
              
            } catch (e) {
              if (context.mounted) {
                AgDialog.showError(context, message: "Erro ao salvar observação: $e");
              }
            }
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: AppTheme.primaryGreen,
          ),
          child: const Text('Salvar'),
        ),
      ],
    ),
  );
}

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: Column(
        children: [
          AnimalHeader(
            title: _animal?['name'] ?? 'Detalhes',
            subtitle: _animal?['species'] ?? 'Animal',
            icon: Icons.pets,
            onBackPressed: () => context.pop(),
          ),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : _error != null
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.error_outline,
                                size: 64, color: theme.colorScheme.error),
                            const SizedBox(height: 16),
                            const Text('Não foi possível carregar este animal.'),
                            const SizedBox(height: 16),
                            ElevatedButton(
                              onPressed: _loadAnimal,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppTheme.primaryGreen,
                              ),
                              child: const Text('Tentar novamente'),
                            ),
                          ],
                        ),
                      )
                    : _animal == null
                        ? const Center(child: Text('Animal não encontrado'))
                        : SingleChildScrollView(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              children: [
                                // Card de status de saúde
                                Container(
                                  decoration: BoxDecoration(
                                    color: isDark
                                        ? Colors.grey[800]
                                        : Colors.white,
                                    borderRadius: BorderRadius.circular(16),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withOpacity(0.05),
                                        blurRadius: 10,
                                        offset: const Offset(0, 2),
                                      ),
                                    ],
                                  ),
                                  padding: const EdgeInsets.all(20),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Text(
                                            _getAnimalEmoji(
                                                _animal!['species'] ?? ''),
                                            style:
                                                const TextStyle(fontSize: 32),
                                          ),
                                          const SizedBox(width: 12),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  _animal!['name'] ??
                                                      'Sem nome',
                                                  style: const TextStyle(
                                                    fontSize: 20,
                                                    fontWeight: FontWeight.bold,
                                                  ),
                                                ),
                                                Text(
                                                  _animal!['breed'] ??
                                                      'Raça não informada',
                                                  style: TextStyle(
                                                    fontSize: 14,
                                                    color: Colors.grey[600],
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 16),
                                      Builder(
                                        builder: (_) {
                                          final resolvedStatus = _resolveStatus();
                                          return Container(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 12, vertical: 8),
                                        decoration: BoxDecoration(
                                          color: _getStatusColor(
                                                  resolvedStatus)
                                              .withOpacity(0.1),
                                          borderRadius:
                                              BorderRadius.circular(20),
                                          border: Border.all(
                                            color: _getStatusColor(
                                                    resolvedStatus)
                                                .withOpacity(0.3),
                                          ),
                                        ),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Icon(
                                              Icons.circle,
                                              color: _getStatusColor(
                                                  resolvedStatus),
                                              size: 12,
                                            ),
                                            const SizedBox(width: 8),
                                            Text(
                                              _getStatusText(
                                                  resolvedStatus),
                                              style: TextStyle(
                                                color: _getStatusColor(
                                                    resolvedStatus),
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                          ],
                                        ),
                                      );
                                        },
                                      ),
                                      const SizedBox(height: 12),
                                      Text(
                                        'Última consulta: ${_formatDate(_animal!['lastCheckup'])}',
                                        style:
                                            TextStyle(color: Colors.grey[600]),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 16),

                                // Card de informações básicas
                                Container(
                                  decoration: BoxDecoration(
                                    color: isDark
                                        ? Colors.grey[800]
                                        : Colors.white,
                                    borderRadius: BorderRadius.circular(16),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withOpacity(0.05),
                                        blurRadius: 10,
                                        offset: const Offset(0, 2),
                                      ),
                                    ],
                                  ),
                                  padding: const EdgeInsets.all(20),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      const Text(
                                        'Informações Básicas',
                                        style: TextStyle(
                                          fontSize: 18,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      const SizedBox(height: 16),
                                      _buildInfoRow('Identificador',
                                          _animal!['identifier'] ?? '-'),
                                      _buildInfoRow(
                                          'Nome', _animal!['name'] ?? '-'),
                                      _buildInfoRow('Espécie',
                                          _animal!['species'] ?? '-'),
                                      _buildInfoRow(
                                          'Raça', _animal!['breed'] ?? '-'),
                                      _buildInfoRow(
                                          'Fazenda', _animal!['farm'] ?? '-'),
                                      _buildInfoRow('Nascimento',
                                          _formatDate(_animal!['birthDate'])),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 16),

                                // Características Físicas
                                _buildDetailCard(
                                  title: '📏 Características Físicas',
                                  icon: Icons.straighten,
                                  children: [
                                    _buildDetailRow(
                                        'Peso',
                                        _animal!['weight'] != null
                                            ? '${_animal!['weight']} kg'
                                            : 'Não informado'),
                                    _buildDetailRow(
                                        'Peso ao nascer',
                                        _animal!['birthWeight'] != null
                                            ? '${_animal!['birthWeight']} kg'
                                            : 'Não informado'),
                                    _buildDetailRow(
                                        'Temperatura',
                                        _animal!['temperature'] != null
                                            ? '${_animal!['temperature']} °C'
                                            : 'Não informado'),
                                    _buildDetailRow(
                                        'Cor',
                                        _animal!['color'] ??
                                            'Não informado'),
                                    _buildDetailRow(
                                        'Sexo',
                                        _animal!['gender'] ??
                                            'Não informado'),
                                    _buildDetailRow(
                                        'Produção',
                                        _animal!['production'] != null
                                            ? '${_animal!['production']} L/dia'
                                            : 'Não informado'),
                                  ],
                                ),
                                const SizedBox(height: 16),

                                // Genealogia
                                _buildDetailCard(
                                  title: '👨‍👩‍👧 Genealogia',
                                  icon: Icons.family_restroom,
                                  children: [
                                    _buildDetailRow(
                                        'Mãe',
                                        _animal!['mother'] ??
                                            'Não informado'),
                                    _buildDetailRow(
                                        'Pai',
                                        _animal!['father'] ??
                                            'Não informado'),
                                  ],
                                ),
                                const SizedBox(height: 16),

                                // Localização
                                _buildDetailCard(
                                  title: '📍 Localização',
                                  icon: Icons.location_on,
                                  children: [
                                    _buildDetailRow(
                                        'Fazenda',
                                        _animal!['farm'] ??
                                            'Não informado'),
                                    _buildDetailRow(
                                        'Lote',
                                        _animal!['lot'] ??
                                            'Não informado'),
                                  ],
                                ),
                                const SizedBox(height: 16),

                                // Datas Importantes
                                _buildDetailCard(
                                  title: '📅 Datas Importantes',
                                  icon: Icons.calendar_today,
                                  children: [
                                    _buildDetailRow(
                                        'Nascimento',
                                        _formatDate(
                                            _animal!['birthDate'])),
                                    _buildDetailRow(
                                        'Aquisição',
                                        _formatDate(
                                            _animal!['acquisitionDate'])),
                                    _buildDetailRow(
                                        'Última consulta',
                                        _formatDate(
                                            _animal!['lastCheckup'])),
                                  ],
                                ),
                                const SizedBox(height: 16),

                                // Status
                                _buildDetailCard(
                                  title: '📊 Status',
                                  icon: Icons.info,
                                  children: [
                                    _buildDetailRow(
                                        'Situação de compra',
                                        _animal!['purchaseStatus'] ??
                                            'Não informado'),
                                    _buildDetailRow(
                                        'Status de saúde',
                                        _getStatusText(
                                            _animal!['healthStatus'] ??
                                                _animal!['status'] ??
                                                'healthy')),
                                  ],
                                ),
                                const SizedBox(height: 16),

                                // Observações
                                if (_animal!['notes'] != null &&
                                    _animal!['notes']
                                        .toString()
                                        .isNotEmpty)
                                  _buildDetailCard(
                                    title: '📝 Observações',
                                    icon: Icons.note,
                                    children: [
                                      Text(_animal!['notes'],
                                          style: const TextStyle(
                                              fontSize: 14)),
                                    ],
                                  ),
                                const SizedBox(height: 24),

                                // Título Registros de Saúde
                                const Text(
                                  '📋 Registros de Saúde',
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 12),

                                // Botões de ação
                                Row(
                                  children: [
                                    Expanded(
                                      child: _buildActionButton(
                                        icon: Icons.sick,
                                        label: 'Doença',
                                        color: AppTheme.errorRed,
                                        onTap: () async {
                                        final result = await context.push('/health/form?type=disease', extra: widget.token);
                                        if (context.mounted && result != null) {
                                          await _reloadAnimal(); 
                                        }
                                      },
                                    ),
                                  ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: _buildActionButton(
                                        icon: Icons.medical_services,
                                        label: 'Tratamento',
                                        color: AppTheme.warningOrange,
                                          onTap: () async {
                                          final result = await context.push('/health/form?type=treatment', extra: widget.token);
                                          if (context.mounted && result != null) {
                                            await _reloadAnimal(); // ✅ Recarrega ao voltar
                                          }
                                        },
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 12),
                                Row(
                                  children: [
                                    Expanded(
                                      child: _buildActionButton(
                                        icon: Icons.vaccines,
                                        label: 'Vacina',
                                        color: AppTheme.secondaryBlue,
                                        onTap: () async {
                                          final result = await context.push('/health/form?type=vaccination', extra: widget.token);
                                          if (context.mounted && result != null) {
                                            await _reloadAnimal(); // ✅ Recarrega ao voltar
                                          }
                                        },
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: _buildActionButton(
                                        icon: Icons.note_add,
                                        label: 'Observação',
                                        color: Colors.purple,
                                        onTap: () => _adicionarObservacao(),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 32),
                              ],
                            ),
                          ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final result = await context.push('/animals/edit/${widget.animalId}', extra: widget.token);
          if (result == true && mounted) {
            await _reloadAnimal();
            context.pop(true); // ✅ Indica que algo mudou
          }
        },
        backgroundColor: AppTheme.primaryGreen,
        child: const Icon(Icons.edit),
      ),

    );
  }
}