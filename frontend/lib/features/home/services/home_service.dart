// features/home/services/home_service.dart
import 'dart:convert';
import 'package:agro_diagnostico/core/config/theme.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../models/dashboard_data.dart';

class HomeService {
  final String baseUrl;

  HomeService({required this.baseUrl});

  Future<DashboardData> fetchDashboardData(String token) async {
    try {
      // 1. Buscar todos os animais (GET /animals)
      final animalsResponse = await http.get(
        Uri.parse('$baseUrl/animals'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      int totalAnimals = 0;
      if (animalsResponse.statusCode == 200) {
          final Map<String, dynamic> body = json.decode(animalsResponse.body);
          final List animals = body['data'] ?? [];  // ✅ acessa a chave 'data'
          totalAnimals = animals.length;
        }

      // 2. Buscar histórico de análises (GET /analytics/history)
      final analyticsResponse = await http.get(
        Uri.parse('$baseUrl/analytics/history'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      int activeTreatments = 0;
      List<Occurrence> recentOccurrences = [];

      if (analyticsResponse.statusCode == 200) {
        final List history = json.decode(analyticsResponse.body);
        activeTreatments = history.length;
        
        // Pegar últimas 5 análises
        recentOccurrences = history.take(5).map((item) {
          return Occurrence(
            id: item['id'] ?? DateTime.now().toString(),
            title: item['diagnosis'] ?? 'Análise realizada',
            subtitle: 'Diagnóstico via IA',
            status: 'Concluído',
            date: _formatDate(item['createdAt']),
            veterinarian: 'Sistema IA',
            type: 'analytics',
            icon: Icons.analytics,
            iconColor: AppTheme.primaryGreen,
            statusColor: AppTheme.primaryGreen,
          );
        }).toList();
      }

      // Buscar ocorrências de saúde para alertas
      int alerts = 0;
      
      // Se tiver um animal específico para mostrar, podemos buscar
      // Mas por enquanto, vamos deixar 0

      return DashboardData(
        totalAnimals: totalAnimals,
        activeTreatments: activeTreatments,
        pendingVaccines: 0, // Não tem rota de vacinas ainda
        alerts: alerts,
        recentOccurrences: recentOccurrences,
      );
      
    } catch (e) {
      print('Erro ao buscar dashboard: $e');
      return DashboardData(
        totalAnimals: 0,
        activeTreatments: 0,
        pendingVaccines: 0,
        alerts: 0,
        recentOccurrences: [],
      );
    }
  }

  String _formatDate(dynamic dateValue) {
    if (dateValue == null) return DateTime.now().toString().split(' ')[0];
    try {
      final date = DateTime.parse(dateValue.toString());
      return '${date.day}/${date.month}/${date.year}';
    } catch (e) {
      return DateTime.now().toString().split(' ')[0];
    }
  }
}