// features/analytics/pages/analytics_page.dart
import 'package:agro_diagnostico/core/api_client.dart';
import 'package:agro_diagnostico/features/analytics/service/analytics_service.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';


class AnalyticsPage extends StatefulWidget {
  const AnalyticsPage({super.key, required this.token});

  final String token;

  @override
  State<AnalyticsPage> createState() => _AnalyticsPageState();
}

class _AnalyticsPageState extends State<AnalyticsPage> {
  late final AnalyticsService _analyticsService;
  bool _isLoading = true;
  String? _errorMessage;
  
  // Dados reais
  AnalyticsSummary? _summary;
  List<MonthlyOccurrence> _monthlyOccurrences = [];
  List<DiseaseDistribution> _diseaseDistribution = [];
  List<RecoveryTime> _recoveryTimes = [];
  List<SeasonalPattern> _seasonalPatterns = [];
  List<AffectedAnimal> _mostAffectedAnimals = [];
  List<PredictionAlert> _predictionAlerts = [];

  final List<Color> _chartColors = [
    const Color(0xFFef4444),
    const Color(0xFFf59e0b),
    const Color(0xFF3b82f6),
    const Color(0xFF10b981),
    const Color(0xFF8b5cf6),
    const Color(0xFFec4899),
  ];

  @override
  void initState() {
    super.initState();
    _analyticsService = AnalyticsService(ApiClient());
    _loadAnalyticsData();
  }

  Future<void> _loadAnalyticsData() async {
  setState(() {
    _isLoading = true;
    _errorMessage = null;
  });

  try {
    print('🔵 Carregando dados de analytics...');
    print('🔵 Token: ${widget.token.substring(0, 20)}...');
    
    final results = await Future.wait([
      _analyticsService.getSummary(widget.token),
      _analyticsService.getMonthlyOccurrences(widget.token),
      _analyticsService.getDiseaseDistribution(widget.token),
      _analyticsService.getRecoveryTimes(widget.token),
      _analyticsService.getSeasonalPatterns(widget.token),
      _analyticsService.getMostAffectedAnimals(widget.token),
      _analyticsService.getPredictionAlerts(widget.token),
    ]);

    print('🔵 Summary: ${results[0]}');
    print('🔵 Monthly occurrences count: ${(results[1] as List).length}');
    print('🔵 Disease distribution count: ${(results[2] as List).length}');

    setState(() {
      _summary = results[0] as AnalyticsSummary?;
      _monthlyOccurrences = results[1] as List<MonthlyOccurrence>? ?? [];
      _diseaseDistribution = results[2] as List<DiseaseDistribution>? ?? [];
      _recoveryTimes = results[3] as List<RecoveryTime>? ?? [];
      _seasonalPatterns = results[4] as List<SeasonalPattern>? ?? [];
      _mostAffectedAnimals = results[5] as List<AffectedAnimal>? ?? [];
      _predictionAlerts = results[6] as List<PredictionAlert>? ?? [];
      _isLoading = false;
    });
    
    print('🔵 Dados carregados com sucesso!');
  } catch (e, stack) {
    print('🔴 Erro ao carregar dados: $e');
    print('🔴 Stack: $stack');
    setState(() {
      _errorMessage = 'Não foi possível carregar os dados analíticos.';
      _isLoading = false;
    });
  }
}

