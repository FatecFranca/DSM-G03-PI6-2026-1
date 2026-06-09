// lib/web/pages/web_analytics_page.dart
import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../../core/api_client.dart';
import '../../../core/config/theme.dart';
import '../services/web_analytics_service.dart';

class WebAnalyticsPage extends StatefulWidget {
  const WebAnalyticsPage({super.key, required this.token, required this.onRefresh});

  final String token;
  final VoidCallback onRefresh;

  @override
  State<WebAnalyticsPage> createState() => _WebAnalyticsPageState();
}

class _WebAnalyticsPageState extends State<WebAnalyticsPage> {
  late final WebAnalyticsService _analyticsService;
  Map<String, dynamic> _dashboardData = {};
  List<Map<String, dynamic>> _speciesMetrics = [];
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _analyticsService = WebAnalyticsService(ApiClient());
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final data = await _analyticsService.getDashboardStats(widget.token);
      final animals = data['animals'] as List<Map<String, dynamic>>? ?? [];
      
      // Calcular métricas por espécie com dados reais
      final Map<String, Map<String, dynamic>> speciesMap = {};
      
      for (var animal in animals) {
        final species = animal['species']?.toString() ?? 'Outros';
        final status = (animal['healthStatus'] ?? animal['status'] ?? 'healthy').toString().toLowerCase();
        
        if (!speciesMap.containsKey(species)) {
          speciesMap[species] = {
            'total': 0,
            'doentes': 0,
            'emTratamento': 0,
            'recuperados': 0,
          };
        }
        
        speciesMap[species]!['total'] = speciesMap[species]!['total'] + 1;
        
        if (status == 'sick') {
          speciesMap[species]!['doentes'] = speciesMap[species]!['doentes'] + 1;
        } else if (status == 'treatment') {
          speciesMap[species]!['emTratamento'] = speciesMap[species]!['emTratamento'] + 1;
        } else if (status == 'recovered') {
          speciesMap[species]!['recuperados'] = speciesMap[species]!['recuperados'] + 1;
        }
      }
      
      _speciesMetrics = speciesMap.entries.map((entry) {
        final data = entry.value;
        final total = data['total'] as int;
        final saudaveis = total - (data['doentes'] as int) - (data['emTratamento'] as int);
        final taxa = total > 0 ? (saudaveis / total * 100).toStringAsFixed(1) : '0';
        
        return {
          'species': entry.key,
          'total': total,
          'doentes': data['doentes'],
          'emTratamento': data['emTratamento'],
          'recuperados': data['recuperados'],
          'taxa': '$taxa%',
        };
      }).toList();
      
      setState(() {
        _dashboardData = data;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _errorMessage = e.toString();
        _isLoading = false;
      });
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

    return RefreshIndicator(
      onRefresh: _loadData,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Análises e Relatórios',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Métricas e indicadores do seu rebanho',
              style: TextStyle(
                fontSize: 14,
                color: isDark ? Colors.grey[400] : Colors.grey[600],
              ),
            ),
            const SizedBox(height: 24),

            // KPI Cards com dados reais
            Row(
              children: [
                Expanded(child: _buildKPICard('Total de Animais', _dashboardData['totalAnimals']?.toString() ?? '0', Icons.pets, const Color(0xFF10b981), isDark)),
                const SizedBox(width: 16),
                Expanded(child: _buildKPICard('Tratamentos Ativos', _dashboardData['activeTreatments']?.toString() ?? '0', Icons.medical_services, const Color(0xFFf59e0b), isDark)),
                const SizedBox(width: 16),
                Expanded(child: _buildKPICard('Alertas', _dashboardData['alerts']?.toString() ?? '0', Icons.warning, const Color(0xFFef4444), isDark)),
                const SizedBox(width: 16),
                Expanded(child: _buildKPICard('Recuperados', _dashboardData['recovered']?.toString() ?? '0', Icons.health_and_safety, const Color(0xFF3b82f6), isDark)),
              ],
            ),

