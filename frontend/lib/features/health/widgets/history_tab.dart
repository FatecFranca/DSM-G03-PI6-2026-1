// lib/features/health/widgets/history_tab.dart
import 'package:flutter/material.dart';
import '../../../core/config/theme.dart';
import '../models/health_event.dart';

class HistoryTab extends StatefulWidget {
  const HistoryTab({
    super.key,
    required this.records,
    required this.onRecordTap,
  });

  final List<HealthEvent> records;
  final Function(HealthEvent) onRecordTap;

  @override
  State<HistoryTab> createState() => _HistoryTabState();
}

class _HistoryTabState extends State<HistoryTab> {
  String _searchQuery = '';
  String _selectedFilter = 'todos';
  List<HealthEvent> _filteredRecords = [];

  final List<String> _filters = ['todos', 'doenças', 'tratamentos', 'vacinas', 'checkups'];

  @override
  void initState() {
    super.initState();
    _applyFilters();
  }

  @override
  void didUpdateWidget(HistoryTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    _applyFilters();
  }

  void _applyFilters() {
    var filtered = List<HealthEvent>.from(widget.records);

    if (_searchQuery.isNotEmpty) {
      filtered = filtered.where((r) {
        final animal = r.animal.toLowerCase();
        final type = r.type.toLowerCase();
        final query = _searchQuery.toLowerCase();
        return animal.contains(query) || type.contains(query);
      }).toList();
    }

    if (_selectedFilter != 'todos') {
      filtered = filtered.where((r) {
        final typeMap = {
          'doenças': 'Doença',
          'tratamentos': 'Tratamento',
          'vacinas': 'Vacina',
          'checkups': 'Checkup',
        };
        return r.type == typeMap[_selectedFilter];
      }).toList();
    }

    setState(() => _filteredRecords = filtered);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: TextField(
            decoration: InputDecoration(
              hintText: 'Buscar por animal ou ocorrência...',
              prefixIcon: const Icon(Icons.search),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              filled: true,
              fillColor: isDark ? Colors.grey[800] : Colors.white,
            ),
            onChanged: (value) {
              _searchQuery = value;
              _applyFilters();
            },
          ),
        ),
        // Filtros
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: _filters.map((filter) {
                final isSelected = _selectedFilter == filter;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilterChip(
                    label: Text(filter[0].toUpperCase() + filter.substring(1)),
                    selected: isSelected,
                    onSelected: (selected) {
                      setState(() => _selectedFilter = filter);
                      _applyFilters();
                    },
                    backgroundColor: isDark ? const Color(0xFF1F2937) : const Color(0xFFF3F4F6),
                    selectedColor: AppTheme.primaryGreen,
                    checkmarkColor: Colors.white,
                    side: BorderSide(
                      color: isSelected
                          ? AppTheme.primaryGreen
                          : (isDark ? const Color(0xFF374151) : const Color(0xFFD1D5DB)),
                    ),
                    labelStyle: TextStyle(
                      color: isSelected
                          ? Colors.white
                          : (isDark ? const Color(0xFFF9FAFB) : const Color(0xFF111827)),
                      fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        ),
        const SizedBox(height: 16),
        Expanded(
          child: _filteredRecords.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.health_and_safety, size: 80, color: Colors.grey[400]),
                      const SizedBox(height: 16),
                      Text(
                        'Nenhum registro encontrado',
                        style: TextStyle(color: Colors.grey[600]),
                      ),
                    ],
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: _filteredRecords.length,
                  itemBuilder: (context, index) => _buildRecordCard(_filteredRecords[index]),
                ),
        ),
      ],
    );
  }

  Widget _buildRecordCard(HealthEvent record) {
  Color cardColor;
  IconData icon;

  switch (record.badge) {
    case 'warning':
      cardColor = AppTheme.warningOrange;
      icon = Icons.warning_amber;
      break;
    case 'success':
      cardColor = AppTheme.primaryGreen;
      icon = Icons.check_circle;
      break;
    case 'danger':
      cardColor = AppTheme.errorRed;
      icon = Icons.error;
      break;
    default:
      cardColor = AppTheme.secondaryBlue;
      icon = Icons.info;
  }

  return Card(
    margin: const EdgeInsets.only(bottom: 12),
    child: InkWell(
      onTap: () => widget.onRecordTap(record),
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
                    color: cardColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(icon, color: cardColor, size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        record.title,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        'Animal: ${record.animal}',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: cardColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    record.status,
                    style: TextStyle(
                      color: cardColor,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              record.description,
              style: TextStyle(
                fontSize: 13,
                color: Colors.grey[600],
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(Icons.calendar_today, size: 12, color: Colors.grey[400]),
                const SizedBox(width: 4),
                Text(
                  _formatDate(record.date),
                  style: TextStyle(fontSize: 11, color: Colors.grey[600]),
                ),
                if (record.veterinarian != null) ...[
                  const SizedBox(width: 12),
                  Icon(Icons.person, size: 12, color: Colors.grey[400]),
                  const SizedBox(width: 4),
                  Text(
                    record.veterinarian!,
                    style: TextStyle(fontSize: 11, color: Colors.grey[600]),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    ),
  );
}

String _formatDate(DateTime date) {
  return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
}
}