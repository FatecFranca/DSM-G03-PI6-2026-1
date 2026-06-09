// lib/web/widgets/web_stats_grid.dart
import 'package:flutter/material.dart';
import '../../../core/config/theme.dart';

class WebStatsGrid extends StatelessWidget {
  const WebStatsGrid({
    super.key,
    required this.totalAnimals,
    required this.activeTreatments,
    required this.alerts,
    required this.recovered,
  });

  final int totalAnimals;
  final int activeTreatments;
  final int alerts;
  final int recovered;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final stats = [
      {
        'title': 'Total de Animais',
        'value': totalAnimals.toString(),
        'icon': Icons.pets,
        'color': const Color(0xFF10b981),
      },
      {
        'title': 'Tratamentos Ativos',
        'value': activeTreatments.toString(),
        'icon': Icons.medical_services,
        'color': const Color(0xFFf59e0b),
      },
      {
        'title': 'Alertas de Saúde',
        'value': alerts.toString(),
        'icon': Icons.warning,
        'color': const Color(0xFFef4444),
      },
      {
        'title': 'Recuperados',
        'value': recovered.toString(),
        'icon': Icons.health_and_safety,
        'color': const Color(0xFF3b82f6),
      },
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 4,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
        childAspectRatio: 1.8,
      ),
      itemCount: stats.length,
      itemBuilder: (context, index) {
        final stat = stats[index];
        return Container(
          padding: const EdgeInsets.all(20),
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
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: (stat['color'] as Color).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  stat['icon'] as IconData,
                  color: stat['color'] as Color,
                  size: 20,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                stat['title'] as String,
                style: TextStyle(
                  fontSize: 13,
                  color: isDark ? Colors.grey[400] : Colors.grey[600],
                ),
              ),
              const SizedBox(height: 8),
              Text(
                stat['value'] as String,
                style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}