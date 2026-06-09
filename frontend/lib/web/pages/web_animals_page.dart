// lib/web/pages/web_animals_page.dart
// Adicione a coluna de ações com botão de detalhes

import 'package:agro_diagnostico/web/pages/web_animal_detail_dialog.dart';
import 'package:flutter/material.dart';
import '../../../core/api_client.dart';
import '../../../core/config/theme.dart';
import '../services/web_animal_service.dart';
import 'web_animal_detail_page.dart';

class WebAnimalsPage extends StatefulWidget {
  const WebAnimalsPage({super.key, required this.token, required String animalId});

  final String token;

  @override
  State<WebAnimalsPage> createState() => _WebAnimalsPageState();
}

class _WebAnimalsPageState extends State<WebAnimalsPage> {
  late final WebAnimalService _animalService;
  List<Map<String, dynamic>> _animals = [];
  List<Map<String, dynamic>> _filteredAnimals = [];
  bool _isLoading = true;
  String? _errorMessage;
  String _searchQuery = '';
  String? _selectedSpecies;

  final List<String> _speciesOptions = ['Todos', 'Bovino', 'Suíno', 'Equino', 'Ovino', 'Caprino', 'Ave'];

  @override
  void initState() {
    super.initState();
    _animalService = WebAnimalService(ApiClient());
    _loadAnimals();
  }

  Future<void> _loadAnimals() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    
    try {
      final animals = await _animalService.listAnimals(widget.token);
      setState(() {
        _animals = animals;
        _filteredAnimals = animals;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _errorMessage = e.toString();
        _isLoading = false;
      });
    }
  }

  void _applyFilters() {
    var filtered = List<Map<String, dynamic>>.from(_animals);
    
    if (_searchQuery.isNotEmpty) {
      filtered = filtered.where((a) {
        final name = (a['name'] ?? '').toString().toLowerCase();
        final identifier = (a['identifier'] ?? '').toString().toLowerCase();
        final query = _searchQuery.toLowerCase();
        return name.contains(query) || identifier.contains(query);
      }).toList();
    }
    
    if (_selectedSpecies != null && _selectedSpecies != 'Todos') {
      filtered = filtered.where((a) => a['species'] == _selectedSpecies).toList();
    }
    
    setState(() {
      _filteredAnimals = filtered;
    });
  }

  String _normalizeStatus(String status) {
    final s = status.toLowerCase();
    if (s == 'healthy') return 'Saudável';
    if (s == 'treatment') return 'Em tratamento';
    if (s == 'observation') return 'Em observação';
    if (s == 'sick') return 'Doente';
    if (s == 'recovered') return 'Recuperado';
    return status;
  }

  void _showAnimalDetails(Map<String, dynamic> animal) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: WebAnimalDetailDialog(
          token: widget.token,
          animal: animal,
          onClose: () => Navigator.pop(context),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return RefreshIndicator(
      onRefresh: _loadAnimals,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            const Text(
              'Lista de Animais',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Total de animais cadastrados: ${_animals.length}',
              style: TextStyle(
                fontSize: 14,
                color: isDark ? Colors.grey[400] : Colors.grey[600],
              ),
            ),
            const SizedBox(height: 24),

            // Filters
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF1E293B) : Colors.white,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  Expanded(
                    flex: 2,
                    child: TextField(
                      decoration: InputDecoration(
                        hintText: 'Buscar por nome ou identificador...',
                        prefixIcon: const Icon(Icons.search),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        filled: true,
                        fillColor: isDark ? const Color(0xFF334155) : const Color(0xFFF1F5F9),
                      ),
                      onChanged: (value) {
                        _searchQuery = value;
                        _applyFilters();
                      },
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      decoration: InputDecoration(
                        hintText: 'Filtrar por espécie',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        filled: true,
                        fillColor: isDark ? const Color(0xFF334155) : const Color(0xFFF1F5F9),
                      ),
                      value: _selectedSpecies,
                      items: _speciesOptions.map((s) {
                        return DropdownMenuItem(value: s, child: Text(s));
                      }).toList(),
                      onChanged: (value) {
                        _selectedSpecies = value;
                        _applyFilters();
                      },
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Table
            if (_isLoading)
              const Center(child: CircularProgressIndicator())
            else if (_errorMessage != null)
              Center(
                child: Column(
                  children: [
                    const Icon(Icons.error_outline, size: 48, color: Colors.red),
                    const SizedBox(height: 16),
                    Text('Erro: $_errorMessage'),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: _loadAnimals,
                      child: const Text('Tentar novamente'),
                    ),
                  ],
                ),
              )
            else
              Container(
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
                        'Animais Cadastrados',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const Divider(height: 1),
                    if (_filteredAnimals.isEmpty)
                      const Padding(
                        padding: EdgeInsets.all(40),
                        child: Center(child: Text('Nenhum animal encontrado')),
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
                            DataColumn(label: Text('ID/Brinco')),
                            DataColumn(label: Text('Nome')),
                            DataColumn(label: Text('Espécie')),
                            DataColumn(label: Text('Raça')),
                            DataColumn(label: Text('Status')),
                            DataColumn(label: Text('Ações')),
                          ],
                          rows: _filteredAnimals.map((animal) {
                            final status = _normalizeStatus(animal['healthStatus'] ?? animal['status'] ?? '');
                            final statusColor = status == 'Saudável' ? Colors.green : 
                                               status == 'Em tratamento' ? Colors.orange :
                                               status == 'Em observação' ? Colors.blue : 
                                               status == 'Recuperado' ? Colors.teal : Colors.red;
                            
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
                                      color: statusColor.withOpacity(0.1),
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: Text(
                                      status,
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                        color: statusColor,
                                      ),
                                    ),
                                  ),
                                ),
                                DataCell(
                                  IconButton(
                                    onPressed: () => _showAnimalDetails(animal),
                                    icon: const Icon(Icons.visibility_outlined, size: 20),
                                    tooltip: 'Ver detalhes',
                                    color: AppTheme.primaryGreen,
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
              ),
          ],
        ),
      ),
    );
  }
}