            const SizedBox(height: 24),

            // Métricas por Espécie (com dados reais)
            _buildHealthMetricsTable(isDark),
          ],
        ),
      ),
    );
  }

  Widget _buildKPICard(String title, String value, IconData icon, Color color, bool isDark) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(height: 16),
          Text(
            value,
            style: const TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: TextStyle(
              fontSize: 13,
              color: isDark ? Colors.grey[400] : Colors.grey[600],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHealthMetricsTable(bool isDark) {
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
              'Métricas de Saúde por Espécie',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const Divider(height: 1),
          if (_speciesMetrics.isEmpty)
            const Padding(
              padding: EdgeInsets.all(40),
              child: Center(child: Text('Nenhum dado disponível')),
            )
          else
            SizedBox(
              width: double.infinity,
              child: DataTable(
                columnSpacing: 30,
                headingRowColor: MaterialStatePropertyAll(
                  isDark ? Colors.grey[800] : Colors.grey[50],
                ),
                columns: const [
                  DataColumn(label: Text('Espécie')),
                  DataColumn(label: Text('Total')),
                  DataColumn(label: Text('Doentes')),
                  DataColumn(label: Text('Em Tratamento')),
                  DataColumn(label: Text('Recuperados')),
                  DataColumn(label: Text('Taxa Saudável')),
                ],
                rows: _speciesMetrics.map((metric) {
                  return DataRow(
                    cells: [
                      DataCell(Text(metric['species'] as String)),
                      DataCell(Text(metric['total'].toString())),
                      DataCell(Text(metric['doentes'].toString())),
                      DataCell(Text(metric['emTratamento'].toString())),
                      DataCell(Text(metric['recuperados'].toString())),
                      DataCell(
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.green.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            metric['taxa'] as String,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: Colors.green,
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
  }// lib/web/pages/web_analytics_page.dart (adicionar gráfico de barras mensal)
// Adicione este método no estado da página:

Widget _buildMonthlyChart(Map<String, int> monthlyData, bool isDark) {
  final months = ['Jan', 'Fev', 'Mar', 'Abr', 'Mai', 'Jun', 'Jul', 'Ago', 'Set', 'Out', 'Nov', 'Dez'];
  final values = List.filled(12, 0);
  
  monthlyData.forEach((key, value) {
    final parts = key.split('/');
    if (parts.length == 2) {
      final month = int.tryParse(parts[0]);
      if (month != null && month >= 1 && month <= 12) {
        values[month - 1] = value;
      }
    }
  });

  final maxValue = values.isEmpty ? 10 : values.reduce((a, b) => a > b ? a : b).toDouble();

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
          'Ocorrências por Mês',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 16),
        Expanded(
          child: BarChart(
            BarChartData(
              maxY: maxValue + 2,
              gridData: FlGridData(
                show: true,
               
              ),
              titlesData: FlTitlesData(
                leftTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 40,
                    getTitlesWidget: (value, _) => Text(
                      value.toInt().toString(),
                      style: TextStyle(
                        fontSize: 11,
                        color: isDark ? Colors.grey[400] : Colors.grey[600],
                      ),
                    ),
                  ),
                ),
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 30,
                    getTitlesWidget: (value, _) {
                      final index = value.toInt();
                      if (index >= 0 && index < months.length) {
                        return Text(
                          months[index],
                          style: TextStyle(
                            fontSize: 11,
                            color: isDark ? Colors.grey[400] : Colors.grey[600],
                          ),
                        );
                      }
                      return const Text('');
                    },
                  ),
                ),
                rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
              ),
              borderData: FlBorderData(show: false),
              barGroups: values.asMap().entries.map((entry) {
                return BarChartGroupData(
                  x: entry.key,
                  barRods: [
                    BarChartRodData(
                      toY: entry.value.toDouble(),
                      color: AppTheme.primaryGreen,
                      width: 25,
                      borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
                    ),
                  ],
                );
              }).toList(),
            ),
          ),
        ),
      ],
    ),
  );
}

}