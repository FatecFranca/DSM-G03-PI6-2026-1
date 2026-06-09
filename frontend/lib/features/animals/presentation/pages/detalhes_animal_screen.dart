import 'package:agro_diagnostico/models/app_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../shared/widgets/ag_button.dart';
import '../../../../shared/widgets/ag_dialog.dart';
import '../../../../shared/widgets/ag_scaffold.dart';
import '../providers/animal_provider.dart';
import '../widgets/animal_status_badge.dart';
import '../../domain/entities/animal.dart' hide Animal;
import '../../domain/entities/disease.dart' hide Disease;
import 'package:agro_diagnostico/models/app_state.dart';

class DetalhesAnimalScreen extends ConsumerWidget {
  final String animalId;

  const DetalhesAnimalScreen({super.key, required this.animalId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final animalAsync = ref.watch(animalDetailProvider(animalId));
    final theme = Theme.of(context);

    return AgScaffold(
      title: 'Detalhes do Animal',
      isLoading: animalAsync.isLoading,
      onRefresh: () => ref.refresh(animalDetailProvider(animalId)),
      body: animalAsync.when(
        data: (animal) => _buildContent(context, ref, animal as Animal),
        error: (error, stack) => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.error_outline,
                  size: 64, color: theme.colorScheme.error),
              const SizedBox(height: 16),
              Text(
                'Erro ao carregar animal',
                style: theme.textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              Text(
                error.toString(),
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: Colors.grey[600],
                ),
              ),
              const SizedBox(height: 16),
              AgButton(
                label: 'Tentar novamente',
                onPressed: () => ref.refresh(animalDetailProvider(animalId)),
              ),
            ],
          ),
        ),
        loading: () => const SizedBox(),
      ),
    );
  }

  Widget _buildContent(BuildContext context, WidgetRef ref, Animal animal) {
    final theme = Theme.of(context);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Status de Saúde
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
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
                Text(
                  'Status de Saúde',
                  style: theme.textTheme.titleMedium,
                ),
                const SizedBox(height: 12),
                AnimalStatusBadge(
                  status: AnimalStatus.values.firstWhere(
                    (e) => e.name == animal.status,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'Última consulta: ${_formatDate(animal.lastCheckup)}',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Informações Básicas
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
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
                Text(
                  'Informações',
                  style: theme.textTheme.titleMedium,
                ),
                const SizedBox(height: 12),
                _buildInfoRow('ID', animal.id),
                _buildInfoRow('Espécie', animal.species),
                _buildInfoRow('Raça', animal.breed),
                _buildInfoRow('Idade', '${animal.age} anos'),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Histórico de Doenças
          _buildDiseasesCard(context, ref, animal),
          const SizedBox(height: 16),

          // Tratamentos
          _buildTreatmentsCard(context, ref, animal),
          const SizedBox(height: 16),

          // Vacinações
          _buildVaccinationsCard(context, ref, animal),
          const SizedBox(height: 16),

          // Observações
          if (animal.notes.isNotEmpty) _buildNotesCard(context, animal),
          const SizedBox(height: 16),

          // Botões de Ação
          _buildActionButtons(context, ref, animal),
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(color: Colors.grey),
          ),
          Text(
            value,
            style: const TextStyle(fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }

  Widget _buildDiseasesCard(
      BuildContext context, WidgetRef ref, Animal animal) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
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
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Histórico de Doenças',
                style: theme.textTheme.titleMedium,
              ),
              IconButton(
                icon: const Icon(Icons.add, color: Color(0xFF2E7D32)),
                onPressed: () => _registrarDoenca(context, ref, animal),
              ),
            ],
          ),
          if (animal.diseases.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 20),
              child: Center(
                child: Text(
                  'Nenhuma doença registrada',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: Colors.grey[500],
                  ),
                ),
              ),
            )
          else
            ...animal.diseases
                .map((disease) => _buildDiseaseItem(disease))
                .toList(),
        ],
      ),
    );
  }

  Widget _buildDiseaseItem(Disease disease) {
    Color getStatusColor() {
      switch (disease.status) {
        case DiseaseStatus.recovered:
          return const Color(0xFF2E7D32);
        case DiseaseStatus.active:
          return const Color(0xFFB00020);
        case DiseaseStatus.treated:
          return const Color(0xFF0288D1);
        default:
          return Colors.grey; // 👈 ESSENCIAL
      }
    }

    String getStatusText() {
      switch (disease.status) {
        case DiseaseStatus.recovered:
          return 'Recuperado';
        case DiseaseStatus.active:
          return 'Ativo';
        case DiseaseStatus.treated:
          return 'Tratado';
        default:
          return 'Desconhecido';
      }
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade200),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                disease.name,
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 15,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: getStatusColor().withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  getStatusText(),
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: getStatusColor(),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            _formatDate(disease.diagnosedDate),
            style: const TextStyle(fontSize: 12, color: Colors.grey),
          ),
          const SizedBox(height: 8),
          const Text(
            'Sintomas:',
            style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 4),
          ...disease.symptoms
              .map((symptom) => Padding(
                    padding: const EdgeInsets.only(left: 8, bottom: 2),
                    child: Row(
                      children: [
                        const Text('• ',
                            style: TextStyle(color: Color(0xFF2E7D32))),
                        Expanded(
                          child: Text(
                            symptom,
                            style: const TextStyle(
                                fontSize: 13, color: Colors.grey),
                          ),
                        ),
                      ],
                    ),
                  ))
              .toList(),
          if (disease.treatment != null) ...[
            const SizedBox(height: 8),
            Text(
              'Tratamento: ${disease.treatment}',
              style: const TextStyle(fontSize: 13, color: Colors.grey),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildTreatmentsCard(
      BuildContext context, WidgetRef ref, Animal animal) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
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
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Tratamentos',
                style: theme.textTheme.titleMedium,
              ),
              IconButton(
                icon: const Icon(Icons.add, color: Color(0xFF2E7D32)),
                onPressed: () => _registrarTratamento(context, ref, animal),
              ),
            ],
          ),
          if (animal.treatments.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 20),
              child: Center(
                child: Text(
                  'Nenhum tratamento registrado',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: Colors.grey[500],
                  ),
                ),
              ),
            )
          else
            ...animal.treatments
                .map((treatment) => _buildTreatmentItem(treatment))
                .toList(),
        ],
      ),
    );
  }

  Widget _buildTreatmentItem(Treatment treatment) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade200),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                treatment.medication,
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 15,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: treatment.status == 'active'
                      ? Colors.blue.withOpacity(0.1)
                      : Colors.grey.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  treatment.status == 'active' ? 'Ativo' : 'Concluído',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: treatment.status == 'active'
                        ? Colors.blue
                        : Colors.grey,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Dosagem: ${treatment.dosage}',
            style: const TextStyle(fontSize: 13, color: Colors.grey),
          ),
          Text(
            'Frequência: ${treatment.frequency}',
            style: const TextStyle(fontSize: 13, color: Colors.grey),
          ),
          Text(
            'Início: ${_formatDate(treatment.startDate)}',
            style: const TextStyle(fontSize: 13, color: Colors.grey),
          ),
          if (treatment.endDate != null)
            Text(
              'Fim: ${_formatDate(treatment.endDate!)}',
              style: const TextStyle(fontSize: 13, color: Colors.grey),
            ),
        ],
      ),
    );
  }

  Widget _buildVaccinationsCard(
      BuildContext context, WidgetRef ref, Animal animal) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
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
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Vacinações',
                style: theme.textTheme.titleMedium,
              ),
              IconButton(
                icon: const Icon(Icons.add, color: Color(0xFF2E7D32)),
                onPressed: () => _registrarVacinacao(context, ref, animal),
              ),
            ],
          ),
          if (animal.vaccinations.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 20),
              child: Center(
                child: Text(
                  'Nenhuma vacinação registrada',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: Colors.grey[500],
                  ),
                ),
              ),
            )
          else
            ...animal.vaccinations
                .map((vacc) => _buildVaccinationItem(vacc))
                .toList(),
        ],
      ),
    );
  }

  Widget _buildVaccinationItem(Vaccination vacc) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: Colors.grey.shade200)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  vacc.name,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                Text(
                  'Aplicada: ${_formatDate(vacc.date)}',
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              const Text(
                'Próxima:',
                style: TextStyle(fontSize: 12, color: Colors.grey),
              ),
              Text(
                _formatDate(vacc.nextDue),
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: vacc.nextDue.isBefore(DateTime.now())
                      ? const Color(0xFFB00020)
                      : const Color(0xFF2E7D32),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildNotesCard(BuildContext context, Animal animal) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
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
          Text(
            'Observações',
            style: theme.textTheme.titleMedium,
          ),
          const SizedBox(height: 12),
          ...animal.notes
              .map((note) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('• ',
                            style: TextStyle(
                                color: Color(0xFF2E7D32), fontSize: 16)),
                        Expanded(child: Text(note)),
                      ],
                    ),
                  ))
              .toList(),
        ],
      ),
    );
  }

  Widget _buildActionButtons(
      BuildContext context, WidgetRef ref, Animal animal) {
    return Column(
      children: [
        AgButton(
          label: 'Registrar Doença',
          onPressed: () => _registrarDoenca(context, ref, animal),
          fullWidth: true,
          type: AgButtonType.primary,
        ),
        const SizedBox(height: 12),
        AgButton(
          label: 'Registrar Tratamento',
          onPressed: () => _registrarTratamento(context, ref, animal),
          fullWidth: true,
          type: AgButtonType.secondary,
        ),
        const SizedBox(height: 12),
        AgButton(
          label: 'Adicionar Observação',
          onPressed: () => _adicionarObservacao(context, ref, animal),
          fullWidth: true,
          type: AgButtonType.outline,
        ),
      ],
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
  }

  void _registrarDoenca(BuildContext context, WidgetRef ref, Animal animal) {
    final doencas = [
      'Febre Aftosa',
      'Mastite',
      'Verminose',
      'Brucelose',
      'Leptospirose',
      'Raiva',
      'Clostridiose',
      'Pneumonia',
    ];

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Registrar Doença'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DropdownButtonFormField<String>(
              decoration: const InputDecoration(
                labelText: 'Doença',
                border: OutlineInputBorder(),
              ),
              items: doencas
                  .map((d) => DropdownMenuItem(
                        value: d,
                        child: Text(d),
                      ))
                  .toList(),
              onChanged: (value) {},
            ),
            const SizedBox(height: 12),
            const TextField(
              decoration: InputDecoration(
                labelText: 'Sintomas',
                border: OutlineInputBorder(),
                hintText: 'Separe por vírgula',
              ),
              maxLines: 2,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              AgDialog.showSuccess(
                context,
                message: 'Doença registrada com sucesso!',
              );
            },
            child: const Text('Salvar'),
          ),
        ],
      ),
    );
  }

  void _registrarTratamento(
      BuildContext context, WidgetRef ref, Animal animal) {
    final medicamentos = [
      'Ivermectina',
      'Penicilina',
      'Oxitetraciclina',
      'Florfenicol',
      'Doxiciclina',
      'Sulfa',
      'Dipirona',
      'Anti-inflamatório',
    ];

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Registrar Tratamento'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DropdownButtonFormField<String>(
              decoration: const InputDecoration(
                labelText: 'Medicamento',
                border: OutlineInputBorder(),
              ),
              items: medicamentos
                  .map((m) => DropdownMenuItem(
                        value: m,
                        child: Text(m),
                      ))
                  .toList(),
              onChanged: (value) {},
            ),
            const SizedBox(height: 12),
            const TextField(
              decoration: InputDecoration(
                labelText: 'Dosagem',
                border: OutlineInputBorder(),
                hintText: 'Ex: 1ml/50kg',
              ),
            ),
            const SizedBox(height: 12),
            const TextField(
              decoration: InputDecoration(
                labelText: 'Frequência',
                border: OutlineInputBorder(),
                hintText: 'Ex: A cada 24h por 3 dias',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              AgDialog.showSuccess(
                context,
                message: 'Tratamento registrado com sucesso!',
              );
            },
            child: const Text('Salvar'),
          ),
        ],
      ),
    );
  }

  void _registrarVacinacao(BuildContext context, WidgetRef ref, Animal animal) {
    final vacinas = [
      'Febre Aftosa',
      'Brucelose',
      'Raiva',
      'Clostridioses',
      'Leptospirose',
      'Peste Suína',
      'Newcastle',
    ];

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Registrar Vacinação'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DropdownButtonFormField<String>(
              decoration: const InputDecoration(
                labelText: 'Vacina',
                border: OutlineInputBorder(),
              ),
              items: vacinas
                  .map((v) => DropdownMenuItem(
                        value: v,
                        child: Text(v),
                      ))
                  .toList(),
              onChanged: (value) {},
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              AgDialog.showSuccess(
                context,
                message: 'Vacinação registrada com sucesso!',
              );
            },
            child: const Text('Salvar'),
          ),
        ],
      ),
    );
  }

  void _adicionarObservacao(
      BuildContext context, WidgetRef ref, Animal animal) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Adicionar Observação'),
        content: const TextField(
          decoration: InputDecoration(
            hintText: 'Digite sua observação...',
            border: OutlineInputBorder(),
          ),
          maxLines: 3,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              AgDialog.showSuccess(
                context,
                message: 'Observação adicionada!',
              );
            },
            child: const Text('Salvar'),
          ),
        ],
      ),
    );
  }
}

