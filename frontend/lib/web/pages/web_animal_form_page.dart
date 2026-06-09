// lib/web/pages/web_animal_form_page.dart
import 'package:flutter/material.dart';
import '../../../core/api_client.dart';
import '../../../core/config/theme.dart';
import '../../../core/dialogs.dart';
import '../services/web_animal_service.dart';

class WebAnimalFormPage extends StatefulWidget {
  const WebAnimalFormPage({
    super.key,
    required this.token,
    this.animalId,
    this.existingAnimal,
  });

  final String token;
  final String? animalId;
  final Map<String, dynamic>? existingAnimal;

  @override
  State<WebAnimalFormPage> createState() => _WebAnimalFormPageState();
}

class _WebAnimalFormPageState extends State<WebAnimalFormPage> {
  late final WebAnimalService _service;
  final _formKey = GlobalKey<FormState>();
  final _identifierController = TextEditingController();
  final _nameController = TextEditingController();
  final _weightController = TextEditingController();
  final _notesController = TextEditingController();
  
  bool _isLoading = false;
  bool _isEditing = false;

  @override
  void initState() {
    super.initState();
    _service = WebAnimalService(ApiClient());
    _isEditing = widget.animalId != null || widget.existingAnimal != null;
    
    if (widget.existingAnimal != null) {
      _loadExistingAnimalData(widget.existingAnimal!);
    }
  }

  void _loadExistingAnimalData(Map<String, dynamic> animal) {
    _identifierController.text = (animal['identifier'] ?? '').toString();
    _nameController.text = (animal['name'] ?? '').toString();
    _weightController.text = (animal['weight'] ?? '').toString();
    _notesController.text = (animal['notes'] ?? '').toString();
  }

  Future<void> _onSubmit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final animalData = {
        'identifier': _identifierController.text.trim(),
        'name': _nameController.text.trim().isEmpty ? null : _nameController.text.trim(),
        'weight': _weightController.text.isNotEmpty ? double.tryParse(_weightController.text) : null,
        'notes': _notesController.text.isNotEmpty ? _notesController.text : null,
      };

      if (_isEditing && widget.animalId != null) {
        await _service.updateAnimal(widget.token, widget.animalId!, animalData);
      } else {
        await _service.createAnimal(widget.token, animalData);
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(_isEditing ? 'Animal atualizado!' : 'Animal criado!'),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pop(context, true);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erro: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  void dispose() {
    _identifierController.dispose();
    _nameController.dispose();
    _weightController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF0F172A) : const Color(0xFFF1F5F9),
      appBar: AppBar(
        title: Text(_isEditing ? 'Editar Animal' : 'Novo Animal'),
        backgroundColor: AppTheme.primaryGreen,
        foregroundColor: Colors.white,
        centerTitle: false,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Container(
                constraints: const BoxConstraints(maxWidth: 600),
                margin: const EdgeInsets.symmetric(horizontal: 50),
                child: Card(
                  elevation: 4,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const Text(
                            'Informações do Animal',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 24),
                          
                          // Identificador
                          TextFormField(
                            controller: _identifierController,
                            decoration: const InputDecoration(
                              labelText: 'Identificador *',
                              hintText: 'Ex: BRC-001',
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.all(Radius.circular(12)),
                              ),
                            ),
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Informe o identificador';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 16),
                          
                          // Nome
                          TextFormField(
                            controller: _nameController,
                            decoration: const InputDecoration(
                              labelText: 'Nome',
                              hintText: 'Nome do animal (opcional)',
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.all(Radius.circular(12)),
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                          
                          // Peso
                          TextFormField(
                            controller: _weightController,
                            decoration: const InputDecoration(
                              labelText: 'Peso (kg)',
                              hintText: 'Peso em quilogramas',
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.all(Radius.circular(12)),
                              ),
                              suffixText: 'kg',
                            ),
                            keyboardType: TextInputType.number,
                          ),
                          const SizedBox(height: 16),
                          
                          // Observações
                          TextFormField(
                            controller: _notesController,
                            maxLines: 3,
                            decoration: const InputDecoration(
                              labelText: 'Observações',
                              hintText: 'Informações adicionais...',
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.all(Radius.circular(12)),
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
                                    padding: const EdgeInsets.symmetric(vertical: 12),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                  ),
                                  child: const Text('Cancelar'),
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: ElevatedButton(
                                  onPressed: _onSubmit,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: AppTheme.primaryGreen,
                                    padding: const EdgeInsets.symmetric(vertical: 12),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                  ),
                                  child: Text(_isEditing ? 'Atualizar' : 'Salvar'),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
    );
  }
}