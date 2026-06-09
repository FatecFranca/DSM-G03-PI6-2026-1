// lib/features/health/pages/health_form_page.dart
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/api_client.dart';
import '../../../core/config/theme.dart';
import '../../../core/dialogs.dart';
import '../../animals/presentation/pages/animal_service.dart';
import '../health_service.dart';
import '../models/user.dart';

class HealthFormPage extends StatefulWidget {
  const HealthFormPage({
    super.key,
    required this.token,
    this.animalId,
    required this.recordType,
    required this.onRecordAdded,
    this.currentUser,
  });

  final String token;
  final String? animalId;
  final String recordType;
  final Future<void> Function() onRecordAdded;
  final User? currentUser;

  @override
  State<HealthFormPage> createState() => _HealthFormPageState();
}

class _HealthFormPageState extends State<HealthFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _descriptionController = TextEditingController();
  final _treatmentController = TextEditingController();
  final _medicationController = TextEditingController();
  final _dosageController = TextEditingController();
  final _symptomsController = TextEditingController();
  final _temperatureController = TextEditingController();
  final _weightController = TextEditingController();
  final _notesController = TextEditingController();

  String? _selectedAnimalIdentifier;
  String _type = 'Doença';
  String? _selectedDisease;
  String? _selectedMedication;
  DateTime _date = DateTime.now();
  DateTime? _nextDate;
  DateTime? _endDate;

  bool _hasEndDate = false;
  bool _showCustomDisease = false;
  bool _showCustomMedication = false;

  late final HealthService _service;
  late final AnimalService _animalService;

  List<Map<String, dynamic>> _animais = [];
  bool _loadingAnimais = true;

  final _veterinarianController = TextEditingController();
  final _registeredByController = TextEditingController();

  final List<String> _diseaseOptions = [
    'Febre Aftosa',
    'Mastite',
    'Verminose',
    'Brucelose',
    'Leptospirose',
    'Pneumonia',
    'Dermatite',
    'Clostridiose',
    'Raiva',
  ];

  final List<String> _medicationOptions = [
    'Ivermectina',
    'Penicilina',
    'Oxitetraciclina',
    'Florfenicol',
    'Doxiciclina',
    'Sulfa',
    'Dipirona',
    'Anti-inflamatório',
    'Antibiótico',
  ];

  final List<Map<String, dynamic>> _typeOptions = [
    {'name': 'Doença', 'icon': Icons.sick, 'color': AppTheme.errorRed},
    {
      'name': 'Tratamento',
      'icon': Icons.medical_services,
      'color': AppTheme.warningOrange
    },
    {'name': 'Vacina', 'icon': Icons.vaccines, 'color': AppTheme.secondaryBlue},
    {
      'name': 'Checkup',
      'icon': Icons.health_and_safety,
      'color': AppTheme.primaryGreen
    },
    {'name': 'Óbito', 'icon': Icons.warning, 'color': AppTheme.errorRed},
    {'name': 'Outro', 'icon': Icons.note_add, 'color': Colors.purple},
  ];
  

  @override
  void initState() {
    super.initState();
    _service = HealthService(ApiClient());
    _animalService = AnimalService(ApiClient());
    _type = widget.recordType == 'disease'
        ? 'Doença'
        : widget.recordType == 'treatment'
            ? 'Tratamento'
            : widget.recordType == 'vaccination'
                ? 'Vacina'
                : widget.recordType == 'checkup'
                    ? 'Checkup'
                    : 'Doença';
    _loadAnimais();
  }

  Future<void> _loadAnimais() async {
    setState(() => _loadingAnimais = true);
    try {
      final animais = await _animalService.listAnimals(widget.token);
      setState(() {
        _animais = animais;
        _loadingAnimais = false;
        if (widget.animalId != null) {
          _selectedAnimalIdentifier = widget.animalId;
        }
      });
    } catch (e) {
      setState(() => _loadingAnimais = false);
      if (mounted) {
        await showErrorDialog(context, 'Erro ao carregar animais: $e');
      }
    }
  }

  @override
  void dispose() {
    _descriptionController.dispose();
    _treatmentController.dispose();
    _medicationController.dispose();
    _dosageController.dispose();
    _symptomsController.dispose();
    _temperatureController.dispose();
    _weightController.dispose();
    _notesController.dispose();
    _veterinarianController.dispose();
    _registeredByController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final selected = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(_date.year - 1),
      lastDate: DateTime.now(),
    );
    if (selected != null) {
      setState(() => _date = selected);
    }
  }

  Future<void> _pickNextDate() async {
    final selected = await showDatePicker(
      context: context,
      initialDate: _nextDate ?? DateTime.now().add(const Duration(days: 30)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (selected != null) {
      setState(() => _nextDate = selected);
    }
  }

  Future<void> _pickEndDate() async {
    final selected = await showDatePicker(
      context: context,
      initialDate: _endDate ?? DateTime.now().add(const Duration(days: 7)),
      firstDate: _date,
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (selected != null) {
      setState(() => _endDate = selected);
    }
  }

  Future<void> _onSubmit() async {
  if (!_formKey.currentState!.validate()) return;

  try {
    // description com fallback para nunca ser vazio
    final description = _descriptionController.text.trim().isNotEmpty
        ? _descriptionController.text.trim()
        : (_selectedDisease ?? _selectedMedication ?? _type);

    final data = <String, dynamic>{
      'animalIdentifier': _selectedAnimalIdentifier,
      'type': _type, // ← manda direto, já está em PT
      'description': description,
      'date': _date.toIso8601String(),
    };

    // campos opcionais
    if (_veterinarianController.text.trim().isNotEmpty)
      data['veterinarian'] = _veterinarianController.text.trim();
    if (_registeredByController.text.trim().isNotEmpty)
      data['registeredBy'] = _registeredByController.text.trim();
    else if (widget.currentUser?.name != null)
      data['registeredBy'] = widget.currentUser!.name;
    if (_symptomsController.text.isNotEmpty)
      data['symptoms'] = _symptomsController.text.split(',').map((s) => s.trim()).toList();
    if (_temperatureController.text.isNotEmpty)
      data['temperature'] = double.tryParse(_temperatureController.text);
    if (_weightController.text.isNotEmpty)
      data['weight'] = double.tryParse(_weightController.text);
    if (_notesController.text.isNotEmpty)
      data['notes'] = _notesController.text;
    if (_hasEndDate && _endDate != null && _type != 'Óbito')
      data['endDate'] = _endDate!.toIso8601String();

    switch (_type) {
      case 'Doença':
        data['title'] = _showCustomDisease ? _descriptionController.text : (_selectedDisease ?? 'Doença');
        data['treatment'] = _treatmentController.text;
        data['status'] = 'active';
        break;
      case 'Tratamento':
        data['title'] = _showCustomMedication ? _medicationController.text : (_selectedMedication ?? 'Tratamento');
        data['medication'] = _showCustomMedication ? _medicationController.text : _selectedMedication;
        data['dosage'] = _dosageController.text;
        data['status'] = 'treatment';
        break;
      case 'Vacina':
        data['title'] = _showCustomMedication ? _medicationController.text : (_selectedMedication ?? 'Vacina');
        data['vaccine'] = _showCustomMedication ? _medicationController.text : _selectedMedication;
        if (_nextDate != null) data['nextDate'] = _nextDate!.toIso8601String();
        data['status'] = 'completed';
        break;
      case 'Checkup':
        data['title'] = 'Checkup';
        data['status'] = 'completed';
        break;
      case 'Óbito':
        data['title'] = 'Óbito';
        data['deathCause'] = _descriptionController.text;
        data['status'] = 'death';
        break;
      default:
        data['title'] = 'Outro';
        data['status'] = 'completed';
    }

    print('=== ENVIANDO ===');
    print('animalIdentifier: ${data['animalIdentifier']}');
    print('type: ${data['type']}');
    print('description: ${data['description']}');
    data.forEach((k, v) => print('$k: $v'));

    await _service.createOccurrence(widget.token, data);

    if (!mounted) return;
    await showSuccessDialog(context, 'Ocorrência registrada com sucesso!');
    await widget.onRecordAdded();
    if (!mounted) return;
    context.pop(true);
  } catch (e) {
    if (!mounted) return;
    await showErrorDialog(context, 'Erro ao registrar ocorrência: $e');
  }
}

  String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: _loadingAnimais
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Header com gradiente
                    Container(
                      padding: const EdgeInsets.fromLTRB(30, 50, 30, 16),
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [Color(0xFF10b981), Color(0xFF34d399)],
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
                            child: Icon(
                              _typeOptions.firstWhere(
                                  (t) => t['name'] == _type)['icon'],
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
                                  'Novo Registro',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Text(
                                  'Preencha os dados abaixo',
                                  style: TextStyle(
                                    color: Colors.white70,
                                    fontSize: 14,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.close, color: Colors.white),
                            onPressed: () => Navigator.pop(context),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 24),

                    // Conteúdo
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Column(
                        children: [
                          // Seleção de Animal
                          Card(
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'Animal *',
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  DropdownButtonFormField<String>(
                                    decoration: InputDecoration(
                                      border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      contentPadding:
                                          const EdgeInsets.symmetric(
                                              horizontal: 12, vertical: 12),
                                    ),
                                    hint: const Text('Selecione o animal'),
                                    value: _selectedAnimalIdentifier,
                                    items: _animais.map((animal) {
                                      return DropdownMenuItem<String>(
                                        value: animal['identifier'] ?? animal['_id'], // ← use identifier
                                        child: Text('${animal['name'] ?? ''} (${animal['identifier'] ?? ''})'),
                                      );
                                    }).toList(),
                                    onChanged: (value) {
                                      setState(() => _selectedAnimalIdentifier = value);
                                    },
                                    validator: (value) {
                                      if (value == null)
                                        return 'Selecione um animal';
                                      return null;
                                    },
                                  ),
                                ],
                              ),
                            ),
                          ),

                          const SizedBox(height: 12),

                          // Tipo de Ocorrência
                          GridView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            padding: EdgeInsets.zero, // 👈 MUITO IMPORTANTE
                            itemCount: _typeOptions.length,
                            gridDelegate:
                                const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 3,
                              crossAxisSpacing: 8,
                              mainAxisSpacing: 8,
                              childAspectRatio: 3,
                            ),
                            itemBuilder: (context, index) {
                              final type = _typeOptions[index];
                              final isSelected = _type == type['name'];

                              return InkWell(
                                onTap: () =>
                                    setState(() => _type = type['name']),
                                borderRadius: BorderRadius.circular(12),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 12),
                                  decoration: BoxDecoration(
                                    color: isSelected
                                        ? type['color']
                                        : Colors.grey[100],
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Row(
                                    children: [
                                      Icon(
                                        type['icon'],
                                        size: 18,
                                        color: isSelected
                                            ? Colors.white
                                            : type['color'],
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Text(
                                          type['name'],
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            color: isSelected
                                                ? Colors.white
                                                : type['color'],
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),

                          const SizedBox(height: 12),

                          // Data
                          Card(
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: Row(
                                children: [
                                  const Icon(Icons.calendar_today,
                                      size: 20, color: Colors.grey),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        const Text(
                                          'Data da ocorrência',
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: Colors.grey,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          _formatDate(_date),
                                          style: const TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  TextButton(
                                    onPressed: _pickDate,
                                    child: const Text('Alterar'),
                                  ),
                                ],
                              ),
                            ),
                          ),

                          const SizedBox(height: 12),

                          // Veterinário Responsável
                          Card(
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'Veterinário Responsável',
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  TextField(
                                    controller: _veterinarianController,
                                    decoration: InputDecoration(
                                      hintText: 'Digite o nome do veterinário (opcional)',
                                      border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),

                          const SizedBox(height: 12),

                          // Quem Registrou
                          Card(
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'Registrado por',
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  TextField(
                                    controller: _registeredByController,
                                    decoration: InputDecoration(
                                      hintText: 'Nome de quem registrou (opcional)',
                                      border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),

                          // Campos específicos por tipo
                          if (_type == 'Doença') ...[
                            const SizedBox(height: 12),
                            _buildDiseaseFields(),
                          ],

                          if (_type == 'Tratamento') ...[
                            const SizedBox(height: 12),
                            _buildTreatmentFields(),
                          ],

                          if (_type == 'Vacina') ...[
                            const SizedBox(height: 12),
                            _buildVaccineFields(),
                          ],

                          if (_type == 'Checkup') ...[
                            const SizedBox(height: 12),
                            _buildCheckupFields(),
                          ],

                          if (_type == 'Óbito') ...[
                            const SizedBox(height: 12),
                            _buildDeathFields(),
                          ],

                          if (_type == 'Outro') ...[
                            const SizedBox(height: 12),
                            _buildOtherFields(),
                          ],

                          if ((_type == 'Doença' || _type == 'Tratamento') &&
                              _type != 'Óbito') ...[
                            const SizedBox(height: 12),
                            _buildEndDateField(),
                          ],

                          const SizedBox(height: 12),

                          // Dados Clínicos
                          Card(
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'Dados Clínicos',
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: TextField(
                                          controller: _temperatureController,
                                          decoration: InputDecoration(
                                            labelText: 'Temperatura (°C)',
                                            border: OutlineInputBorder(
                                              borderRadius:
                                                  BorderRadius.circular(8),
                                            ),
                                            contentPadding:
                                                const EdgeInsets.symmetric(
                                                    horizontal: 12,
                                                    vertical: 12),
                                          ),
                                          keyboardType: TextInputType.number,
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: TextField(
                                          controller: _weightController,
                                          decoration: InputDecoration(
                                            labelText: 'Peso (kg)',
                                            border: OutlineInputBorder(
                                              borderRadius:
                                                  BorderRadius.circular(8),
                                            ),
                                            contentPadding:
                                                const EdgeInsets.symmetric(
                                                    horizontal: 12,
                                                    vertical: 12),
                                          ),
                                          keyboardType: TextInputType.number,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),

                          const SizedBox(height: 12),

                          // Observações
                          Card(
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'Observações',
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  TextField(
                                    controller: _notesController,
                                    minLines: 2,
                                    maxLines: 3,
                                    decoration: InputDecoration(
                                      hintText: 'Informações adicionais...',
                                      border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      contentPadding:
                                          const EdgeInsets.symmetric(
                                              horizontal: 12, vertical: 12),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),

                          const SizedBox(height: 24),

                          // Botões
                          Row(
                            children: [
                              Expanded(
                                child: OutlinedButton(
                                  onPressed: () => Navigator.pop(context),
                                  style: OutlinedButton.styleFrom(
                                    padding: const EdgeInsets.symmetric(
                                        vertical: 12),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(8),
                                    ),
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
                                    padding: const EdgeInsets.symmetric(
                                        vertical: 12),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                  ),
                                  child: const Text('Registrar'),
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 32),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildDiseaseFields() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Detalhes da Doença',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 12),
            if (!_showCustomDisease) ...[
              DropdownButtonFormField<String>(
                decoration: InputDecoration(
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                ),
                hint: const Text('Selecione a doença'),
                value: _selectedDisease,
                items: [
                  ..._diseaseOptions
                      .map((d) => DropdownMenuItem(value: d, child: Text(d))),
                  const DropdownMenuItem(
                    value: '__custom__',
                    child: Row(
                      children: [
                        Icon(Icons.edit, size: 16),
                        SizedBox(width: 8),
                        Text('Outra doença'),
                      ],
                    ),
                  ),
                ],
                onChanged: (value) {
                  if (value == '__custom__') {
                    setState(() {
                      _showCustomDisease = true;
                      _selectedDisease = null;
                    });
                  } else {
                    setState(() => _selectedDisease = value);
                  }
                },
              ),
            ],
            if (_showCustomDisease) ...[
              TextField(
                controller: _descriptionController,
                decoration: InputDecoration(
                  hintText: 'Digite o nome da doença',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                  suffixIcon: IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () {
                      setState(() {
                        _showCustomDisease = false;
                        _descriptionController.clear();
                      });
                    },
                  ),
                ),
                autofocus: true,
              ),
            ],
            const SizedBox(height: 12),
            TextField(
              controller: _symptomsController,
              decoration: InputDecoration(
                labelText: 'Sintomas',
                hintText: 'Separe por vírgula (ex: febre, tosse)',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
              ),
              maxLines: 2,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _treatmentController,
              decoration: InputDecoration(
                labelText: 'Tratamento aplicado',
                hintText: 'Descreva o tratamento...',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
              ),
              maxLines: 3,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTreatmentFields() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Detalhes do Tratamento',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 12),
            if (!_showCustomMedication) ...[
              DropdownButtonFormField<String>(
                decoration: InputDecoration(
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                ),
                hint: const Text('Selecione o medicamento'),
                value: _selectedMedication,
                items: [
                  ..._medicationOptions
                      .map((m) => DropdownMenuItem(value: m, child: Text(m))),
                  const DropdownMenuItem(
                    value: '__custom__',
                    child: Row(
                      children: [
                        Icon(Icons.edit, size: 16),
                        SizedBox(width: 8),
                        Text('Outro medicamento'),
                      ],
                    ),
                  ),
                ],
                onChanged: (value) {
                  if (value == '__custom__') {
                    setState(() {
                      _showCustomMedication = true;
                      _selectedMedication = null;
                    });
                  } else {
                    setState(() => _selectedMedication = value);
                  }
                },
              ),
            ],
            if (_showCustomMedication) ...[
              TextField(
                controller: _medicationController,
                decoration: InputDecoration(
                  hintText: 'Digite o nome do medicamento',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                  suffixIcon: IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () {
                      setState(() {
                        _showCustomMedication = false;
                        _medicationController.clear();
                      });
                    },
                  ),
                ),
                autofocus: true,
              ),
            ],
            const SizedBox(height: 12),
            TextField(
              controller: _dosageController,
              decoration: InputDecoration(
                labelText: 'Dosagem',
                hintText: 'Ex: 1ml/50kg',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _descriptionController,
              decoration: InputDecoration(
                labelText: 'Frequência / Observações',
                hintText: 'Ex: A cada 24h por 3 dias',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
              ),
              maxLines: 2,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildVaccineFields() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Detalhes da Vacinação',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 12),
            if (!_showCustomMedication) ...[
              DropdownButtonFormField<String>(
                decoration: InputDecoration(
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                ),
                hint: const Text('Selecione a vacina'),
                value: _selectedMedication,
                items: [
                  ..._medicationOptions
                      .map((m) => DropdownMenuItem(value: m, child: Text(m))),
                  const DropdownMenuItem(
                    value: '__custom__',
                    child: Row(
                      children: [
                        Icon(Icons.edit, size: 16),
                        SizedBox(width: 8),
                        Text('Outra vacina'),
                      ],
                    ),
                  ),
                ],
                onChanged: (value) {
                  if (value == '__custom__') {
                    setState(() {
                      _showCustomMedication = true;
                      _selectedMedication = null;
                    });
                  } else {
                    setState(() => _selectedMedication = value);
                  }
                },
              ),
            ],
            if (_showCustomMedication) ...[
              TextField(
                controller: _medicationController,
                decoration: InputDecoration(
                  hintText: 'Digite o nome da vacina',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                  suffixIcon: IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () {
                      setState(() {
                        _showCustomMedication = false;
                        _medicationController.clear();
                      });
                    },
                  ),
                ),
                autofocus: true,
              ),
            ],
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Data da aplicação',
                          style: TextStyle(fontWeight: FontWeight.w600)),
                      const SizedBox(height: 4),
                      Text(_formatDate(_date)),
                    ],
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Próxima dose',
                          style: TextStyle(fontWeight: FontWeight.w600)),
                      const SizedBox(height: 4),
                      InkWell(
                        onTap: _pickNextDate,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 8),
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.grey[300]!),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                _nextDate != null
                                    ? _formatDate(_nextDate!)
                                    : 'Selecionar data',
                                style: TextStyle(
                                  color: _nextDate != null
                                      ? Colors.black
                                      : Colors.grey,
                                ),
                              ),
                              const Icon(Icons.calendar_today, size: 16),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCheckupFields() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Detalhes do Checkup',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _descriptionController,
              decoration: InputDecoration(
                labelText: 'Descrição',
                hintText: 'Descreva os resultados do checkup...',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
              ),
              maxLines: 4,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDeathFields() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Registro de Óbito',
              style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.errorRed),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _descriptionController,
              decoration: InputDecoration(
                labelText: 'Causa do óbito',
                hintText: 'Descreva a causa do óbito...',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
              ),
              maxLines: 3,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOtherFields() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Detalhes',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _descriptionController,
              decoration: InputDecoration(
                labelText: 'Descrição',
                hintText: 'Descreva a ocorrência...',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
              ),
              maxLines: 4,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEndDateField() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Expanded(
              child: CheckboxListTile(
                title: const Text('Definir data de término'),
                value: _hasEndDate,
                onChanged: (value) {
                  setState(() {
                    _hasEndDate = value ?? false;
                    if (!_hasEndDate) _endDate = null;
                  });
                },
                controlAffinity: ListTileControlAffinity.leading,
                contentPadding: EdgeInsets.zero,
              ),
            ),
            if (_hasEndDate) ...[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Data de término prevista',
                      style:
                          TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
                    ),
                    const SizedBox(height: 4),
                    InkWell(
                      onTap: _pickEndDate,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 10),
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.grey[300]!),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              _endDate != null
                                  ? _formatDate(_endDate!)
                                  : 'Selecionar data',
                              style: TextStyle(
                                color: _endDate != null
                                    ? Colors.black
                                    : Colors.grey,
                              ),
                            ),
                            const Icon(Icons.calendar_today, size: 18),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
