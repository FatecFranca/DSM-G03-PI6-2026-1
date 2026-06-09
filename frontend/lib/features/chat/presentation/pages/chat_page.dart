import 'package:flutter/material.dart';
import '../../../../core/api_client.dart';
import '../../data/chat_diagnosis_service.dart';

class ChatPage extends StatefulWidget {
  const ChatPage({super.key, this.token});

  final String? token;

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  late final ChatDiagnosisService _service;
  final List<Map<String, dynamic>> _mensagens = [];
  final TextEditingController _mensagemController = TextEditingController();
  final Set<String> _selectedSymptoms = <String>{};
  final Set<String> _excludedSymptoms = <String>{};
  String _initialInput = '';
  List<SymptomQuestion> _questionQueue = [];
  SymptomQuestion? _currentQuestion;
  bool _isLoading = false;
  final List<String> _sugestoes = const [
    'Febre',
    'Diarreia',
    'Tosse',
    'Perda de apetite',
  ];

  @override
  void initState() {
    super.initState();
    _service = ChatDiagnosisService(ApiClient());
  }

  void _enviarMensagem() {
    if (_mensagemController.text.trim().isEmpty || _isLoading) return;

    setState(() {
      _mensagens.add({
        'tipo': 'usuario',
        'texto': _mensagemController.text,
        'hora': DateTime.now(),
      });
      _isLoading = true;
    });

    final pergunta = _mensagemController.text.trim();
    if (_initialInput.isEmpty && !_isQuestionStep) {
      _initialInput = pergunta;
    }
    _mensagemController.clear();
    _processarFluxo(pergunta);
  }

  void _iniciarComSugestao(String sugestao) {
    if (_isLoading) return;
    _mensagemController.text = sugestao;
    _enviarMensagem();
  }

