// features/history/pages/history_page.dart
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/config/theme.dart';

class HistoryPage extends StatefulWidget {
  const HistoryPage({super.key});

  @override
  State<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {
  String _selectedFilter = 'Todos';

  final List<String> _filters = ['Todos', 'Doenças', 'Vacinas', 'Tratamentos'];

  // Dados de exemplo
  final List<Map<String, dynamic>> _occurrences = [
    {
      'id': '1',
      'type': 'doenca',
      'title': 'Mastite',
      'animal': 'Mimosa',
      'date': '2024-03-18',
      'status': 'Em tratamento',
      'statusColor': AppTheme.warningOrange,
      'icon': Icons.sick,
      'description': 'Diagnosticada mastite no quarto anterior esquerdo',
    },
    {
      'id': '2',
      'type': 'vacina',
      'title': 'Febre Aftosa',
      'animal': 'Trovão',
      'date': '2024-03-19',
      'status': 'Concluído',
      'statusColor': AppTheme.primaryGreen,
      'icon': Icons.vaccines,
      'description': 'Vacina aplicada com sucesso',
    },
    {
      'id': '3',
      'type': 'tratamento',
      'title': 'Verminose',
      'animal': 'Estrela',
      'date': '2024-03-15',
      'status': 'Concluído',
      'statusColor': AppTheme.primaryGreen,
      'icon': Icons.medical_services,
      'description': 'Tratamento com vermífugo finalizado',
    },
    {
      'id': '4',
      'type': 'doenca',
      'title': 'Pneumonia',
      'animal': 'Marrom',
      'date': '2024-03-14',
      'status': 'Em tratamento',
      'statusColor': AppTheme.warningOrange,
      'icon': Icons.sick,
      'description': 'Antibiótico por 7 dias',
    },
    {
      'id': '5',
      'type': 'vacina',
      'title': 'Raiva',
      'animal': 'Porco 789',
      'date': '2024-03-10',
      'status': 'Concluído',
      'statusColor': AppTheme.primaryGreen,
      'icon': Icons.vaccines,
      'description': 'Vacina aplicada',
    },
  ];

  List<Map<String, dynamic>> get _filteredOccurrences {
    if (_selectedFilter == 'Todos') {
      return _occurrences;
    }
    final typeMap = {
      'Doenças': 'doenca',
      'Vacinas': 'vacina',
      'Tratamentos': 'tratamento',
    };
    return _occurrences
        .where((occ) => occ['type'] == typeMap[_selectedFilter])
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Últimas Ocorrências'),
        backgroundColor: theme.primaryColor,
      ),
      body: Column(
        children: [
          // Header com gradiente
          Container(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
            decoration: BoxDecoration(
              gradient: AppTheme.primaryGradient,
              borderRadius: const BorderRadius.only(
                bottomLeft: Radius.circular(24),
                bottomRight: Radius.circular(24),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: const Icon(
                        Icons.history,
                        color: Colors.white,
                        size: 28,
                      ),
                    ),
                    const SizedBox(width: 16),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Histórico',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            'Acompanhe todas as ocorrências',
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
                const SizedBox(height: 20),
                // Filtros
                SizedBox(
                  height: 40,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: _filters.length,
                    itemBuilder: (context, index) {
                      final filter = _filters[index];
                      final isSelected = _selectedFilter == filter;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: FilterChip(
                          label: Text(filter),
                          selected: isSelected,
                          onSelected: (selected) {
                            setState(() {
                              _selectedFilter = filter;
                            });
                          },
                          backgroundColor: Colors.white.withOpacity(0.1),
                          selectedColor: Colors.white,
                          labelStyle: TextStyle(
                            color: isSelected ? AppTheme.primaryGreen : const Color.fromARGB(255, 0, 0, 0),
                            fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // Lista de ocorrências
          Expanded(
            child: _filteredOccurrences.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.history,
                          size: 64,
                          color: Colors.grey[400],
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Nenhuma ocorrência encontrada',
                          style: theme.textTheme.bodyMedium,
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: _filteredOccurrences.length,
                    itemBuilder: (context, index) {
                      final occurrence = _filteredOccurrences[index];
                      return _buildOccurrenceCard(context, occurrence);
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildOccurrenceCard(BuildContext context, Map<String, dynamic> occurrence) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: () {
          // Navegar para detalhes da ocorrência
          context.go('/health/${occurrence['id']}', extra: occurrence);
        },
        borderRadius: BorderRadius.circular(16),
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
                      color: (occurrence['statusColor'] as Color).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      occurrence['icon'],
                      color: occurrence['statusColor'],
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          occurrence['title'],
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          'Animal: ${occurrence['animal']}',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: (occurrence['statusColor'] as Color).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      occurrence['status'],
                      style: TextStyle(
                        color: occurrence['statusColor'],
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                occurrence['description'],
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontSize: 13,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Icon(
                    Icons.calendar_today,
                    size: 12,
                    color: isDark ? AppTheme.darkTextSecondary : AppTheme.lightTextSecondary,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    _formatDate(occurrence['date']),
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatDate(String date) {
    final parts = date.split('-');
    if (parts.length == 3) {
      return '${parts[2]}/${parts[1]}/${parts[0]}';
    }
    return date;
  }
}