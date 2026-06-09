// features/home/models/dashboard_data.dart
import 'package:flutter/material.dart';
import '../../../core/config/theme.dart';

class DashboardData {
  final int totalAnimals;
  final int activeTreatments;
  final int pendingVaccines;
  final int alerts;
  final List<Occurrence> recentOccurrences;

  DashboardData({
    required this.totalAnimals,
    required this.activeTreatments,
    required this.pendingVaccines,
    required this.alerts,
    required this.recentOccurrences,
  });
}

class Occurrence {
  final String id;
  final String title;
  final String subtitle;
  final String status;
  final String date;
  final String veterinarian;
  final String? animalId;
  final String type;
  final IconData icon;
  final Color iconColor;
  final Color statusColor;

  Occurrence({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.status,
    required this.date,
    required this.veterinarian,
    this.animalId,
    required this.type,
    required this.icon,
    required this.iconColor,
    required this.statusColor,
  });

  factory Occurrence.fromJson(Map<String, dynamic> json) {
    // Mapear baseado no tipo do registro
    final type = json['type'] ?? 'health';
    
    IconData icon;
    Color iconColor;
    
    switch (type) {
      case 'disease':
      case 'doenca':
        icon = Icons.sick;
        iconColor = AppTheme.errorRed;
        break;
      case 'vaccination':
      case 'vacina':
        icon = Icons.vaccines;
        iconColor = AppTheme.secondaryBlue;
        break;
      case 'examination':
      case 'exame':
        icon = Icons.science;
        iconColor = AppTheme.warningOrange;
        break;
      default:
        icon = Icons.health_and_safety;
        iconColor = AppTheme.primaryGreen;
    }
    
    // Mapear status
    Color statusColor;
    final status = json['status']?.toString().toLowerCase() ?? 'pending';
    switch (status) {
      case 'completed':
      case 'concluido':
      case 'concluído':
        statusColor = AppTheme.primaryGreen;
        break;
      case 'pending':
      case 'pendente':
        statusColor = AppTheme.warningOrange;
        break;
      case 'cancelled':
      case 'cancelado':
        statusColor = Colors.grey;
        break;
      default:
        statusColor = AppTheme.errorRed;
    }
    
    return Occurrence(
      id: json['id'] ?? json['_id'] ?? '',
      title: json['title'] ?? json['description'] ?? 'Registro de Saúde',
      subtitle: json['animalName'] ?? json['animal']?['name'] ?? 'Animal',
      status: _getStatusText(status),
      date: _formatDate(json['createdAt'] ?? json['date']),
      veterinarian: json['veterinarian'] ?? json['doctor'] ?? 'Não informado',
      animalId: json['animalId'] ?? json['animal']?['id'],
      type: type,
      icon: icon,
      iconColor: iconColor,
      statusColor: statusColor,
    );
  }

  static String _getStatusText(String status) {
    switch (status) {
      case 'completed':
      case 'concluido':
      case 'concluído':
        return 'Concluído';
      case 'pending':
      case 'pendente':
        return 'Pendente';
      case 'active':
      case 'ativo':
      case 'em_andamento':
        return 'Em andamento';
      case 'cancelled':
      case 'cancelado':
        return 'Cancelado';
      default:
        return status;
    }
  }

  static String _formatDate(dynamic dateValue) {
    if (dateValue == null) return 'Data não informada';
    
    try {
      if (dateValue is String) {
        final date = DateTime.parse(dateValue);
        return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
      }
    } catch (e) {
      return 'Data inválida';
    }
    return 'Data não informada';
  }
}