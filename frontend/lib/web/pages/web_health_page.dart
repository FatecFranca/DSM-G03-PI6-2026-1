// lib/web/pages/web_health_page.dart
import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../../core/api_client.dart';
import '../../../core/config/theme.dart';
import '../services/web_health_service.dart';

class WebHealthPage extends StatefulWidget {
  const WebHealthPage({super.key, required this.token});

  final String token;

  @override
  State<WebHealthPage> createState() => _WebHealthPageState();
}

class _WebHealthPageState extends State<WebHealthPage> {
  late final WebHealthService _healthService;
  Map<String, dynamic> _healthStats = {};
  List<Map<String, dynamic>> _recentRecords = [];
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _healthService = WebHealthService(ApiClient());
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final stats = await _healthService.getHealthStats(widget.token);
      setState(() {
        _healthStats = stats;
        _recentRecords = (stats['records'] as List<Map<String, dynamic>>?)?.take(10).toList() ?? [];
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _errorMessage = e.toString();
        _isLoading = false;
      });
    }
  }

  String _getStatusText(String status) {
    final s = status.toLowerCase();
    if (s == 'active') return 'Ativo';
    if (s == 'completed') return 'Concluído';
    if (s == 'cancelled') return 'Cancelado';
    if (s == 'treatment') return 'Em tratamento';
    if (s == 'recovered') return 'Recuperado';
    return status;
  }

  Color _getStatusColor(String status) {
    final s = status.toLowerCase();
    if (s == 'active' || s == 'treatment') return const Color(0xFFf59e0b);
    if (s == 'completed' || s == 'recovered') return const Color(0xFF10b981);
    if (s == 'cancelled') return const Color(0xFFef4444);
    return Colors.grey;
  }

  String _formatDate(dynamic date) {
    if (date == null) return 'Data não informada';
    try {
      final parsedDate = DateTime.parse(date.toString());
      return '${parsedDate.day.toString().padLeft(2, '0')}/${parsedDate.month.toString().padLeft(2, '0')}/${parsedDate.year}';
    } catch (e) {
      return date.toString();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_errorMessage != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 64, color: Colors.red),
            const SizedBox(height: 16),
            Text('Erro: $_errorMessage'),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _loadData,
              child: const Text('Tentar novamente'),
            ),
          ],
        ),
      );
    }

    final byType = _healthStats['byType'] as Map<String, int>? ?? {};
    final byStatus = _healthStats['byStatus'] as Map<String, int>? ?? {};

    return RefreshIndicator(
      onRefresh: _loadData,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Monitoramento de Saúde',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Total de registros: ${_healthStats['total'] ?? 0}',
              style: TextStyle(
                fontSize: 14,
                color: isDark ? Colors.grey[400] : Colors.grey[600],
              ),
            ),
            const SizedBox(height: 24),

            // Stats Cards
            Row(
              children: [
                Expanded(child: _buildStatCard('Total Registros', _healthStats['total']?.toString() ?? '0', Icons.medical_information, const Color(0xFF3b82f6), isDark)),
                const SizedBox(width: 16),
                Expanded(child: _buildStatCard('Doenças', (byType['disease'] ?? 0).toString(), Icons.sick, const Color(0xFFef4444), isDark)),
                const SizedBox(width: 16),
                Expanded(child: _buildStatCard('Tratamentos', (byType['treatment'] ?? 0).toString(), Icons.medical_services, const Color(0xFFf59e0b), isDark)),
                const SizedBox(width: 16),
                Expanded(child: _buildStatCard('Vacinas', (byType['vaccination'] ?? 0).toString(), Icons.vaccines, const Color(0xFF10b981), isDark)),
              ],
            ),

            const SizedBox(height: 24),

            // Charts Row
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: _buildTypeChart(byType, isDark),
                ),
                const SizedBox(width: 24),
                Expanded(
                  child: _buildStatusChart(byStatus, isDark),
                ),
              ],
            ),

            const SizedBox(height: 24),

            // Recent Records Table
            _buildRecentRecordsTable(isDark),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color, bool isDark) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 24),
          ),
          const SizedBox(width: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                value,
                style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                title,
                style: TextStyle(
                  fontSize: 13,
                  color: isDark ? Colors.grey[400] : Colors.grey[600],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTypeChart(Map<String, int> data, bool isDark) {
    final colors = [const Color(0xFFef4444), const Color(0xFFf59e0b), const Color(0xFF10b981), const Color(0xFF3b82f6)];
    final entries = data.entries.toList();
    final total = entries.fold(0, (sum, e) => sum + e.value);
    
    if (entries.isEmpty) {
      return Container(
        height: 300,
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF1E293B) : Colors.white,
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Center(child: Text('Nenhum dado disponível')),
      );
    }

    return Container(
      height: 350,
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Distribuição por Tipo',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: PieChart(
              PieChartData(
                sections: entries.asMap().entries.map((entry) {
                  final index = entry.key;
                  final item = entry.value;
                  final percent = total > 0 ? (item.value / total * 100).toStringAsFixed(1) : '0';
                  return PieChartSectionData(
                    value: item.value.toDouble(),
                    title: percent,
                    color: colors[index % colors.length],
                    radius: 80,
                    titleStyle: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  );
                }).toList(),
                sectionsSpace: 2,
                centerSpaceRadius: 40,
              ),
            ),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 12,
            runSpacing: 8,
            children: entries.asMap().entries.map((entry) {
              final index = entry.key;
              final item = entry.value;
              return Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 12,
                    height: 12,
                    decoration: BoxDecoration(
                      color: colors[index % colors.length],
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    '${item.key}: ${item.value}',
                    style: TextStyle(
                      fontSize: 11,
                      color: isDark ? Colors.grey[400] : Colors.grey[600],
                    ),
                  ),
                ],
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusChart(Map<String, int> data, bool isDark) {
    final colors = [const Color(0xFFf59e0b), const Color(0xFF10b981), const Color(0xFFef4444), const Color(0xFF3b82f6)];
    final entries = data.entries.toList();
    final total = entries.fold(0, (sum, e) => sum + e.value);
    
    if (entries.isEmpty) {
      return Container(
        height: 300,
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF1E293B) : Colors.white,
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Center(child: Text('Nenhum dado disponível')),
      );
    }

    return Container(
      height: 350,
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Status dos Registros',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: PieChart(
              PieChartData(
                sections: entries.asMap().entries.map((entry) {
                  final index = entry.key;
                  final item = entry.value;
                  final percent = total > 0 ? (item.value / total * 100).toStringAsFixed(1) : '0';
                  return PieChartSectionData(
                    value: item.value.toDouble(),
                    title: percent,
                    color: colors[index % colors.length],
                    radius: 80,
                    titleStyle: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  );
                }).toList(),
                sectionsSpace: 2,
                centerSpaceRadius: 40,
              ),
            ),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 12,
            runSpacing: 8,
            children: entries.asMap().entries.map((entry) {
              final index = entry.key;
              final item = entry.value;
              return Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 12,
                    height: 12,
                    decoration: BoxDecoration(
                      color: colors[index % colors.length],
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    '${_getStatusText(item.key)}: ${item.value}',
                    style: TextStyle(
                      fontSize: 11,
                      color: isDark ? Colors.grey[400] : Colors.grey[600],
                    ),
                  ),
                ],
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildRecentRecordsTable(bool isDark) {
    return Container(
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.all(20),
            child: Text(
              'Registros Recentes',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const Divider(height: 1),
          if (_recentRecords.isEmpty)
            const Padding(
              padding: EdgeInsets.all(40),
              child: Center(child: Text('Nenhum registro encontrado')),
            )
          else
            SizedBox(
              width: double.infinity,
              child: DataTable(
                columnSpacing: 20,
                headingRowColor: MaterialStatePropertyAll(
                  isDark ? Colors.grey[800] : Colors.grey[50],
                ),
                columns: const [
                  DataColumn(label: Text('Tipo')),
                  DataColumn(label: Text('Descrição')),
                  DataColumn(label: Text('Data')),
                  DataColumn(label: Text('Status')),
                ],
                rows: _recentRecords.map((record) {
                  final statusText = _getStatusText(record['status']?.toString() ?? '');
                  final statusColor = _getStatusColor(record['status']?.toString() ?? '');
                  final type = record['type']?.toString() ?? 'Desconhecido';
                  final description = record['description']?.toString() ?? '-';
                  
                  return DataRow(
                    cells: [
                      DataCell(
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: const Color(0xFF3b82f6).withOpacity(0.1),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            type,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF3b82f6),
                            ),
                          ),
                        ),
                      ),
                      DataCell(Text(description, maxLines: 2, overflow: TextOverflow.ellipsis)),
                      DataCell(Text(_formatDate(record['date'] ?? record['createdAt']))),
                      DataCell(
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: statusColor.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            statusText,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: statusColor,
                            ),
                          ),
                        ),
                      ),
                    ],
                  );
                }).toList(),
              ),
            ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}