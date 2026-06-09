// features/home/pages/home_page.dart
import 'package:agro_diagnostico/core/api_client.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../../core/dialogs.dart';
import '../../../core/theme_provider.dart';
import '../../../core/config/theme.dart';
import '../models/dashboard_data.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key, required this.token});

  final String token;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late ApiClient _apiClient; // ← Removeu o comentário
  DashboardData? _dashboardData;
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _apiClient = ApiClient();
    _loadDashboardData();
  }

  Future<void> _loadDashboardData() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final responses = await Future.wait([
        _apiClient.getJson('/animals', token: widget.token),
        _apiClient.getJson('/health-records', token: widget.token),
      ]);

      final animalsResponse = responses[0];
      final recordsResponse = responses[1];

      final animals = (animalsResponse['data'] as List<dynamic>? ?? const [])
          .whereType<Map<String, dynamic>>()
          .toList();
      final records = (recordsResponse['data'] as List<dynamic>? ?? const [])
          .whereType<Map<String, dynamic>>()
          .toList();

      final alertRecords = records.where((record) {
        final type = (record['type'] ?? '').toString().toLowerCase();
        final description = (record['description'] ?? '').toString().toLowerCase();
        return type.contains('doença') ||
            type.contains('doenca') ||
            type.contains('praga') ||
            description.contains('alert') ||
            description.contains('risco') ||
            description.contains('sintom');
      }).toList()
        ..sort((a, b) {
          final aDate = DateTime.tryParse((a['date'] ?? '').toString()) ?? DateTime.fromMillisecondsSinceEpoch(0);
          final bDate = DateTime.tryParse((b['date'] ?? '').toString()) ?? DateTime.fromMillisecondsSinceEpoch(0);
          return bDate.compareTo(aDate);
        });

      final recordsToShow = (alertRecords.isNotEmpty ? alertRecords : records).take(2).toList();

      final activeTreatments = records.where((record) {
        final type = (record['type'] ?? '').toString().toLowerCase();
        final description = (record['description'] ?? '').toString().toLowerCase();
        return type.contains('trat') || description.contains('trat');
      }).length;

      final pendingVaccines = records.where((record) {
        final type = (record['type'] ?? '').toString().toLowerCase();
        return type.contains('vac');
      }).length;

      final alerts = alertRecords.length;

      setState(() {
        _dashboardData = DashboardData(
          totalAnimals: animals.length,
          activeTreatments: activeTreatments,
          pendingVaccines: pendingVaccines,
          alerts: alerts,
          recentOccurrences: recordsToShow.map((record) {
            final type = (record['type'] ?? 'alerta').toString();
            final description = (record['description'] ?? 'Ocorrência registrada').toString();
            final statusText = description.toLowerCase().contains('trat')
                ? 'Em tratamento'
                : 'Registrado';
            final statusColor = statusText == 'Em tratamento'
                ? AppTheme.warningOrange
                : AppTheme.primaryGreen;
            final icon = type.toLowerCase().contains('vac')
                ? Icons.vaccines
                : (type.toLowerCase().contains('doença') || type.toLowerCase().contains('doenca'))
                    ? Icons.sick
                    : Icons.health_and_safety;
            final iconColor = icon == Icons.sick
                ? AppTheme.errorRed
                : (icon == Icons.vaccines ? AppTheme.secondaryBlue : AppTheme.warningOrange);

            return Occurrence(
              id: record['id']?.toString() ?? '',
              title: '${type[0].toUpperCase()}${type.substring(1)} - ${(record['animalName'] ?? record['animalIdentifier'] ?? 'Animal').toString()}',
              subtitle: _compactDescription(description),
              status: statusText,
              date: _formatDate(record['date']),
              veterinarian: 'Sistema',
              type: type,
              animalId: record['animalId']?.toString(),
              icon: icon,
              iconColor: iconColor,
              statusColor: statusColor,
            );
          }).toList(),
        );
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _errorMessage = 'Não foi possível carregar os dados da home.';
        _isLoading = false;
      });
      if (mounted) {
        await showErrorDialog(
          context,
          'Não foi possível carregar os alertas agora. Tente novamente.',
        );
      }
    }
  }

  String _formatDate(dynamic dateValue) {
    if (dateValue == null) return DateTime.now().toString().split(' ')[0];
    try {
      final date = DateTime.parse(dateValue.toString());
      return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
    } catch (e) {
      return 'Data não informada';
    }
  }

  String _compactDescription(String raw) {
    final oneLine = raw.replaceAll('\n', ' ').replaceAll(RegExp(r'\s+'), ' ').trim();
    if (oneLine.isEmpty) return 'Alerta de saúde registrado';
    return oneLine.length > 60 ? '${oneLine.substring(0, 60)}...' : oneLine;
  }

  Future<void> _refreshData() async {
    await _loadDashboardData();
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);

    return Scaffold(
      body: RefreshIndicator(
        onRefresh: _refreshData,
        child: Column(
          children: [
            // Header
            Container(
              padding: const EdgeInsets.fromLTRB(16, 50, 16, 16),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0xFF10b981), Color(0xFF34d399)],
                ),
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(24),
                  bottomRight: Radius.circular(24),
                ),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.home,
                      color: Colors.white,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'AgroTech',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          'Sua fazenda inteligente',
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: Icon(
                      themeProvider.themeMode == ThemeMode.dark
                          ? Icons.light_mode
                          : Icons.dark_mode,
                      color: Colors.white,
                    ),
                    onPressed: () => themeProvider.toggleTheme(),
                  ),
                  IconButton(
                    icon: const Icon(Icons.settings, color: Colors.white),
                    onPressed: () {
                      context.push('/settings');
                    },
                  )
                ],
              ),
            ),

            // Conteúdo principal
            Expanded(
              child: _buildContent(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContent() {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    if (_errorMessage != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 64, color: Colors.red),
            const SizedBox(height: 16),
            Text(
              'Erro ao carregar dados',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.grey[700],
              ),
            ),
            const SizedBox(height: 8),
            Text(_errorMessage!, style: TextStyle(color: Colors.grey[600]), textAlign: TextAlign.center),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: _loadDashboardData,
              icon: const Icon(Icons.refresh),
              label: const Text('Tentar novamente'),
            ),
          ],
        ),
      );
    }

    if (_dashboardData == null) {
      return const Center(
        child: Text('Nenhum dado disponível'),
      );
    }

    return DashboardPage(
      dashboardData: _dashboardData!,
      token: widget.token,
      onRefresh: _refreshData,
    );
  }
}

