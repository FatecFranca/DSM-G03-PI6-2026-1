// lib/web/widgets/web_quick_actions.dart
import 'package:flutter/material.dart';
import '../../../core/config/theme.dart';
import '../pages/web_animal_form_page.dart';

class WebQuickActions extends StatelessWidget {
  const WebQuickActions({super.key, required this.token});

  final String token;

  final List<Map<String, dynamic>> _actions = const [
    {
      'icon': Icons.pets,
      'label': 'Novo Animal',
      'color': Color(0xFF10b981),
      'route': 'animal',
    },
    {
      'icon': Icons.sick,
      'label': 'Registrar Doença',
      'color': Color(0xFFef4444),
      'route': 'disease',
    },
    {
      'icon': Icons.vaccines,
      'label': 'Vacinação',
      'color': Color(0xFF3b82f6),
      'route': 'vaccination',
    },
    {
      'icon': Icons.analytics,
      'label': 'Relatórios',
      'color': Color(0xFF8b5cf6),
      'route': 'analytics',
    },
  ];

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppTheme.primaryGreen.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(
                    Icons.bolt,
                    color: AppTheme.primaryGreen,
                    size: 18,
                  ),
                ),
                const SizedBox(width: 12),
                const Text(
                  'Ações Rápidas',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            ..._actions.map((action) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: InkWell(
                    onTap: () {
                      _handleNavigation(context, action['route'] as String);
                    },
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: (action['color'] as Color).withOpacity(0.05),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: (action['color'] as Color).withOpacity(0.2),
                        ),
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: (action['color'] as Color).withOpacity(0.1),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Icon(
                              action['icon'],
                              color: action['color'],
                              size: 18,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              action['label'] as String,
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                          Icon(
                            Icons.arrow_forward_ios,
                            size: 14,
                            color: isDark ? Colors.grey[400] : Colors.grey[500],
                          ),
                        ],
                      ),
                    ),
                  ),
                )),
          ],
        ),
      ),
    );
  }

  void _handleNavigation(BuildContext context, String route) {
    switch (route) {
      case 'animal':
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) => WebAnimalFormPage(token: token),
          ),
        );
        break;
      case 'disease':
        // Navegar para página de registro de doença
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Em desenvolvimento')),
        );
        break;
      case 'vaccination':
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Em desenvolvimento')),
        );
        break;
      case 'analytics':
        // Já está na página de analytics
        break;
    }
  }
}