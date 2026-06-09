// lib/web/pages/web_dashboard_page.dart
import 'package:flutter/material.dart';
import '../../../core/api_client.dart';
import '../../../core/config/theme.dart';
import '../services/web_analytics_service.dart';
import '../widgets/web_stats_grid.dart';
import '../widgets/web_recent_animals_table.dart';
import '../widgets/web_health_chart.dart';

class WebDashboardPage extends StatefulWidget {
  const WebDashboardPage({super.key, required this.token});

  final String token;

  @override
  State<WebDashboardPage> createState() => _WebDashboardPageState();
}

class _WebDashboardPageState extends State<WebDashboardPage> {
  late final WebAnalyticsService _analyticsService;
  Map<String, dynamic> _dashboardData = {};
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _analyticsService = WebAnalyticsService(ApiClient());
    _loadDashboardData();
  }

  Future<void> _loadDashboardData() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    
    try {
      final data = await _analyticsService.getDashboardStats(widget.token);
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
              onPressed: _loadDashboardData,
              child: const Text('Tentar novamente'),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadDashboardData,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Welcome Section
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
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Bem-vindo de volta!',
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.9),
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Dashboard da Fazenda',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Total de animais: ${_dashboardData['totalAnimals'] ?? 0}',
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.8),
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Icon(
                      Icons.agriculture,
                      size: 48,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Stats Grid
            WebStatsGrid(
              totalAnimals: _dashboardData['totalAnimals'] ?? 0,
              activeTreatments: _dashboardData['activeTreatments'] ?? 0,
              alerts: _dashboardData['alerts'] ?? 0,
              recovered: _dashboardData['recovered'] ?? 0,
            ),

            const SizedBox(height: 24),

            // Health Chart - Ocupa toda a largura
            WebHealthChart(token: widget.token),

            const SizedBox(height: 24),

            // Recent Animals Table - Ocupa toda a largura
            WebRecentAnimalsTable(
              token: widget.token,
              animals: (_dashboardData['animals'] as List<dynamic>?)
                  ?.whereType<Map<String, dynamic>>()
                  .toList() ?? [],
            ),
          ],
        ),
      ),
    );
  }
}