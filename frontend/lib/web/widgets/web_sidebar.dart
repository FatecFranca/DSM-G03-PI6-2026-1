// lib/web/widgets/web_sidebar.dart
import 'package:flutter/material.dart';
import '../../../core/config/theme.dart';

class WebSidebar extends StatelessWidget {
  const WebSidebar({
    super.key,
    required this.selectedIndex,
    required this.onItemSelected,
  });

  final int selectedIndex;
  final Function(int) onItemSelected;

  final List<Map<String, dynamic>> _menuItems = const [
    {'icon': Icons.dashboard, 'label': 'Dashboard', 'index': 0},
    {'icon': Icons.pets, 'label': 'Animais', 'index': 1},
    {'icon': Icons.health_and_safety, 'label': 'Saúde', 'index': 2},
    {'icon': Icons.analytics, 'label': 'Analytics', 'index': 3},
    {'icon': Icons.chat, 'label': 'Chat IA', 'index': 4},
  ];

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      width: 260,
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
          ),
        ],
      ),
      child: Column(
        children: [
          // Logo
          Container(
            padding: const EdgeInsets.symmetric(vertical: 32),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    gradient: AppTheme.primaryGradient,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.agriculture,
                    color: Colors.white,
                    size: 28,
                  ),
                ),
                const SizedBox(width: 12),
                const Text(
                  'AgroTech',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),

          const Divider(height: 1),

          const SizedBox(height: 24),

          // Menu Items
          ..._menuItems.map((item) => _buildMenuItem(item, isDark)),

          const Spacer(),

          // Version
          Padding(
            padding: const EdgeInsets.all(24),
            child: Text(
              'Versão 2.0.0',
              style: TextStyle(
                fontSize: 12,
                color: isDark ? Colors.grey[600] : Colors.grey[400],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMenuItem(Map<String, dynamic> item, bool isDark) {
    final isSelected = selectedIndex == item['index'];

    return InkWell(
      onTap: () => onItemSelected(item['index']),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: isSelected
              ? AppTheme.primaryGreen.withOpacity(0.1)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Icon(
              item['icon'],
              color: isSelected ? AppTheme.primaryGreen : (isDark ? Colors.grey[400] : Colors.grey[600]),
              size: 22,
            ),
            const SizedBox(width: 16),
            Text(
              item['label'],
              style: TextStyle(
                fontSize: 14,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                color: isSelected
                    ? AppTheme.primaryGreen
                    : (isDark ? Colors.grey[300] : Colors.grey[700]),
              ),
            ),
            if (isSelected) const Spacer(),
            if (isSelected)
              Icon(
                Icons.chevron_right,
                size: 18,
                color: AppTheme.primaryGreen,
              ),
          ],
        ),
      ),
    );
  }
}