  Future<void> _processarFluxo(String userInput) async {
    try {
      final token = widget.token?.isNotEmpty == true ? widget.token : null;
      setState(() => _isLoading = true);

      if (_questionQueue.isEmpty && _currentQuestion == null) {
        _questionQueue = await _service.getQuestions(token: token);
      }

      _mapInputToSymptoms(userInput);

      if (_currentQuestion == null) {
        _currentQuestion = _getNextQuestion();
      } else if (_isPositiveAnswer(userInput)) {
        _selectedSymptoms.add(_currentQuestion!.key);
        _currentQuestion = _getNextQuestion();
      } else if (_isNegativeAnswer(userInput)) {
        _excludedSymptoms.add(_currentQuestion!.key);
        _currentQuestion = _getNextQuestion();
      } else {
        _addAssistantMessage('Resposta invalida. Use apenas "sim" ou "nao" para continuar.');
        return;
      }

      if (_currentQuestion != null) {
        _addAssistantMessage(_currentQuestion!.question, isQuestion: true);
      } else {
        if (_selectedSymptoms.isEmpty) {
          _addAssistantMessage(
            'Nao consegui identificar sintomas validos ainda. Selecione uma sugestao (ex.: Febre, Diarreia, Tosse) ou descreva melhor.',
          );
          return;
        }
        final suggestions = await _service.diagnose(
          symptoms: _selectedSymptoms.toList(),
          excludedSymptoms: _excludedSymptoms.toList(),
          token: token,
        );
        _addDiagnosisMessage(suggestions);
      }
    } catch (e) {
      _addAssistantMessage(
        'Nao foi possivel concluir o diagnostico agora. Tente novamente em instantes ou escolha um sintoma nas sugestoes.',
      );
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  bool _isPositiveAnswer(String input) {
    const yesWords = {'sim', 's', 'positivo', 'tem', 'apresenta', 'com'};
    return yesWords.contains(input.toLowerCase().trim());
  }

  bool _isNegativeAnswer(String input) {
    const noWords = {'nao', 'não', 'n', 'negativo', 'sem'};
    return noWords.contains(input.toLowerCase().trim());
  }

  bool get _isQuestionStep => _currentQuestion != null;
  bool get _isDiagnosisFinished =>
      _mensagens.any((m) => m['tipo'] == 'ia' && m['diagnostico'] != null);

  SymptomQuestion? _getNextQuestion() {
    if (_questionQueue.isEmpty) {
      return null;
    }
    return _questionQueue.removeAt(0);
  }

  void _mapInputToSymptoms(String input) {
    final text = input.toLowerCase();
    const keywordMap = <String, String>{
      'febre': 'fever',
      'febril': 'fever',
      'temperatura alta': 'fever',
      'quentura': 'fever',
      'diarreia': 'diarrhea',
      'caganeira': 'diarrhea',
      'fezes liquidas': 'diarrhea',
      'fezes moles': 'diarrhea',
      'tosse': 'nasal_discharge',
      'respira': 'nasal_discharge',
      'falta de ar': 'nasal_discharge',
      'ofegante': 'nasal_discharge',
      'secrecao nasal': 'nasal_discharge',
      'coriza': 'nasal_discharge',
      'perda de peso': 'weight_loss',
      'emagreceu': 'weight_loss',
      'magra': 'weight_loss',
      'sem apetite': 'weight_loss',
      'nao come': 'weight_loss',
      'anorexia': 'weight_loss',
    };

    for (final entry in keywordMap.entries) {
      if (text.contains(entry.key)) {
        _selectedSymptoms.add(entry.value);
      }
    }
  }

  void _addAssistantMessage(String text, {bool isQuestion = false}) {
    if (!mounted) return;
    setState(() {
      _mensagens.add({
        'tipo': 'ia',
        'texto': text,
        'hora': DateTime.now(),
        'isQuestion': isQuestion,
      });
    });
  }

  void _addDiagnosisMessage(List<DiagnosisSuggestion> suggestions) {
    if (!mounted) return;

    if (suggestions.isEmpty) {
      _addAssistantMessage('Nenhuma doença compatível encontrada para os sintomas informados.');
      return;
    }

    final principal = suggestions.first;
    final prob = (principal.probability * 100).toStringAsFixed(0);
    final selectedSnapshot = _selectedSymptoms.toList();
    final excludedSnapshot = _excludedSymptoms.toList();
    setState(() {
      _mensagens.add({
        'tipo': 'ia',
        'texto': 'Diagnóstico final calculado pelo algoritmo.',
        'hora': DateTime.now(),
        'diagnostico': '${principal.name} ($prob%)',
        'tratamento': principal.symptoms.isEmpty
            ? 'Consultar protocolo veterinário para ${principal.name}.'
            : 'Sintomas-chave: ${principal.symptoms.join(', ')}',
      });
    });

    _salvarHistoricoDiagnostico(
      suggestions: suggestions,
      finalDiagnosis: principal.name,
      selectedSymptoms: selectedSnapshot,
      excludedSymptoms: excludedSnapshot,
    );

    _selectedSymptoms.clear();
    _excludedSymptoms.clear();
    _questionQueue = [];
    _currentQuestion = null;
  }

  Future<void> _salvarHistoricoDiagnostico({
    required List<DiagnosisSuggestion> suggestions,
    required String finalDiagnosis,
    required List<String> selectedSymptoms,
    required List<String> excludedSymptoms,
  }) async {
    try {
      final token = widget.token?.isNotEmpty == true ? widget.token : null;
      await _service.saveAnalysisHistory(
        initialInput: _initialInput.isEmpty ? 'Sem entrada inicial' : _initialInput,
        selectedSymptoms: selectedSymptoms,
        excludedSymptoms: excludedSymptoms,
        suggestions: suggestions,
        finalDiagnosis: finalDiagnosis,
        chatMessages: _mensagens,
        token: token,
      );
    } catch (_) {
      // histórico é best-effort, não bloqueia o fluxo de chat
    }
  }

  void _iniciarNovoDiagnostico() {
    setState(() {
      _mensagens.clear();
      _selectedSymptoms.clear();
      _excludedSymptoms.clear();
      _initialInput = '';
      _questionQueue = [];
      _currentQuestion = null;
      _isLoading = false;
    });
  }

  Future<void> _mostrarHistoricoChats() async {
    final token = widget.token?.isNotEmpty == true ? widget.token : null;
    final items = await _service.listAnalysisHistory(token: token);
    if (!mounted) return;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => SizedBox(
        height: MediaQuery.of(context).size.height * 0.65,
        child: Column(
          children: [
            const SizedBox(height: 14),
            const Text(
              'Chats Antigos',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: items.isEmpty
                  ? const Center(child: Text('Nenhum histórico encontrado.'))
                  : ListView.separated(
                      itemCount: items.length,
                      separatorBuilder: (_, __) => const Divider(height: 1),
                      itemBuilder: (context, index) {
                        final item = items[index];
                        return ListTile(
                          leading: const Icon(Icons.history),
                          title: Text(item.finalDiagnosis.isEmpty
                              ? 'Diagnóstico sem nome'
                              : item.finalDiagnosis),
                          subtitle: Text(item.initialInput),
                          trailing: Text(
                            '${item.createdAt.day.toString().padLeft(2, '0')}/${item.createdAt.month.toString().padLeft(2, '0')}',
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _mensagemController.dispose();
    super.dispose();
  }

  String _formatHora(DateTime hora) {
    return '${hora.hour.toString().padLeft(2, '0')}:${hora.minute.toString().padLeft(2, '0')}';
  }

  Widget _buildSuggestionChip(String sugestao) {
    return ActionChip(
      label: Text(
        sugestao,
        style: const TextStyle(
          color: Color(0xFF065F46),
          fontWeight: FontWeight.w700,
          fontSize: 13,
        ),
      ),
      backgroundColor: const Color(0xFFD1FAE5),
      side: const BorderSide(color: Color(0xFF10B981), width: 1.2),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      onPressed: _isLoading ? null : () => _iniciarComSugestao(sugestao),
    );
  }

  Widget _buildBinaryAnswerChip({
    required String label,
    required bool isPositive,
  }) {
    return ActionChip(
      label: Text(
        label,
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w700,
        ),
      ),
      backgroundColor: isPositive ? const Color(0xFF10B981) : const Color(0xFF6B7280),
      side: BorderSide(color: isPositive ? const Color(0xFF059669) : const Color(0xFF4B5563)),
      onPressed: _isLoading
          ? null
          : () {
              _mensagemController.text = isPositive ? 'sim' : 'nao';
              _enviarMensagem();
            },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF9FAFB),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.fromLTRB(16, 50, 16, 16),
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
                  child: const Icon(Icons.chat_bubble_outline, color: Colors.white),
                ),
                const SizedBox(width: 10),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Chat de Diagnóstico IA',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 19,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        'Triagem guiada por sintomas',
                        style: TextStyle(color: Colors.white70, fontSize: 12),
                      ),
                    ],
                  ),
                ),
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.14),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: IconButton(
                    onPressed: _mostrarHistoricoChats,
                    icon: const Icon(Icons.history, color: Colors.white),
                    tooltip: 'Histórico',
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: _mensagens.isEmpty
                ? Center(
                    child: Container(
                      margin: const EdgeInsets.symmetric(horizontal: 20),
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0x12000000),
                            blurRadius: 10,
                            offset: Offset(0, 3),
                          ),
                        ],
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.smart_toy_outlined, size: 42, color: Color(0xFF10B981)),
                          const SizedBox(height: 10),
                          const Text(
                            'Digite um sintoma ou escolha uma sugestão',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 15,
                              color: Color(0xFF1F2937),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            alignment: WrapAlignment.center,
                            children: _sugestoes.map(_buildSuggestionChip).toList(),
                          ),
                        ],
                      ),
                    ),
                  )
                : ListView.builder(
                    reverse: true,
                    padding: const EdgeInsets.all(16),
                    itemCount: _mensagens.length + (_isLoading ? 1 : 0),
                    itemBuilder: (context, index) {
                      if (index == 0 && _isLoading) {
                        return const Padding(
                          padding: EdgeInsets.only(bottom: 12),
                          child: Center(child: CircularProgressIndicator()),
                        );
                      }
                      final mensagemIndex = _isLoading ? index - 1 : index;
                      final mensagem = _mensagens.reversed.toList()[mensagemIndex];
                      final isUsuario = mensagem['tipo'] == 'usuario';
                      final hora = mensagem['hora'] as DateTime;
                      return Align(
                        alignment: isUsuario ? Alignment.centerRight : Alignment.centerLeft,
                        child: Container(
                          margin: const EdgeInsets.only(bottom: 10),
                          padding: const EdgeInsets.all(12),
                          constraints: const BoxConstraints(maxWidth: 320),
                          decoration: BoxDecoration(
                            color: isUsuario ? const Color(0xFF10B981) : const Color(0xFFECFDF5),
                            borderRadius: BorderRadius.only(
                              topLeft: const Radius.circular(16),
                              topRight: const Radius.circular(16),
                              bottomLeft: Radius.circular(isUsuario ? 16 : 6),
                              bottomRight: Radius.circular(isUsuario ? 6 : 16),
                            ),
                            border: Border.all(
                              color: isUsuario ? const Color(0xFF10B981) : const Color(0xFFBBF7D0),
                            ),
                            boxShadow: const [
                              BoxShadow(
                                color: Color(0x11000000),
                                blurRadius: 6,
                                offset: Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                mensagem['texto']?.toString() ?? '',
                                style: TextStyle(color: isUsuario ? Colors.white : Colors.black87),
                              ),
                              if (mensagem['diagnostico'] != null) ...[
                                const SizedBox(height: 10),
                                Text(
                                  'Diagnostico: ${mensagem['diagnostico']}',
                                  style: const TextStyle(fontWeight: FontWeight.w700),
                                ),
                                const SizedBox(height: 4),
                                Text('Apoio: ${mensagem['tratamento']}'),
                              ],
                              const SizedBox(height: 6),
                              Text(
                                _formatHora(hora),
                                style: TextStyle(
                                  color: isUsuario ? const Color(0xFFE5E7EB) : const Color(0xFF6B7280),
                                  fontSize: 10,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: const BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Color(0x12000000),
                  blurRadius: 8,
                  offset: Offset(0, -2),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (_mensagens.isNotEmpty) ...[
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: _isQuestionStep
                          ? [
                              _buildBinaryAnswerChip(label: 'Sim', isPositive: true),
                              _buildBinaryAnswerChip(label: 'Nao', isPositive: false),
                            ]
                          : _sugestoes.map(_buildSuggestionChip).toList(),
                    ),
                  ),
                  const SizedBox(height: 10),
                ],
                if (_isDiagnosisFinished && !_isQuestionStep) ...[
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: _isLoading ? null : _iniciarNovoDiagnostico,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF10B981),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      icon: const Icon(Icons.refresh),
                      label: const Text('Iniciar outro diagnostico'),
                    ),
                  ),
                  const SizedBox(height: 10),
                ],
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF3F4F6),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFFD1D5DB)),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _mensagemController,
                          enabled: !_isLoading,
                          decoration: InputDecoration(
                            hintText: _isQuestionStep
                                ? 'Responda com sim ou nao (ou use os botoes)...'
                                : 'Digite sintoma ou responda sim/nao...',
                            hintStyle: const TextStyle(color: Color(0xFF4B5563)),
                            border: InputBorder.none,
                          ),
                          style: const TextStyle(
                            color: Color(0xFF111827),
                            fontWeight: FontWeight.w600,
                          ),
                          onSubmitted: (_) => _enviarMensagem(),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        decoration: BoxDecoration(
                          color: _isLoading ? const Color(0xFF9CA3AF) : const Color(0xFF10B981),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: IconButton(
                          onPressed: _isLoading
                              ? null
                              : () {
                                  final text = _mensagemController.text.trim();
                                  if (_isQuestionStep &&
                                      text.isNotEmpty &&
                                      !_isPositiveAnswer(text) &&
                                      !_isNegativeAnswer(text)) {
                                    _addAssistantMessage(
                                      'Para continuar a triagem, responda somente com "sim" ou "nao".',
                                    );
                                    return;
                                  }
                                  _enviarMensagem();
                                },
                          icon: const Icon(Icons.send, color: Colors.white),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}