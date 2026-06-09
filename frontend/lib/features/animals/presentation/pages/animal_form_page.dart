// lib/features/animals/presentation/pages/animal_form_page.dart
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/api_client.dart';
import '../../../../core/dialogs.dart';
import '../../../../core/config/theme.dart';
import '../widgets/animal_header.dart';
import 'animal_service.dart';

class AnimalFormPage extends StatefulWidget {
  const AnimalFormPage({
    super.key,
    required this.token,
    this.animalId,
    this.existingAnimal,
  });

  final String token;
  final String? animalId;
  final Map<String, dynamic>? existingAnimal;

  @override
  State<AnimalFormPage> createState() => _AnimalFormPageState();
}

class _AnimalFormPageState extends State<AnimalFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _identifierController = TextEditingController();
  final _nameController = TextEditingController();
  final _customSpeciesController = TextEditingController();
  final _customBreedController = TextEditingController();
  final _weightController = TextEditingController();
  final _temperatureController = TextEditingController();
  final _productionController = TextEditingController();
  final _notesController = TextEditingController();
  final _colorController = TextEditingController();
  final _motherController = TextEditingController();
  final _fatherController = TextEditingController();
  final _birthWeightController = TextEditingController();
  
  DateTime? _birthDate;
  DateTime? _acquisitionDate;
  String? _selectedSpecies;
  String? _selectedBreed;
  String? _selectedFarm;
  String? _selectedLot;
  String? _selectedGender;
  String? _selectedPurchaseStatus;
  String? _selectedHealthStatus;
  
  bool _showCustomSpecies = false;
  bool _showCustomBreed = false;
  bool _isEditing = false;
  
  late final AnimalService _service;
  bool _isLoading = false;

  final List<Map<String, dynamic>> _speciesOptions = [
    {'name': 'Bovino', 'icon': '🐄'},
    {'name': 'Equino', 'icon': '🐴'},
    {'name': 'Suíno', 'icon': '🐷'},
    {'name': 'Ovino', 'icon': '🐑'},
    {'name': 'Ave', 'icon': '🐔'},
    {'name': 'Outros', 'icon': '🦙'},
  ];

  final Map<String, List<String>> _breedOptions = {
    'Bovino': ['Holandesa', 'Nelore', 'Girolando', 'Angus', 'Hereford', 'Jersey', 'Guzerá', 'Sindi'],
    'Equino': ['Mangalarga', 'Quarto de Milha', 'Árabe', 'Paint Horse', 'Crioulo', 'Puro Sangue Inglês'],
    'Suíno': ['Landrace', 'Large White', 'Duroc', 'Pietrain', 'Hampshire', 'Piau'],
    'Ovino': ['Santa Inês', 'Dorper', 'Suffolk', 'Hampshire', 'Texel', 'Ile de France'],
    'Ave': ['Leghorn', 'Rhode Island Red', 'Plymouth Rock', 'Sussex', 'Orpington', 'Índio Gigante'],
    'Outros': [],
  };

  final List<String> _genderOptions = ['Macho', 'Fêmea', 'Castrado'];
  final List<String> _purchaseStatusOptions = ['Nascido na fazenda', 'Comprado', 'Arrendado', 'Doação'];
  final List<String> _healthStatusOptions = ['Saudável', 'Em observação', 'Em tratamento', 'Doente', 'Recuperado'];

  final List<String> _farmOptions = [
    'Fazenda Boa Vista',
    'Fazenda Santa Maria',
    'Fazenda São João',
    'Fazenda Esperança',
    'Fazenda Progresso',
    'Fazenda Vale Verde',
  ];

  final List<String> _lotOptions = [
    'Lote A - Matrizes',
    'Lote B - Recria',
    'Lote C - Engorda',
    'Lote D - Bezerros',
    'Lote E - Reprodutores',
    'Lote F - Quarentena',
  ];

  @override
  void initState() {
    super.initState();
    _service = AnimalService(ApiClient()); // ✅ IMPORTANTE: Inicializar o service
    _isEditing = widget.animalId != null || widget.existingAnimal != null; // ✅ Setar _isEditing
    
    print('DEBUG: isEditing = $_isEditing');
    print('DEBUG: animalId = ${widget.animalId}');
    print('DEBUG: existingAnimal = ${widget.existingAnimal}');
    
    // Aguarda o frame ser desenhado para preencher os dados
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (widget.existingAnimal != null) {
        print('DEBUG: Carregando dados do existingAnimal');
        _loadExistingAnimalData(widget.existingAnimal!);
      } else if (widget.animalId != null) {
        print('DEBUG: Carregando dados do service com ID: ${widget.animalId}');
        _loadAnimalFromService();
      } else {
        print('DEBUG: Modo de criação - nenhum dado para carregar');
      }
    });
  }

  Future<void> _loadAnimalFromService() async {
    if (widget.animalId == null) return;
    
    setState(() => _isLoading = true);
    try {
      print('DEBUG: Buscando animal ${widget.animalId}...');
      final animal = await _service.getAnimal(widget.token, widget.animalId!);
      print('DEBUG: Animal recebido do service: $animal');
      
      if (!mounted) return;
      _loadExistingAnimalData(animal);
    } catch (e) {
      print('DEBUG: Erro ao carregar animal: $e');
      if (!mounted) return;
      await showErrorDialog(context, 'Erro ao carregar dados para edição: $e');
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  void _loadExistingAnimalData(Map<String, dynamic> animal) {
  print('DEBUG: Iniciando _loadExistingAnimalData com: $animal');
  
  setState(() {
    // Preenchimento com tratamento de nulos rigoroso
    _identifierController.text = (animal['identifier'] ?? '').toString();
    _nameController.text = (animal['name'] ?? '').toString();
    _weightController.text = (animal['weight'] ?? '').toString();
    _temperatureController.text = (animal['temperature'] ?? '').toString();
    _productionController.text = (animal['production'] ?? '').toString();
    _notesController.text = (animal['notes'] ?? '').toString();
    _colorController.text = (animal['color'] ?? '').toString();
    _motherController.text = (animal['mother'] ?? '').toString();
    _fatherController.text = (animal['father'] ?? '').toString();
    _birthWeightController.text = (animal['birthWeight'] ?? '').toString();
    
    _selectedSpecies = animal['species']?.toString();
    _selectedBreed = animal['breed']?.toString();
    _selectedFarm = animal['farm']?.toString();
    _selectedLot = animal['lot']?.toString();
    _selectedGender = animal['gender']?.toString();
    _selectedPurchaseStatus = animal['purchaseStatus']?.toString();
    
    // ✅ CONVERTER o status de inglês para português
    final rawStatus = animal['healthStatus']?.toString() ?? animal['status']?.toString();
    _selectedHealthStatus = _convertStatusToPortuguese(rawStatus);
    
    if (animal['birthDate'] != null) {
      _birthDate = DateTime.tryParse(animal['birthDate'].toString());
    }
    
    if (animal['acquisitionDate'] != null) {
      _acquisitionDate = DateTime.tryParse(animal['acquisitionDate'].toString());
    }
    
    // Se for uma espécie personalizada que não está nos cards padrão
    if (_selectedSpecies != null && 
        !['Bovino', 'Suíno', 'Equino', 'Ovino', 'Caprino', 'Ave'].contains(_selectedSpecies)) {
      _showCustomSpecies = true;
      _customSpeciesController.text = _selectedSpecies!;
    }
    
    print('DEBUG: Dados carregados - Nome: ${_nameController.text}, Espécie: $_selectedSpecies, Status: $_selectedHealthStatus');
  });
}

// ✅ Função para converter status de inglês para português
String _convertStatusToPortuguese(String? status) {
  if (status == null) return 'Saudável';
  
  // Normaliza removendo espaços extras
  final normalized = status.trim().toLowerCase();
  
  switch (normalized) {
    case 'healthy':
      return 'Saudável';
    case 'sick':
    case 'doente':
      return 'Doente';
    case 'treatment':
    case 'em tratamento':
      return 'Em tratamento';
    case 'observation':
    case 'em observação':
    case 'em observacao': // sem acento
      return 'Em observação'; // ← deve ser IDÊNTICO ao item na lista
    case 'recovered':
    case 'recuperado':
      return 'Recuperado';
    default:
      // Tenta encontrar na lista diretamente
      const options = ['Saudável', 'Em observação', 'Em tratamento', 'Doente', 'Recuperado'];
      for (final opt in options) {
        if (opt.toLowerCase() == normalized) return opt;
      }
      return 'Saudável'; // fallback seguro
  }
}

  @override
  void dispose() {
    _identifierController.dispose();
    _nameController.dispose();
    _customSpeciesController.dispose();
    _customBreedController.dispose();
    _weightController.dispose();
    _temperatureController.dispose();
    _productionController.dispose();
    _notesController.dispose();
    _colorController.dispose();
    _motherController.dispose();
    _fatherController.dispose();
    _birthWeightController.dispose();
    super.dispose();
  }

  Future<void> _pickDate(DateTime? current, Function(DateTime) onSelected) async {
    final selected = await showDatePicker(
      context: context,
      initialDate: current ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );
    if (selected != null) {
      onSelected(selected);
      setState(() {}); // Atualiza a UI
    }
  }

  String _formatDate(DateTime? date) {
    if (date == null) return 'Não selecionada';
    return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
  }

  Future<void> _onSubmit() async {
    if (!_formKey.currentState!.validate()) return;
    
    String? species = _selectedSpecies;
    if (_showCustomSpecies) {
      species = _customSpeciesController.text.trim();
      if (species.isEmpty) {
        await showErrorDialog(context, 'Digite a espécie do animal');
        return;
      }
    } else if (_selectedSpecies == null) {
      await showErrorDialog(context, 'Selecione a espécie do animal');
      return;
    }

    setState(() => _isLoading = true);

    try {
      final animalData = {
        'identifier': _identifierController.text.trim(),
        'name': _nameController.text.trim(),
        'species': species!,
        'breed': _showCustomBreed ? _customBreedController.text.trim() : _selectedBreed,
        'farm': _selectedFarm,
        'lot': _selectedLot,
        'gender': _selectedGender,
        'purchaseStatus': _selectedPurchaseStatus,
        'healthStatus': _selectedHealthStatus,
        'weight': _weightController.text.isNotEmpty ? double.tryParse(_weightController.text) : null,
        'temperature': _temperatureController.text.isNotEmpty ? double.tryParse(_temperatureController.text) : null,
        'production': _productionController.text.isNotEmpty ? double.tryParse(_productionController.text) : null,
        'color': _colorController.text.isNotEmpty ? _colorController.text : null,
        'mother': _motherController.text.isNotEmpty ? _motherController.text : null,
        'father': _fatherController.text.isNotEmpty ? _fatherController.text : null,
        'birthWeight': _birthWeightController.text.isNotEmpty ? double.tryParse(_birthWeightController.text) : null,
        'birthDate': _birthDate?.toIso8601String(),
        'acquisitionDate': _acquisitionDate?.toIso8601String(),
        'notes': _notesController.text.isNotEmpty ? _notesController.text : null,
      };

      if (_isEditing && widget.animalId != null) {
        print('DEBUG: Atualizando animal ${widget.animalId}');
        await _service.updateAnimal(widget.token, widget.animalId!, animalData);
      } else {
        print('DEBUG: Criando novo animal');
        await _service.createAnimal(widget.token, animalData,
          identifier: _identifierController.text.trim(),
          name: _nameController.text.trim().isEmpty ? null : _nameController.text.trim(),
          species: species,
          breed: _showCustomBreed ? _customBreedController.text.trim() : _selectedBreed,
          farm: _selectedFarm,
          lot: _selectedLot,
          gender: _selectedGender,
          purchaseStatus: _selectedPurchaseStatus,
          healthStatus: _selectedHealthStatus,
          weight: _weightController.text.isNotEmpty ? double.tryParse(_weightController.text) : null,
          production: _productionController.text.isNotEmpty ? double.tryParse(_productionController.text) : null,
          birthDate: _birthDate,
          temperature: _temperatureController.text.isNotEmpty ? double.tryParse(_temperatureController.text) : null,
          notes: _notesController.text.isNotEmpty ? _notesController.text : null,
        );
      }

      if (!mounted) return;
      
      await showSuccessDialog(context, 
        _isEditing ? 'Animal atualizado com sucesso!' : 'Animal salvo com sucesso!');
      
      if (!mounted) return;
      context.pop(true);
    } catch (e) {
      print('DEBUG: Erro no submit: $e');
      if (!mounted) return;
      await showErrorDialog(context, 'Erro ao ${_isEditing ? 'atualizar' : 'salvar'} animal: $e');
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }
  @override
 // lib/features/animals/presentation/pages/animal_form_page.dart
// Substitua o método build e adicione a lógica de campos somente leitura

@override
Widget build(BuildContext context) {
  final theme = Theme.of(context);
  final isDark = theme.brightness == Brightness.dark;

  return Scaffold(
    backgroundColor: theme.scaffoldBackgroundColor,
    body: Column(
      children: [
        AnimalHeader(
          title: _isEditing ? 'Editar Animal' : 'Novo Animal',
          subtitle: _isEditing ? 'Atualize as informações' : 'Cadastre um novo animal',
          icon: _isEditing ? Icons.edit : Icons.add,
          onBackPressed: () => context.pop(),
        ),
        Expanded(
          child: _isLoading
              ? const Center(child: CircularProgressIndicator())
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // 🏷️ Identificação (SOMENTE LEITURA na edição)
                        _buildSectionCard(
                          title: '🏷️ Identificação',
                          children: [
                            _buildReadOnlyField(
                              label: '# Brinco / Código *',
                              value: _identifierController.text,
                              isReadOnly: _isEditing,
                            ),
                            const SizedBox(height: 12),
                            _buildReadOnlyField(
                              label: 'Nome',
                              value: _nameController.text,
                              isReadOnly: false, // Nome pode ser editado
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),

                        // 🐄 Tipo de Animal (SOMENTE LEITURA na edição)
                        _buildSectionCard(
                          title: '🐄 Tipo de Animal *',
                          children: [
                            if (_isEditing) ...[
                              // Modo visualização - mostrar apenas o valor selecionado
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: isDark ? Colors.grey[700] : Colors.grey[100],
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Row(
                                  children: [
                                    Text(
                                      _getAnimalEmoji(_selectedSpecies ?? ''),
                                      style: const TextStyle(fontSize: 28),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            'Espécie',
                                            style: TextStyle(
                                              fontSize: 12,
                                              color: Colors.grey[600],
                                            ),
                                          ),
                                          Text(
                                            _selectedSpecies ?? 'Não informado',
                                            style: const TextStyle(
                                              fontSize: 16,
                                              fontWeight: FontWeight.w500,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ] else ...[
                              // Modo criação - mostrar grid de seleção
                              GridView.builder(
                                shrinkWrap: true,
                                physics: const NeverScrollableScrollPhysics(),
                                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: 3,
                                  mainAxisSpacing: 8,
                                  crossAxisSpacing: 8,
                                  childAspectRatio: 1,
                                ),
                                itemCount: _speciesOptions.length,
                                itemBuilder: (context, index) {
                                  final option = _speciesOptions[index];
                                  final isSelected = _selectedSpecies == option['name'] && !_showCustomSpecies;
                                  return _buildSpeciesCard(option, isSelected);
                                },
                              ),
                              if (_showCustomSpecies) ...[
                                const SizedBox(height: 12),
                                Row(
                                  children: [
                                    Expanded(
                                      child: TextField(
                                        controller: _customSpeciesController,
                                        decoration: InputDecoration(
                                          hintText: 'Digite a espécie',
                                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                                          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                                        ),
                                        autofocus: true,
                                      ),
                                    ),
                                    IconButton(
                                      icon: const Icon(Icons.close, size: 20),
                                      onPressed: () {
                                        setState(() {
                                          _showCustomSpecies = false;
                                          _customSpeciesController.clear();
                                        });
                                      },
                                    ),
                                  ],
                                ),
                              ],
                            ],
                          ],
                        ),
                        const SizedBox(height: 12),

                        // 🐕 Raça (SOMENTE LEITURA na edição)
                        _buildSectionCard(
                          title: '🐕 Raça',
                          children: [
                            if (_isEditing) ...[
                              _buildReadOnlyField(
                                label: 'Raça',
                                value: _selectedBreed ?? 'Não informado',
                                isReadOnly: true,
                              ),
                            ] else if (_selectedSpecies != null && !_showCustomSpecies && _breedOptions[_selectedSpecies]!.isNotEmpty) ...[
                              if (!_showCustomBreed) ...[
                                DropdownButtonFormField<String>(
                                  decoration: InputDecoration(
                                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                                    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                                  ),
                                  hint: const Text('Selecione a raça'),
                                  value: _selectedBreed,
                                  items: [
                                    ...?_breedOptions[_selectedSpecies]?.map((breed) {
                                      return DropdownMenuItem(value: breed, child: Text(breed));
                                    }),
                                    const DropdownMenuItem(
                                      value: '__custom__',
                                      child: Row(
                                        children: [
                                          Icon(Icons.edit, size: 16),
                                          SizedBox(width: 8),
                                          Text('Digitar outra raça'),
                                        ],
                                      ),
                                    ),
                                  ],
                                  onChanged: (value) {
                                    if (value == '__custom__') {
                                      setState(() {
                                        _showCustomBreed = true;
                                        _selectedBreed = null;
                                      });
                                    } else {
                                      setState(() => _selectedBreed = value);
                                    }
                                  },
                                ),
                              ],
                              if (_showCustomBreed) ...[
                                Row(
                                  children: [
                                    Expanded(
                                      child: TextField(
                                        controller: _customBreedController,
                                        decoration: InputDecoration(
                                          hintText: 'Digite a raça',
                                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                                          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                                        ),
                                        autofocus: true,
                                      ),
                                    ),
                                    IconButton(
                                      icon: const Icon(Icons.close, size: 20),
                                      onPressed: () {
                                        setState(() {
                                          _showCustomBreed = false;
                                          _customBreedController.clear();
                                        });
                                      },
                                    ),
                                  ],
                                ),
                              ],
                            ] else if (_showCustomSpecies) ...[
                              TextField(
                                controller: _customBreedController,
                                decoration: InputDecoration(
                                  hintText: 'Digite a raça',
                                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                                  contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                                ),
                              ),
                            ] else ...[
                              Container(
                                padding: const EdgeInsets.symmetric(vertical: 12),
                                child: const Text('Selecione a espécie primeiro', style: TextStyle(color: Colors.grey)),
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: 12),

                        // 📏 Características Físicas (Peso, temperatura, produção editáveis)
                        _buildSectionCard(
                          title: '📏 Características Físicas',
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: TextFormField(
                                    controller: _weightController,
                                    decoration: InputDecoration(
                                      labelText: 'Peso (kg)',
                                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                                      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                                      suffixText: 'kg',
                                    ),
                                    keyboardType: TextInputType.number,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: _buildReadOnlyField(
                                    label: 'Peso ao nascer (kg)',
                                    value: _birthWeightController.text,
                                    isReadOnly: _isEditing,
                                    suffixText: 'kg',
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                Expanded(
                                  child: TextFormField(
                                    controller: _temperatureController,
                                    decoration: InputDecoration(
                                      labelText: 'Temperatura (°C)',
                                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                                      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                                      suffixText: '°C',
                                    ),
                                    keyboardType: TextInputType.number,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: _buildReadOnlyField(
                                    label: 'Cor',
                                    value: _colorController.text,
                                    isReadOnly: _isEditing,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                Expanded(
                                  child: _buildReadOnlyField(
                                    label: 'Sexo',
                                    value: _selectedGender ?? 'Não informado',
                                    isReadOnly: _isEditing,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: TextFormField(
                                    controller: _productionController,
                                    decoration: InputDecoration(
                                      labelText: 'Produção (L/dia)',
                                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                                      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                                      suffixText: 'L',
                                    ),
                                    keyboardType: TextInputType.number,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),

                        // 👨‍👩‍👧 Genealogia (SOMENTE LEITURA na edição)
                        _buildSectionCard(
                          title: '👨‍👩‍👧 Genealogia',
                          children: [
                            _buildReadOnlyField(
                              label: 'Mãe',
                              value: _motherController.text,
                              isReadOnly: _isEditing,
                            ),
                            const SizedBox(height: 12),
                            _buildReadOnlyField(
                              label: 'Pai',
                              value: _fatherController.text,
                              isReadOnly: _isEditing,
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),

                        // 📅 Datas Importantes (SOMENTE LEITURA na edição)
                        _buildSectionCard(
                          title: '📅 Datas Importantes',
                          children: [
                            _buildReadOnlyDateField(
                              label: 'Data de Nascimento',
                              date: _birthDate,
                              isReadOnly: _isEditing,
                            ),
                            const SizedBox(height: 12),
                            _buildReadOnlyDateField(
                              label: 'Data de Aquisição',
                              date: _acquisitionDate,
                              isReadOnly: _isEditing,
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),

                        // 📍 Localização (Editável)
                        _buildSectionCard(
                          title: '📍 Localização',
                          children: [
                            DropdownButtonFormField<String>(
                              decoration: InputDecoration(
                                border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                                contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                              ),
                              hint: const Text('Fazenda'),
                              value: _selectedFarm,
                              items: _farmOptions.map((f) => DropdownMenuItem(value: f, child: Text(f))).toList(),
                              onChanged: (value) => setState(() => _selectedFarm = value),
                            ),
                            const SizedBox(height: 12),
                            DropdownButtonFormField<String>(
                              decoration: InputDecoration(
                                border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                                contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                              ),
                              hint: const Text('Lote'),
                              value: _selectedLot,
                              items: _lotOptions.map((l) => DropdownMenuItem(value: l, child: Text(l))).toList(),
                              onChanged: (value) => setState(() => _selectedLot = value),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),

                        // 📊 Status (Editável)
                        _buildSectionCard(
                          title: '📊 Status',
                          children: [
                            DropdownButtonFormField<String>(
                              decoration: InputDecoration(
                                border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                                contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                              ),
                              hint: const Text('Situação de compra'),
                              value: _selectedPurchaseStatus,
                              items: _purchaseStatusOptions.map((p) => DropdownMenuItem(value: p, child: Text(p))).toList(),
                              onChanged: (value) => setState(() => _selectedPurchaseStatus = value),
                            ),
                            const SizedBox(height: 12),
                            DropdownButtonFormField<String>(
                              decoration: InputDecoration(
                                border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                                contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                              ),
                              hint: const Text('Status de saúde'),
                              value: _selectedHealthStatus,
                              items: _healthStatusOptions.map((h) => DropdownMenuItem(value: h, child: Text(h))).toList(),
                              onChanged: (value) => setState(() => _selectedHealthStatus = value),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),

                        // 📝 Observações (Editável)
                        _buildSectionCard(
                          title: '📝 Observações',
                          children: [
                            TextFormField(
                              controller: _notesController,
                              minLines: 2,
                              maxLines: 4,
                              decoration: InputDecoration(
                                hintText: 'Informações adicionais...',
                                border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                                contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 24),

                        // Botões
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton(
                                onPressed: () => Navigator.pop(context),
                                style: OutlinedButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(vertical: 12),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                ),
                                child: const Text('Cancelar'),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: ElevatedButton(
                                onPressed: _onSubmit,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppTheme.primaryGreen,
                                  padding: const EdgeInsets.symmetric(vertical: 12),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                ),
                                child: Text(_isEditing ? 'Atualizar Animal' : 'Salvar Animal'),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 32),
                      ],
                    ),
                  ),
                ),
        ),
      ],
    ),
  );
}

// ✅ Widget para campos somente leitura
Widget _buildReadOnlyField({
  required String label,
  required String value,
  required bool isReadOnly,
  String? suffixText,
}) {
  if (isReadOnly && value.isEmpty) {
    value = 'Não informado';
  }
  
  if (isReadOnly) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      decoration: BoxDecoration(
        color: isDark ? Colors.grey[700] : Colors.grey[100],
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: isDark ? Colors.grey[600]! : Colors.grey[300]!,
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[600],
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          if (suffixText != null)
            Text(
              suffixText,
              style: TextStyle(
                color: Colors.grey[500],
              ),
            ),
        ],
      ),
    );
  }
  
  // Modo editável
  return TextFormField(
    controller: TextEditingController(text: value),
    decoration: InputDecoration(
      labelText: label,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      suffixText: suffixText,
    ),
    onChanged: (newValue) {
      // Atualiza o controller correspondente baseado no label
      if (label.contains('Brinco')) {
        _identifierController.text = newValue;
      } else if (label.contains('Nome')) {
        _nameController.text = newValue;
      } else if (label.contains('Peso ao nascer')) {
        _birthWeightController.text = newValue;
      } else if (label.contains('Cor')) {
        _colorController.text = newValue;
      } else if (label.contains('Mãe')) {
        _motherController.text = newValue;
      } else if (label.contains('Pai')) {
        _fatherController.text = newValue;
      }
    },
  );
}

// ✅ Widget para data somente leitura
Widget _buildReadOnlyDateField({
  required String label,
  required DateTime? date,
  required bool isReadOnly,
}) {
  if (isReadOnly) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      decoration: BoxDecoration(
        color: isDark ? Colors.grey[700] : Colors.grey[100],
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: isDark ? Colors.grey[600]! : Colors.grey[300]!,
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[600],
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  _formatDate(date),
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
  
  return Row(
    children: [
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
            const SizedBox(height: 4),
            Text(_formatDate(date)),
          ],
        ),
      ),
      TextButton(
        onPressed: () => _pickDate(date, (newDate) {
          if (label.contains('Nascimento')) {
            setState(() => _birthDate = newDate);
          } else {
            setState(() => _acquisitionDate = newDate);
          }
        }),
        child: const Text('Selecionar'),
      ),
    ],
  );
}

// ✅ Função auxiliar para emoji
String _getAnimalEmoji(String species) {
  switch (species) {
    case 'Bovino': return '🐄';
    case 'Suíno': return '🐷';
    case 'Equino': return '🐴';
    case 'Ovino': return '🐑';
    case 'Caprino': return '🐐';
    case 'Ave': return '🐔';
    default: return '🐾';
  }
}
  Widget _buildSectionCard({required String title, required List<Widget> children}) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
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
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 12),
          ...children,
        ],
      ),
    );
  }

  Widget _buildDateRow(String label, DateTime? date, Function(DateTime) onSelected) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
              const SizedBox(height: 4),
              Text(_formatDate(date)),
            ],
          ),
        ),
        TextButton(
          onPressed: () => _pickDate(date, onSelected),
          child: const Text('Selecionar'),
        ),
      ],
    );
  }

  Widget _buildSpeciesCard(Map<String, dynamic> option, bool isSelected) {
    return InkWell(
      onTap: () {
        setState(() {
          if (option['name'] == 'Outros') {
            _showCustomSpecies = true;
            _selectedSpecies = null;
          } else {
            _selectedSpecies = option['name'];
            _showCustomSpecies = false;
            _selectedBreed = null;
          }
        });
      },
      borderRadius: BorderRadius.circular(12),
      child: Container(
        decoration: BoxDecoration(
          color: isSelected ? AppTheme.primaryGreen.withOpacity(0.1) : Colors.grey[50],
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? AppTheme.primaryGreen : Colors.grey[300]!,
            width: isSelected ? 1.5 : 1,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(option['icon'], style: const TextStyle(fontSize: 28)),
            const SizedBox(height: 4),
            Text(
              option['name'],
              style: TextStyle(
                fontSize: 12,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                color: isSelected ? AppTheme.primaryGreen : Colors.grey[700],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

extension on _AnimalFormPageState {
  void _loadAnimalFromService() {}
}