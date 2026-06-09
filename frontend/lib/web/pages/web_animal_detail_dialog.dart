// lib/web/pages/web_animal_detail_dialog.dart
import 'package:flutter/material.dart';
import '../../../core/config/theme.dart';

class WebAnimalDetailDialog extends StatelessWidget {
  const WebAnimalDetailDialog({
    super.key,
    required this.token,
    required this.animal,
    required this.onClose,
  });

  final String token;
  final Map<String, dynamic> animal;
  final VoidCallback onClose;

  String _formatDate(dynamic date) {
    if (date == null) return 'Não informado';
    try {
      final parsedDate = DateTime.parse(date.toString());
      return '${parsedDate.day.toString().padLeft(2, '0')}/${parsedDate.month.toString().padLeft(2, '0')}/${parsedDate.year}';
    } catch (e) {
      return date.toString();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final status = (animal['healthStatus'] ?? animal['status'] ?? 'healthy').toString().toLowerCase();
    final statusText = status == 'healthy' ? 'Saudável' :
                       status == 'treatment' ? 'Em tratamento' :
                       status == 'observation' ? 'Em observação' :
                       status == 'sick' ? 'Doente' :
                       status == 'recovered' ? 'Recuperado' : 'Saudável';
    final statusColor = status == 'healthy' || status == 'recovered' ? Colors.green :
                        status == 'treatment' ? Colors.orange :
                        status == 'observation' ? Colors.blue : Colors.red;

    return Container(
      width: 500,
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppTheme.primaryGreen.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.pets,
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
                      animal['name'] ?? 'Sem nome',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      'ID: ${animal['identifier'] ?? '-'}',
                      style: TextStyle(
                        fontSize: 13,
                        color: isDark ? Colors.grey[400] : Colors.grey[600],
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: statusColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: statusColor),
                ),
                child: Text(
                  statusText,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: statusColor,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          
          // Informações
          _buildInfoRow('Espécie', animal['species'] ?? '-'),
          _buildInfoRow('Raça', animal['breed'] ?? '-'),
          _buildInfoRow('Sexo', animal['gender'] ?? '-'),
          _buildInfoRow('Cor', animal['color'] ?? '-'),
          const Divider(height: 24),
          _buildInfoRow('Peso', animal['weight'] != null ? '${animal['weight']} kg' : '-'),
          _buildInfoRow('Peso ao nascer', animal['birthWeight'] != null ? '${animal['birthWeight']} kg' : '-'),
          _buildInfoRow('Temperatura', animal['temperature'] != null ? '${animal['temperature']} °C' : '-'),
          _buildInfoRow('Produção', animal['production'] != null ? '${animal['production']} L/dia' : '-'),
          const Divider(height: 24),
          _buildInfoRow('Mãe', animal['mother'] ?? '-'),
          _buildInfoRow('Pai', animal['father'] ?? '-'),
          const Divider(height: 24),
          _buildInfoRow('Data Nascimento', _formatDate(animal['birthDate'])),
          _buildInfoRow('Data Aquisição', _formatDate(animal['acquisitionDate'])),
          _buildInfoRow('Fazenda', animal['farm'] ?? '-'),
          _buildInfoRow('Lote', animal['lot'] ?? '-'),
          
          if (animal['notes'] != null && animal['notes'].toString().isNotEmpty) ...[
            const Divider(height: 24),
            const Text(
              'Observações:',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
            ),
            const SizedBox(height: 8),
            Text(
              animal['notes'].toString(),
              style: TextStyle(
                fontSize: 13,
                color: isDark ? Colors.grey[300] : Colors.grey[700],
              ),
            ),
          ],
          
          const SizedBox(height: 24),
          
          // Botão fechar
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: onClose,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primaryGreen,
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text('Fechar'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    
    
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 110,
            child: Text(
              '$label:',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                fontSize: 13,
              ),
            ),
          ),
        ],
      ),
    );
  }
}