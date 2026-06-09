// lib/features/animals/presentation/pages/animal_list_page.dart
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/api_client.dart';
import '../../../../core/dialogs.dart';
import '../../../../core/config/theme.dart';
import '../widgets/animal_header.dart';
import 'animal_service.dart';

class AnimalListPage extends StatefulWidget {
  const AnimalListPage({super.key, required this.token});

  final String token;

  @override
  State<AnimalListPage> createState() => _AnimalListPageState();
}

class _AnimalListPageState extends State<AnimalListPage> with WidgetsBindingObserver {
  late final AnimalService _service;
  List<Map<String, dynamic>> _animals = [];
  List<Map<String, dynamic>> _filteredAnimals = [];
  bool _loading = true;
  String? _error;
  String _searchQuery = '';
  String? _selectedFilter;

  final List<String> _filters = ['Todos', 'Bovino', 'Suíno', 'Equino', 'Ovino', 'Caprino', 'Aviário'];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _service = AnimalService(ApiClient());
    _loadAnimals();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _loadAnimals();
    }
  }

  Future<void> _loadAnimals() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final animals = await _service.listAnimals(widget.token);
      setState(() {
        _animals = animals;
        _applyFilters();
        _loading = false;
      });
    } catch (e) {
      print('Erro ao carregar animais: $e');
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  void _applyFilters() {
    var filtered = List<Map<String, dynamic>>.from(_animals);

    if (_searchQuery.isNotEmpty) {
      filtered = filtered.where((a) {
        final name = a['name']?.toString().toLowerCase() ?? '';
        final identifier = a['identifier']?.toString().toLowerCase() ?? '';
        final breed = a['breed']?.toString().toLowerCase() ?? '';
        final query = _searchQuery.toLowerCase();
        return name.contains(query) || identifier.contains(query) || breed.contains(query);
      }).toList();
    }

    if (_selectedFilter != null && _selectedFilter != 'Todos') {
      filtered = filtered.where((a) => a['species'] == _selectedFilter).toList();
    }

    setState(() => _filteredAnimals = filtered);
  }
String _resolveStatus(Map<String, dynamic> animal) {
  // Prioriza healthStatus (PT) se preenchido, senão usa status (EN)
  final value = animal['healthStatus'] ?? animal['status'];
  return value?.toString() ?? 'healthy';
}
  Color _getStatusColor(String status) {
  switch (status.toLowerCase()) {
    case 'healthy':
    case 'saudável':
      return AppTheme.primaryGreen;
    case 'sick':
    case 'doente':
      return AppTheme.errorRed;
    case 'treatment':
    case 'em tratamento':
      return AppTheme.warningOrange;
    case 'observation':
    case 'em observação':
      return AppTheme.secondaryBlue;
    case 'recovered':
    case 'recuperado':
      return Colors.teal;
    default:
      return Colors.grey;
  }
}

  String _getStatusText(String status) {
  switch (status.toLowerCase()) {
    case 'healthy':
    case 'saudável':
      return 'Saudável';
    case 'sick':
    case 'doente':
      return 'Doente';
    case 'treatment':
    case 'em tratamento':
      return 'Em tratamento';
    case 'observation':
    case 'em observação':
      return 'Em observação';
    case 'recovered':
    case 'recuperado':
      return 'Recuperado';
    default:
      return status;
  }
  }

  

  String _getAnimalEmoji(String? species) {
    if (species == null) return '🐾';
    
    final normalized = species.trim().toLowerCase();
    
    // Mapeamento para lidar com variações
    if (normalized.contains('bov') || normalized == 'bovino' || normalized == 'boi' || normalized == 'vaca') {
      return '🐄';
    }
    if (normalized.contains('suí') || normalized == 'suino' || normalized == 'porco') {
      return '🐷';
    }
    if (normalized.contains('equ') || normalized == 'equino' || normalized == 'cavalo' || normalized == 'horse' || normalized == 'cavalo') {
      return '🐴';
    }
    if (normalized.contains('ovin') || normalized == 'ovelha') {
      return '🐑';
    }
    if (normalized.contains('capr') || normalized == 'caprino' || normalized == 'cabra') {
      return '🐐';
    }
    if (normalized.contains('av') || normalized == 'ave' || normalized == 'galinha' || normalized == 'frango') {
      return '🐔';
    }
    
    // Se for raça ao invés de espécie, tenta adivinhar pela raça
    if (normalized.contains('nelore') || normalized.contains('holand') || normalized.contains('angus')) {
      return '🐄';
    }
    if (normalized.contains('mangalarga') || normalized.contains('quart')) {
      return '🐴';
    }
    if (normalized.contains('hampsh') || normalized.contains('landrace') || normalized.contains('large white')) {
      return '🐷';
    }
    
    print('DEBUG: Espécie não mapeada: $species'); // Para debug
    return '🐾';
  }

  void _showFilterDialog() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => StatefulBuilder(
        builder: (context, setStateBottomSheet) => Container(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Center(
                child: SizedBox(
                  width: 40,
                  height: 4,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: Colors.grey,
                      borderRadius: BorderRadius.all(Radius.circular(2)),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                'Filtrar por espécie',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 8,
                children: _filters.map((filter) {
                  return FilterChip(
                    label: Text(filter),
                    selected: _selectedFilter == filter,
                    onSelected: (selected) {
                      setStateBottomSheet(() {
                        _selectedFilter = selected ? filter : null;
                      });
                      setState(() {
                        _applyFilters();
                      });
                      Navigator.pop(context);
                    },
                    selectedColor: AppTheme.primaryGreen.withOpacity(0.2),
                  );
                }).toList(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: Column(
        children: [
          AnimalHeader(
            title: 'Animais',
            subtitle: 'Gerencie seu rebanho',
            icon: Icons.pets,
            onFilterPressed: _showFilterDialog,
          ),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : _error != null
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.error_outline, size: 64, color: theme.colorScheme.error),
                            const SizedBox(height: 16),
                            Text('Erro ao carregar dados'),
                            const SizedBox(height: 8),
                            const SizedBox(height: 16),
                            ElevatedButton(
                              onPressed: _loadAnimals,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppTheme.primaryGreen,
                              ),
                              child: const Text('Tentar novamente'),
                            ),
                          ],
                        ),
                      )
                    : Column(
                        children: [
                          // Barra de busca
                          Padding(
                            padding: const EdgeInsets.all(16),
                            child: TextField(
                              decoration: InputDecoration(
                                hintText: 'Buscar por nome, identificador ou raça...',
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
                          Expanded(
                            child: _filteredAnimals.isEmpty
                                ? Center(
                                    child: Column(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        Icon(Icons.pets, size: 80, color: Colors.grey[400]),
                                        const SizedBox(height: 16),
                                        Text(
                                          _searchQuery.isNotEmpty
                                              ? 'Nenhum animal encontrado para a busca'
                                              : 'Nenhum animal cadastrado',
                                          style: const TextStyle(fontSize: 16, color: Colors.grey),
                                        ),
                                        if (_searchQuery.isEmpty) ...[
                                          const SizedBox(height: 16),
                                          ElevatedButton.icon(
                                            onPressed: () {
                                              context.push('/animals/new', extra: widget.token);
                                            },
                                            icon: const Icon(Icons.add),
                                            label: const Text('Cadastrar Animal'),
                                            style: ElevatedButton.styleFrom(
                                              backgroundColor: AppTheme.primaryGreen,
                                            ),
                                          ),
                                        ],
                                      ],
                                    ),
                                  )
                                : RefreshIndicator(
                                    onRefresh: _loadAnimals,
                                    child: ListView.builder(
                                      padding: const EdgeInsets.all(16),
                                      itemCount: _filteredAnimals.length,
                                      itemBuilder: (context, index) {
                                       final animal = _filteredAnimals[index];
                                        final resolvedStatus = _resolveStatus(animal);
                                        final statusColor = _getStatusColor(resolvedStatus);
                                        final statusText = _getStatusText(resolvedStatus);

                                        return Card(
                                          margin: const EdgeInsets.only(bottom: 12),
                                          child: InkWell(
                                           onTap: () async {
                                            final animalId = animal['id'] ?? animal['_id'];
                                            if (animalId != null) {
                                              final result = await context.push('/animals/$animalId', extra: widget.token);
                                              print('DEBUG: Retorno da página de detalhes: $result'); // Debug
                                              if (mounted) {
                                                await _loadAnimals(); // Recarrega a lista completa
                                              }
                                            }
                                          },
                                            borderRadius: BorderRadius.circular(16),
                                            child: Padding(
                                              padding: const EdgeInsets.all(16),
                                              child: Row(
                                                children: [
                                                  Container(
                                                    width: 60,
                                                    height: 60,
                                                    decoration: BoxDecoration(
                                                      color: statusColor.withOpacity(0.1),
                                                      borderRadius: BorderRadius.circular(12),
                                                    ),
                                                    child: Center(
                                                      child: Text(
                                                        _getAnimalEmoji(animal['species']),
                                                        style: const TextStyle(fontSize: 32),
                                                      ),
                                                    ),
                                                  ),
                                                  const SizedBox(width: 12),
                                                  Expanded(
                                                    child: Column(
                                                      crossAxisAlignment: CrossAxisAlignment.start,
                                                      children: [
                                                        Text(
                                                          animal['name']?.toString().isNotEmpty == true
                                                              ? animal['name'].toString()
                                                              : animal['identifier']?.toString() ?? 'Sem nome',
                                                          style: const TextStyle(
                                                            fontSize: 16,
                                                            fontWeight: FontWeight.w600,
                                                          ),
                                                        ),
                                                        const SizedBox(height: 4),
                                                        Text(
                                                          animal['breed']?.toString() ?? 'Raça não informada',
                                                          style: TextStyle(
                                                            fontSize: 13,
                                                            color: Colors.grey[600],
                                                          ),
                                                        ),
                                                        Text(
                                                          'ID: ${animal['identifier'] ?? '-'}',
                                                          style: TextStyle(
                                                            fontSize: 11,
                                                            color: Colors.grey[500],
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                  Container(
                                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                                    decoration: BoxDecoration(
                                                      color: statusColor.withOpacity(0.1),
                                                      borderRadius: BorderRadius.circular(20),
                                                    ),
                                                    child: Text(
                                                      statusText, 
                                                      //_getStatusText(animal['status'] ?? 'healthy'),
                                                      style: TextStyle(
                                                        fontSize: 11,
                                                        fontWeight: FontWeight.w600,
                                                        color: statusColor,
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),
                                        );
                                      },
                                    ),
                                  ),
                          ),
                        ],
                      ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
          onPressed: () async {
            final result = await context.push('/animals/new', extra: widget.token);
            if (result == true && mounted) {
              _loadAnimals(); 
            }
          },
          backgroundColor: AppTheme.primaryGreen,
          child: const Icon(Icons.add),
        ),
    );
  }
}