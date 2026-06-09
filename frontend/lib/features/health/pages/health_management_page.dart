// lib/features/health/pages/health_management_page.dart
import 'package:flutter/material.dart';
import '../../../core/api_client.dart';
import '../../../core/config/theme.dart';
import '../../../core/dialogs.dart';
import '../models/health_event.dart';
import '../widgets/calendar_tab.dart';
import '../widgets/history_tab.dart';

class HealthManagementPage extends StatefulWidget {
  const HealthManagementPage({
    super.key,
    required this.token,
    this.initialTab = 0,
  });

  final String token;
  final int initialTab;

  @override
  State<HealthManagementPage> createState() => _HealthManagementPageState();
}

class _HealthManagementPageState extends State<HealthManagementPage>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  late TabController _tabController;
  late final ApiClient _apiClient;
  List<HealthEvent> _allRecords = [];
  bool _isLoading = true;
  String? _errorMessage;

  // Organizar eventos por data para o calendário
  Map<DateTime, List<HealthEvent>> get _eventsByDate {
    final Map<DateTime, List<HealthEvent>> events = {};
    for (var record in _allRecords) {
      final date = record.date;
      final key = DateTime(date.year, date.month, date.day);
      events.putIfAbsent(key, () => []).add(record);
      
      // Adicionar eventos futuros (próxima dose)
      if (record.nextDate != null) {
        final nextKey = DateTime(record.nextDate!.year, record.nextDate!.month, record.nextDate!.day);
        events.putIfAbsent(nextKey, () => []).add(HealthEvent(
          id: '${record.id}_next',
          animal: record.animal,
          type: 'Próxima dose: ${record.type}',
          status: 'Agendado',
          date: record.nextDate!,
          veterinarian: record.veterinarian,
          badge: 'info', animalId: '', title: '', description: '',
        ));
      }
    }
    return events;
  }


  String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _apiClient = ApiClient();
    _tabController = TabController(length: 2, vsync: this, initialIndex: widget.initialTab);
    _loadHealthRecords();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _apiClient.dispose();
    _tabController.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _loadHealthRecords();
    }
  }

  Future<void> _loadHealthRecords() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final response = await _apiClient.getJson('/health-records', token: widget.token);
      final rawList = (response['data'] as List<dynamic>? ?? const []);
      final items = rawList
          .whereType<Map<String, dynamic>>()
          .map(_mapRecordToEvent)
          .toList()
        ..sort((a, b) => b.date.compareTo(a.date));

      if (!mounted) return;
      setState(() {
        _allRecords = items;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _errorMessage = 'Não foi possível carregar o histórico de saúde.';
      });
      await showErrorDialog(
        context,
        'Não foi possível carregar os registros de saúde agora. Tente novamente.',
      );
    }
  }

  HealthEvent _mapRecordToEvent(Map<String, dynamic> json) {
    final type = (json['type'] ?? 'Outro').toString();
    final description = (json['description'] ?? '').toString();
    final lower = '$type $description'.toLowerCase();

    String status;
    String badge;
    if (lower.contains('trat')) {
      status = 'Em tratamento';
      badge = 'warning';
    } else if (lower.contains('vac')) {
      status = 'Concluído';
      badge = 'success';
    } else if (lower.contains('doença') || lower.contains('doenca') || lower.contains('praga')) {
      status = 'Ativo';
      badge = 'danger';
    } else {
      status = 'Registrado';
      badge = 'info';
    }

    final shortTitle = description.trim().isEmpty
        ? type
        : (description.length > 40 ? '${description.substring(0, 40)}...' : description);

    return HealthEvent(
      id: (json['id'] ?? '').toString(),
      animal: (json['animalName'] ?? json['animalIdentifier'] ?? 'Animal').toString(),
      animalId: (json['animalId'] ?? '').toString(),
      type: type,
      title: shortTitle,
      description: description.isEmpty ? 'Ocorrência registrada.' : description,
      status: status,
      date: DateTime.tryParse((json['date'] ?? '').toString()) ?? DateTime.now(),
      badge: badge,
      veterinarian: 'Sistema',
      registeredBy: 'Sistema',
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Column(
        children: [
          // Header igual ao ChatPage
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
                IconButton(
                  icon: const Icon(Icons.arrow_back, color: Colors.white),
                  onPressed: () => Navigator.pop(context),
                ),
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    widget.initialTab == 0 ? Icons.calendar_today : Icons.history,
                    color: Colors.white,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.initialTab == 0 ? 'Calendário' : 'Histórico',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        widget.initialTab == 0 
                          ? 'Acompanhe seus eventos de saúde' 
                          : 'Todas as ocorrências registradas',
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          // Tabs
          Container(
            color: Colors.white,
            child: TabBar(
              controller: _tabController,
              indicatorColor: AppTheme.primaryGreen,
              labelColor: AppTheme.primaryGreen,
              unselectedLabelColor: Colors.grey,
              tabs: const [
                Tab(text: 'Calendário', icon: Icon(Icons.calendar_today)),
                Tab(text: 'Histórico', icon: Icon(Icons.list)),
              ],
            ),
          ),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _errorMessage != null
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.error_outline, size: 56, color: AppTheme.errorRed),
                            const SizedBox(height: 12),
                            Text(_errorMessage!),
                            const SizedBox(height: 12),
                            ElevatedButton(
                              onPressed: _loadHealthRecords,
                              child: const Text('Tentar novamente'),
                            ),
                          ],
                        ),
                      )
                    : TabBarView(
                        controller: _tabController,
                        children: [
                          CalendarTab(
                            events: _eventsByDate,
                            onEventTap: (event) => _showRecordDetails(event),
                          ),
                          HistoryTab(
                            records: _allRecords,
                            onRecordTap: (record) => _showRecordDetails(record),
                          ),
                        ],
                      ),
          ),
        ],
      ),
    );
  }

  void _showRecordDetails(HealthEvent record) {
    final isDeath = record.status == 'Óbito';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Container(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppTheme.primaryGreen.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    Icons.health_and_safety,
                    color: AppTheme.primaryGreen,
                    size: 28,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        record.type,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        'Animal: ${record.animal}',
                        style: TextStyle(color: Colors.grey[600]),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            _buildDetailRow('Data', _formatDate(record.date)),
            if (record.endDate != null && !isDeath)
              _buildDetailRow('Previsão de término', _formatDate(record.endDate!)),
            if (record.nextDate != null)
              _buildDetailRow('Próxima dose', _formatDate(record.nextDate!)),
            _buildDetailRow('Status', record.status),
            if (record.veterinarian != null)
              _buildDetailRow('Veterinário', record.veterinarian!),
            if (record.registeredBy != null)
              _buildDetailRow('Registrado por', record.registeredBy!),
            if (record.treatment != null) ...[
              const SizedBox(height: 12),
              const Text('Tratamento:', style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              Text(record.treatment!),
            ],
            if (record.medication != null) ...[
              const SizedBox(height: 12),
              const Text('Medicação:', style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              Text('${record.medication} ${record.dosage != null ? '(${record.dosage})' : ''}'),
            ],
            if (record.symptoms != null && record.symptoms!.isNotEmpty) ...[
              const SizedBox(height: 12),
              const Text('Sintomas:', style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              Wrap(
                spacing: 8,
                children: record.symptoms!.map((symptom) {
                  return Chip(
                    label: Text(symptom),
                    backgroundColor: AppTheme.primaryGreen.withOpacity(0.1),
                    labelStyle: const TextStyle(fontSize: 12),
                  );
                }).toList(),
              ),
            ],
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primaryGreen,
                ),
                child: const Text('Fechar'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              '$label:',
              style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.grey),
            ),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }
}