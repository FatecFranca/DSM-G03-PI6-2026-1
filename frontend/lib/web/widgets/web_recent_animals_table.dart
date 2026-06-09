// lib/web/widgets/web_recent_animals_table.dart
import 'package:flutter/material.dart';
import '../../../core/config/theme.dart';

class WebRecentAnimalsTable extends StatelessWidget {
  const WebRecentAnimalsTable({
    super.key,
    required this.token,
    required this.animals,
  });

  final String token;
  final List<Map<String, dynamic>> animals;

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
    final displayAnimals = animals.take(5).toList();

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
          const Padding(
            padding: EdgeInsets.all(20),
            child: Text(
              'Últimos Animais Cadastrados',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const Divider(height: 1),
          if (displayAnimals.isEmpty)
            const Padding(
              padding: EdgeInsets.all(40),
              child: Center(child: Text('Nenhum animal cadastrado')),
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
                  DataColumn(label: Text('Identificador')),
                  DataColumn(label: Text('Nome')),
                  DataColumn(label: Text('Espécie')),
                  DataColumn(label: Text('Raça')),
                  DataColumn(label: Text('Status')),
                ],
                rows: displayAnimals.map((animal) {
                  final statusText = _getStatusText(animal['healthStatus'] ?? animal['status']);
                  final statusColor = _getStatusColor(animal['healthStatus'] ?? animal['status']);
                  
                  return DataRow(
                    cells: [
                      DataCell(Text(animal['identifier']?.toString() ?? '-')),
                      DataCell(Text(animal['name']?.toString() ?? 'Sem nome')),
                      DataCell(Text(animal['species']?.toString() ?? '-')),
                      DataCell(Text(animal['breed']?.toString() ?? '-')),
                      DataCell(
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: Color(int.parse('0xFF${statusColor.substring(1)}')).withOpacity(0.1),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            statusText,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: Color(int.parse('0xFF${statusColor.substring(1)}')),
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