class DashboardPage extends StatelessWidget {
  const DashboardPage({
    super.key,
    required this.dashboardData,
    required this.token,
    required this.onRefresh,
  });

  final DashboardData dashboardData;
  final String token;
  final VoidCallback onRefresh;
  static final RegExp _mongoObjectIdRegex = RegExp(r'^[a-fA-F0-9]{24}$');

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Visão Geral
          Container(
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
                const Row(
                  children: [
                    Icon(Icons.agriculture, size: 20, color: AppTheme.primaryGreen),
                    SizedBox(width: 8),
                    Text(
                      '📊 Visão Geral da Fazenda',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildStatItem(
                      'Total Animais',
                      dashboardData.totalAnimals.toString(),
                      AppTheme.primaryGreen,
                    ),
                    _buildStatItem(
                      'Em Tratamento',
                      dashboardData.activeTreatments.toString(),
                      AppTheme.warningOrange,
                    ),
                    _buildStatItem(
                      'Vacinas Pendentes',
                      dashboardData.pendingVaccines.toString(),
                      AppTheme.secondaryBlue,
                    ),
                    _buildStatItem(
                      'Alertas',
                      dashboardData.alerts.toString(),
                      AppTheme.errorRed,
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          // Últimas Ocorrências
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                '📋 Últimos Alertas',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              if (dashboardData.recentOccurrences.isNotEmpty)
                TextButton(
                  onPressed: () {
                    context.push('/health/history');
                  },
                  child: const Text('Ver todos'),
                ),
            ],
          ),
          const SizedBox(height: 12),
          
          // Lista de animais
          if (dashboardData.recentOccurrences.isEmpty)
            Container(
              padding: const EdgeInsets.all(32),
              decoration: BoxDecoration(
                color: isDark ? Colors.grey[800] : Colors.grey[100],
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Center(child: Text('Nenhum alerta recente')),
            )
          else
            ...dashboardData.recentOccurrences.map(
              (occurrence) => _buildOccurrenceCard(
                context,
                occurrence: occurrence,
              ),
            ),
          
          const SizedBox(height: 24),

          // Ações Rápidas
          const Text(
            '⚡ Ações Rápidas',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          
          // Grid de ações rápidas
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 2,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 1.2,
            children: [
              _buildQuickAction(
                context,
                'Novo Animal',
                Icons.pets,
                () => context.push('/animals/new'),
              ),
              _buildQuickAction(
                context,
                'Registrar Doença',
                Icons.sick,
                () => context.push('/health/form?type=disease'),
              ),
              _buildQuickAction(
                context,
                'Vacinação',
                Icons.vaccines,
                () => context.push('/health/form?type=vaccination'),
              ),
              _buildQuickAction(
                context,
                'Diagnóstico IA',
                Icons.chat,
                () => context.push('/chat'),
              ),
            ],
          ),
          
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  Widget _buildStatItem(String label, String value, Color color) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            color: Colors.grey,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildOccurrenceCard(
    BuildContext context, {
    required Occurrence occurrence, // ← Tipagem correta
  }) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: () {
          if (occurrence.animalId != null &&
              _mongoObjectIdRegex.hasMatch(occurrence.animalId!)) {
            context.push('/animals/${occurrence.animalId}');
          } else {
            showErrorDialog(
              context,
              'Este alerta não possui um animal válido vinculado.',
            );
          }
        },
        borderRadius: BorderRadius.circular(16),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            color: isDark ? AppTheme.darkCardBackground : Colors.white,
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: occurrence.iconColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(occurrence.icon, color: occurrence.iconColor, size: 20),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            occurrence.title,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Text(
                            occurrence.subtitle,
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey[600],
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: occurrence.statusColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        occurrence.status,
                        style: TextStyle(
                          color: occurrence.statusColor,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Icon(Icons.calendar_today, size: 12, color: Colors.grey[400]),
                    const SizedBox(width: 4),
                    Text(
                      occurrence.date,
                      style: TextStyle(fontSize: 11, color: Colors.grey[600]),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildQuickAction(
    BuildContext context,
    String label,
    IconData icon,
    VoidCallback onTap,
  ) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        decoration: BoxDecoration(
          color: isDark ? AppTheme.darkCardBackground : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: AppTheme.primaryGreen.withOpacity(0.2),
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppTheme.primaryGreen.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                icon,
                color: AppTheme.primaryGreen,
                size: 28,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: isDark ? Colors.white : AppTheme.lightTextPrimary,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}