  Future<void> _refreshData() async {
    await _loadAnalyticsData();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? Colors.grey[900] : Colors.grey[50],
      body: RefreshIndicator(
        onRefresh: _refreshData,
        child: CustomScrollView(
          slivers: [
            // Header padronizado
            SliverToBoxAdapter(
              child: Container(
                padding: const EdgeInsets.fromLTRB(16, 50, 16, 16),
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0xFF8b5cf6), Color(0xFFa78bfa)],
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
                        Icons.analytics,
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
                            'Analytics',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            'Dados e Análises de Saúde',
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Conteúdo
            SliverPadding(
              padding: const EdgeInsets.all(16),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  if (_isLoading)
                    const Center(
                      child: Padding(
                        padding: EdgeInsets.all(32),
                        child: CircularProgressIndicator(),
                      ),
                    )
                  else if (_errorMessage != null)
                    _buildErrorWidget()
                  else if (_summary == null)
                    const Center(child: Text('Nenhum dado disponível'))
                  else
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Cards de Visão Geral
                        _buildOverviewCards(isDark),
                        const SizedBox(height: 24),

                        // Principais Insights
                        _buildInsightsCard(isDark),
                        const SizedBox(height: 24),

                        // Ocorrência de Doenças (Gráfico de Barras)
                        if (_monthlyOccurrences.isNotEmpty)
                          _buildMonthlyChartCard(isDark),
                        const SizedBox(height: 24),

                        // Distribuição de Doenças (Gráfico de Pizza)
                        if (_diseaseDistribution.isNotEmpty)
                          _buildDiseaseDistributionCard(isDark),
                        const SizedBox(height: 24),

                        // Padrões por Estação
                        if (_seasonalPatterns.isNotEmpty)
                          _buildSeasonalPatternsCard(isDark),
                        const SizedBox(height: 24),

                        // Tempo Médio de Recuperação
                        if (_recoveryTimes.isNotEmpty)
                          _buildRecoveryTimeCard(isDark),
                        const SizedBox(height: 24),

                        // Animais Mais Afetados
                        if (_mostAffectedAnimals.isNotEmpty)
                          _buildMostAffectedCard(isDark),
                        const SizedBox(height: 24),

                        // Alertas Preditivos
                        if (_predictionAlerts.isNotEmpty)
                          _buildPredictionAlertsCard(isDark),
                        const SizedBox(height: 24),
                      ],
                    ),
                ]),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorWidget() {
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
          Text(_errorMessage!, style: TextStyle(color: Colors.grey[600])),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: _loadAnalyticsData,
            icon: const Icon(Icons.refresh),
            label: const Text('Tentar novamente'),
          ),
        ],
      ),
    );
  }

  Widget _buildOverviewCards(bool isDark) {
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
              const Icon(Icons.trending_up, size: 20, color: Color(0xFF8b5cf6)),
              const SizedBox(width: 8),
              const Text(
                '📊 Visão Geral Analítica',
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
                'Total de Casos',
                _summary?.totalCases.toString() ?? '0',
                const Color(0xFF8b5cf6),
              ),
              _buildStatItem(
                'Tratamentos',
                _summary?.totalTreatments.toString() ?? '0',
                const Color(0xFF10b981),
              ),
              _buildStatItem(
                'Taxa de Sucesso',
                '${(_summary?.successRate ?? 0).toStringAsFixed(0)}%',
                const Color(0xFFf59e0b),
              ),
              _buildStatItem(
                'Animais Monitorados',
                _summary?.monitoredAnimals.toString() ?? '0',
                const Color(0xFF3b82f6),
              ),
            ],
          ),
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
          style: const TextStyle(fontSize: 12, color: Colors.grey),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildInsightsCard(bool isDark) {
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
              const Icon(Icons.lightbulb, size: 20, color: Color(0xFFf59e0b)),
              const SizedBox(width: 8),
              const Text(
                '💡 Principais Insights',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (_summary?.mainInsight != null)
            _buildInsightItem(
              _summary!.mainInsight!,
              _summary!.mainInsightDetail ?? '',
              const Color(0xFF8b5cf6),
            ),
          if (_summary?.secondaryInsight != null) ...[
            const SizedBox(height: 8),
            _buildInsightItem(
              _summary!.secondaryInsight!,
              _summary!.secondaryInsightDetail ?? '',
              const Color(0xFF10b981),
            ),
          ],
          if (_summary?.tertiaryInsight != null) ...[
            const SizedBox(height: 8),
            _buildInsightItem(
              _summary!.tertiaryInsight!,
              _summary!.tertiaryInsightDetail ?? '',
              const Color(0xFF3b82f6),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildInsightItem(String title, String description, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            description,
            style: TextStyle(fontSize: 13, color: color.withOpacity(0.8)),
          ),
        ],
      ),
    );
  }

 Widget _buildMonthlyChartCard(bool isDark) {
  if (_monthlyOccurrences.isEmpty) {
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
          const Text(
            '📈 Ocorrência de Doenças',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(32),
            alignment: Alignment.center,
            child: Column(
              children: [
                Icon(Icons.show_chart, size: 48, color: Colors.grey[400]),
                const SizedBox(height: 12),
                Text(
                  'Nenhum dado disponível',
                  style: TextStyle(color: Colors.grey[600]),
                ),
                const SizedBox(height: 8),
                Text(
                  'Registre ocorrências para ver o gráfico mensal',
                  style: TextStyle(fontSize: 12, color: Colors.grey[500]),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  final maxValue = _monthlyOccurrences.fold<double>(
    0,
    (max, item) => item.total > max ? item.total.toDouble() : max,
  );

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
        const Text(
          '📈 Ocorrência de Doenças',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 4),
        Text(
          'Últimos 12 meses',
          style: TextStyle(fontSize: 12, color: Colors.grey[600]),
        ),
        const SizedBox(height: 16),
        // Adicionar SingleChildScrollView horizontal para meses muitos
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: SizedBox(
            height: 280,
            width: _monthlyOccurrences.length * 45.0, // Largura dinâmica
            child: BarChart(
              BarChartData(
                maxY: maxValue + 2,
                gridData: const FlGridData(show: true),
                titlesData: FlTitlesData(
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 40,
                      getTitlesWidget: (value, _) =>
                          Text(value.toInt().toString(), style: const TextStyle(fontSize: 10)),
                    ),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 30,
                      interval: 1,
                      getTitlesWidget: (value, _) {
                        final index = value.toInt();
                        if (index >= 0 && index < _monthlyOccurrences.length) {
                          return Transform.rotate(
                            angle: -0.5, // Rotaciona levemente para caber
                            child: Text(
                              _monthlyOccurrences[index].month,
                              style: const TextStyle(fontSize: 9),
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
                barGroups: _monthlyOccurrences.asMap().entries.map((entry) {
                  final index = entry.key;
                  final data = entry.value;
                  return BarChartGroupData(
                    x: index,
                    barRods: [
                      BarChartRodData(
                        toY: data.total.toDouble(),
                        color: const Color(0xFF8b5cf6),
                        width: 25,
                        borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
                      ),
                    ],
                  );
                }).toList(),
              ),
            ),
          ),
        ),
      ],
    ),
  );
}

  Widget _buildDiseaseDistributionCard(bool isDark) {
  final total =
      _diseaseDistribution.fold<int>(0, (sum, item) => sum + item.count);

  if (_diseaseDistribution.isEmpty) {
    return Container(
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
        borderRadius: BorderRadius.circular(24),
      ),
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          Row(
            children: [
              const Text(
                '🥧',
                style: TextStyle(fontSize: 22),
              ),
              const SizedBox(width: 8),
              Text(
                'Distribuição de Doenças',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: isDark ? Colors.white : Colors.black87,
                ),
              ),
            ],
          ),
          const SizedBox(height: 40),
          Icon(
            Icons.analytics_outlined,
            size: 60,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 16),
          Text(
            'Nenhum dado disponível',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Registre ocorrências para visualizar os gráficos.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13,
              color: Colors.grey[500],
            ),
          ),
        ],
      ),
    );
  }

  return Container(
    decoration: BoxDecoration(
      color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
      borderRadius: BorderRadius.circular(24),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withOpacity(0.04),
          blurRadius: 12,
          offset: const Offset(0, 4),
        ),
      ],
    ),
    padding: const EdgeInsets.all(24),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Header
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                const Text(
                  '🧫',
                  style: TextStyle(fontSize: 22),
                ),
                const SizedBox(width: 8),
                Text(
                  'Distribuição de Doenças',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: isDark ? Colors.white : Colors.black87,
                  ),
                ),
              ],
            ),

            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 6,
              ),
              decoration: BoxDecoration(
                color: Colors.green.withOpacity(0.12),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                '$total casos',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: Colors.green,
                ),
              ),
            ),
          ],
        ),

        const SizedBox(height: 28),

        LayoutBuilder(
          builder: (context, constraints) {
            final chartSize =
                constraints.maxWidth > 450 ? 260.0 : 210.0;

            return Column(
              children: [
                // Gráfico
                SizedBox(
                  height: chartSize,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      PieChart(
                        PieChartData(
                          sections: _diseaseDistribution
                              .asMap()
                              .entries
                              .map((entry) {
                            final index = entry.key;
                            final data = entry.value;

                            final percent = total > 0
                                ? (data.count / total) * 100
                                : 0;

                            return PieChartSectionData(
                              value: data.count.toDouble(),
                              title: percent >= 10
                                  ? '${percent.toStringAsFixed(0)}%'
                                  : '',
                              color: _chartColors[
                                  index % _chartColors.length],
                              radius: 70,
                              titleStyle: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            );
                          }).toList(),
                          sectionsSpace: 3,
                          centerSpaceRadius: 60,
                          borderData: FlBorderData(show: false),
                        ),
                      ),

                      // Centro do gráfico
                      Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            '$total',
                            style: TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.bold,
                              color: isDark
                                  ? Colors.white
                                  : Colors.black87,
                            ),
                          ),
                          Text(
                            'Casos',
                            style: TextStyle(
                              fontSize: 13,
                              color: Colors.grey[500],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 28),

                // Lista moderna
                Column(
                  children:
                      _diseaseDistribution.asMap().entries.map((entry) {
                    final index = entry.key;
                    final data = entry.value;

                    final percent = total > 0
                        ? (data.count / total) * 100
                        : 0;

                    return Padding(
                      padding: const EdgeInsets.only(bottom: 14),
                      child: Row(
                        children: [
                          Container(
                            width: 14,
                            height: 14,
                            decoration: BoxDecoration(
                              color: _chartColors[
                                  index % _chartColors.length],
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ),

                          const SizedBox(width: 12),

                          Expanded(
                            child: Text(
                              data.name,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                                color: isDark
                                    ? Colors.white70
                                    : Colors.black87,
                              ),
                            ),
                          ),

                          const SizedBox(width: 8),

                          Text(
                            '${data.count} casos',
                            style: TextStyle(
                              fontSize: 13,
                              color: Colors.grey[500],
                            ),
                          ),

                          const SizedBox(width: 10),

                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: _chartColors[
                                      index % _chartColors.length]
                                  .withOpacity(0.12),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              '${percent.toStringAsFixed(0)}%',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: _chartColors[
                                    index % _chartColors.length],
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ),
              ],
            );
          },
        ),
      ],
    ),
  );
}

 Widget _buildSeasonalPatternsCard(bool isDark) {
  if (_seasonalPatterns.isEmpty) {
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
              const Icon(Icons.calendar_month, size: 20, color: Color(0xFF3b82f6)),
              const SizedBox(width: 8),
              const Text(
                '📅 Padrões por Estação',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(32),
            alignment: Alignment.center,
            child: Column(
              children: [
                Icon(Icons.summarize_rounded, size: 48, color: Colors.grey[400]),
                const SizedBox(height: 12),
                Text(
                  'Nenhum dado disponível',
                  style: TextStyle(color: Colors.grey[600]),
                ),
                const SizedBox(height: 8),
                Text(
                  'Registre ocorrências para ver padrões sazonais',
                  style: TextStyle(fontSize: 12, color: Colors.grey[500]),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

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
            const Icon(Icons.calendar_month, size: 20, color: Color(0xFF3b82f6)),
            const SizedBox(width: 8),
            const Text(
              '📅 Padrões por Estação',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ],
        ),
        const SizedBox(height: 16),
        SizedBox(
          height: 200,
          child: LineChart(
            LineChartData(
              gridData: const FlGridData(show: true),
              titlesData: FlTitlesData(
                leftTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 35,
                    getTitlesWidget: (value, _) =>
                        Text(value.toInt().toString(), style: const TextStyle(fontSize: 10)),
                  ),
                ),
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 30,
                    getTitlesWidget: (value, _) {
                      final index = value.toInt();
                      if (index >= 0 && index < _seasonalPatterns.length) {
                        return Text(
                          _seasonalPatterns[index].season,
                          style: const TextStyle(fontSize: 11),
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
              lineBarsData: [
                LineChartBarData(
                  spots: _seasonalPatterns.asMap().entries.map((entry) {
                    return FlSpot(entry.key.toDouble(), entry.value.count.toDouble());
                  }).toList(),
                  isCurved: true,
                  color: const Color(0xFF8b5cf6),
                  barWidth: 3,
                  dotData: const FlDotData(show: true),
                  belowBarData: BarAreaData(
                    show: true,
                    color: const Color(0xFF8b5cf6).withOpacity(0.1),
                  ),
                ),
              ],
            ),
          ),
        ),
        if (_seasonalPatterns.any((p) => p.insight != null && p.insight!.isNotEmpty))
          const SizedBox(height: 12),
        if (_seasonalPatterns.any((p) => p.insight != null && p.insight!.isNotEmpty))
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: isDark ? Colors.grey[700] : Colors.grey[100],
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                Icon(Icons.info_outline, size: 16, color: isDark ? Colors.white70 : Colors.grey[600]),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    _seasonalPatterns.firstWhere(
                      (p) => p.insight != null && p.insight!.isNotEmpty,
                      orElse: () => _seasonalPatterns.first,
                    ).insight ?? '',
                    style: TextStyle(fontSize: 12, color: isDark ? Colors.white70 : Colors.grey[700]),
                  ),
                ),
              ],
            ),
          ),
      ],
    ),
  );
}

  Widget _buildRecoveryTimeCard(bool isDark) {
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
          const Text(
            '⏱️ Tempo Médio de Recuperação',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 4),
          Text(
            'Dias até a cura',
            style: TextStyle(fontSize: 12, color: Colors.grey[600]),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 250,
            child: BarChart(
              BarChartData(
                gridData: const FlGridData(show: true),
                titlesData: FlTitlesData(
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (value, _) =>
                          Text('${value.toInt()}d', style: const TextStyle(fontSize: 10)),
                    ),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 60,
                      getTitlesWidget: (value, _) {
                        final index = value.toInt();
                        if (index >= 0 && index < _recoveryTimes.length) {
                          return Text(
                            _recoveryTimes[index].disease,
                            style: const TextStyle(fontSize: 10),
                          );
                        }
                        return const Text('');
                      },
                    ),
                  ),
                ),
                borderData: FlBorderData(show: false),
                barGroups: _recoveryTimes.asMap().entries.map((entry) {
                  final index = entry.key;
                  final data = entry.value;
                  return BarChartGroupData(
                    x: index,
                    barRods: [
                      BarChartRodData(
                        toY: data.days.toDouble(),
                        color: const Color(0xFF10b981),
                        width: 30,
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

  Widget _buildMostAffectedCard(bool isDark) {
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
          const Text(
            '🐄 Animais Mais Afetados',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          ..._mostAffectedAnimals.asMap().entries.map((entry) {
            final index = entry.key;
            final animal = entry.value;
            return Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: isDark ? Colors.grey[700] : Colors.grey[50],
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: const Color(0xFF8b5cf6),
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: Text(
                        '${index + 1}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          animal.name,
                          style: const TextStyle(fontWeight: FontWeight.w500),
                        ),
                        if (animal.identifier != null)
                          Text(
                            animal.identifier!,
                            style: TextStyle(fontSize: 11, color: Colors.grey[500]),
                          ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: const Color(0xFFef4444).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '${animal.diseaseCount} ${animal.diseaseCount == 1 ? 'doença' : 'doenças'}',
                      style: const TextStyle(
                        fontSize: 12,
                        color: Color(0xFFef4444),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildPredictionAlertsCard(bool isDark) {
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
          const Text(
            '🔮 Alertas Preditivos',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          ..._predictionAlerts.map((alert) {
            Color color;
            switch (alert.level) {
              case 'high':
                color = const Color(0xFFef4444);
                break;
              case 'medium':
                color = const Color(0xFFf59e0b);
                break;
              default:
                color = const Color(0xFF10b981);
            }
            return Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: color.withOpacity(0.3)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        alert.level == 'high' ? Icons.warning : Icons.info_outline,
                        color: color,
                        size: 16,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        alert.title,
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: color,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    alert!.description,
                    style: TextStyle(fontSize: 13, color: color.withOpacity(0.8)),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}