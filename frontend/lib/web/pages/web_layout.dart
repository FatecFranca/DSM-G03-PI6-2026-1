// lib/web/web_layout.dart
import 'package:agro_diagnostico/core/config/theme.dart';
import 'package:agro_diagnostico/core/session/session_manager.dart';
import 'package:agro_diagnostico/core/theme_provider.dart';
import 'package:agro_diagnostico/web/pages/web_animals_page.dart';
import 'package:agro_diagnostico/web/pages/web_dashboard_page.dart';
import 'package:agro_diagnostico/web/pages/web_analytics_page.dart';
import 'package:agro_diagnostico/web/pages/web_health_page.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'web_login_page.dart';

class WebLayout extends StatefulWidget {
  const WebLayout({super.key, required this.token});

  final String token;

  @override
  State<WebLayout> createState() => _WebLayoutState();
}

class _WebLayoutState extends State<WebLayout> {
  int _selectedIndex = 0;
  
  late final List<Map<String, dynamic>> _menuItems;
  late final List<Widget> _pages;

  @override
  void initState() {
    super.initState();
    
    _menuItems = [
      {'icon': Icons.dashboard, 'label': 'Dashboard', 'index': 0},
      {'icon': Icons.pets, 'label': 'Animais', 'index': 1},
      {'icon': Icons.analytics, 'label': 'Analytics', 'index': 2},
      {'icon': Icons.health_and_safety, 'label': 'Saúde', 'index': 3},
    ];
    
    _pages = [
      WebDashboardPage(token: widget.token),
      WebAnimalsPage(token: widget.token, animalId: '',),
      WebAnalyticsPage(token: widget.token, onRefresh: () {}),
      WebHealthPage(token: widget.token),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF0F172A) : const Color(0xFFF1F5F9),
      body: Row(
        children: [
          // Sidebar
          Container(
            width: 280,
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
                ..._menuItems.map((item) => _buildMenuItem(
                  icon: item['icon'] as IconData,
                  label: item['label'] as String,
                  index: item['index'] as int,
                  isSelected: _selectedIndex == item['index'],
                  isDark: isDark,
                )),
                
                const Spacer(),
                
                // Logout Button
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: ListTile(
                    leading: Icon(
                      Icons.logout,
                      color: isDark ? Colors.grey[400] : Colors.grey[600],
                    ),
                    title: Text(
                      'Sair',
                      style: TextStyle(
                        color: isDark ? Colors.grey[300] : Colors.grey[700],
                      ),
                    ),
                    onTap: () async {
                      await SessionManager.clearToken();
                      if (mounted) {
                        Navigator.of(context).pushReplacement(
                          MaterialPageRoute(builder: (_) => const WebLoginPage()),
                        );
                      }
                    },
                  ),
                ),
                
                // Version
                Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text(
                    'Web Version 1.0.0',
                    style: TextStyle(
                      fontSize: 12,
                      color: isDark ? Colors.grey[600] : Colors.grey[400],
                    ),
                  ),
                ),
              ],
            ),
          ),
          
          // Main Content
          Expanded(
            child: Column(
              children: [
                // Header
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                  decoration: BoxDecoration(
                    color: isDark ? const Color(0xFF1E293B) : Colors.white,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 10,
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Text(
                        _menuItems[_selectedIndex]['label'] as String,
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: isDark ? Colors.white : const Color(0xFF1E293B),
                        ),
                      ),
                      const Spacer(),
                      // Theme Toggle
                      IconButton(
                        onPressed: () {
                          final themeProvider = Provider.of<ThemeProvider>(
                            context,
                            listen: false,
                          );
                          themeProvider.toggleTheme();
                        },
                        icon: Icon(
                          isDark ? Icons.light_mode : Icons.dark_mode,
                          size: 22,
                        ),
                        tooltip: isDark ? 'Modo Claro' : 'Modo Escuro',
                      ),
                      const SizedBox(width: 8),
                      // Profile info
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        child: Row(
                          children: [
                            CircleAvatar(
                              radius: 16,
                              backgroundColor: isDark ? Colors.grey[600] : Colors.grey[300],
                              child: const Icon(Icons.person, size: 16),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'Produtor Rural',
                              style: TextStyle(
                                fontSize: 14,
                                color: isDark ? Colors.white : const Color(0xFF1E293B),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                // Page Content
                Expanded(
                  child: _pages[_selectedIndex],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMenuItem({
    required IconData icon,
    required String label,
    required int index,
    required bool isSelected,
    required bool isDark,
  }) {
    return InkWell(
      onTap: () {
        setState(() {
          _selectedIndex = index;
        });
      },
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
              icon,
              color: isSelected ? AppTheme.primaryGreen : (isDark ? Colors.grey[400] : Colors.grey[600]),
              size: 22,
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                  color: isSelected
                      ? AppTheme.primaryGreen
                      : (isDark ? Colors.grey[300] : Colors.grey[700]),
                ),
              ),
            ),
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