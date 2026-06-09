import 'package:agro_diagnostico/core/config/theme.dart';
import 'package:agro_diagnostico/features/health/pages/health_management_page.dart';
import 'package:agro_diagnostico/features/home/pages/home_page.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../session/session_manager.dart';

// Páginas principais
import '../../features/animals/presentation/pages/animal_list_page.dart';
import '../../features/animals/presentation/pages/animal_form_page.dart';
import '../../features/animals/presentation/pages/animal_detail_page.dart';
import '../../features/health/pages/health_form_page.dart';
import '../../features/health/pages/health_page.dart'; // HealthHomePage
import '../../features/chat/presentation/pages/chat_page.dart';
import '../../features/analytics/presentation/pages/analytics_page.dart';
import '../../features/settings/pages/settings_page.dart';
import '../../features/auth/pages/login_page.dart';
import '../../features/auth/pages/register_page.dart';

final router = GoRouter(
  initialLocation: '/login',
  routes: [
    GoRoute(
      path: '/login',
      name: 'login',
      builder: (context, state) => const LoginPage(),
    ),
    GoRoute(
      path: '/register',
      name: 'register',
      builder: (context, state) => const RegisterPage(),
    ),
    // Rotas com BottomNavigationBar (usando ShellRoute)
    ShellRoute(
      builder: (context, state, child) {
        return MainNavigationScaffold(child: child);
      },
      routes: [
        // Home
        GoRoute(
          path: '/home',
          name: 'home',
          builder: (context, state) => _RequireAuth(
            builder: (token) => HomePage(token: token),
          ),
        ),

        // Animals List
        GoRoute(
          path: '/animals',
          name: 'animals',
          builder: (context, state) => _RequireAuth(
            builder: (token) => AnimalListPage(token: token),
          ),
        ),

        // New Animal Form
        GoRoute(
          path: '/animals/new',
          name: 'animalForm',
          builder: (context, state) => _RequireAuth(
            builder: (token) => AnimalFormPage(token: token),
          ),
        ),

        // Animal Details
        GoRoute(
          path: '/animals/:id',
          name: 'animalDetail',
          builder: (context, state) {
            final id = state.pathParameters['id']!;
            return _RequireAuth(
              builder: (token) => AnimalDetailPage(
                animalId: id,
                token: token,
              ),
            );
          },
        ),
        GoRoute(
          path: '/animals/edit/:id',
          name: 'animalEdit',
          builder: (context, state) {
            final id = state.pathParameters['id']!;
            final token = state.extra as String;
            return AnimalFormPage(
              token: token,
              animalId: id,
            );
          },
        ),
        // Health Home (página inicial de saúde com menu)
        GoRoute(
          path: '/health',
          name: 'health',
          builder: (context, state) => _RequireAuth(
            builder: (token) => HealthHomePage(token: token),
          ),
        ),

        // Chat/Diagnosis
        GoRoute(
          path: '/chat',
          name: 'chat',
          builder: (context, state) => _RequireAuth(
            builder: (token) => ChatPage(token: token),
          ),
        ),

        // Analytics/Reports
        GoRoute(
          path: '/analytics',
          name: 'analytics',
          builder: (context, state) => _RequireAuth(
            builder: (token) => AnalyticsPage(token: token),
          ),
        ),

        // Settings
        GoRoute(
          path: '/settings',
          name: 'settings',
          builder: (context, state) {
            return _RequireAuth(
              builder: (token) => SettingsPage(token: token),
            );
          },
        ),
      ],
    ),

    // Rotas SEM BottomNavigationBar (páginas que devem abrir em tela cheia)
    // No router.dart, adicione a rota do formulário fora do ShellRoute

// Health Form
    GoRoute(
      path: '/health/form',
      name: 'health-form',
      builder: (context, state) {
        final recordType = state.uri.queryParameters['type'] ?? 'disease';
        return _RequireAuth(
          builder: (token) => HealthFormPage(
            token: token,
            recordType: recordType,
            onRecordAdded: () async {},
            currentUser: null,
          ),
        );
      },
    ),

    // Health Calendar (página de calendário detalhado)
    GoRoute(
      path: '/health/calendar',
      name: 'health-calendar',
      builder: (context, state) {
        return _RequireAuth(
          builder: (token) => HealthManagementPage(token: token, initialTab: 0),
        );
      },
    ),

    // Health History (página de histórico detalhado)
    GoRoute(
      path: '/health/history',
      name: 'health-history',
      builder: (context, state) {
        return _RequireAuth(
          builder: (token) => HealthManagementPage(token: token, initialTab: 1),
        );
      },
    ),
  ],
);

class _RequireAuth extends StatelessWidget {
  const _RequireAuth({required this.builder});

  final Widget Function(String token) builder;

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<String?>(
      future: SessionManager.getToken(),
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Scaffold(body: Center(child: CircularProgressIndicator()));
        }

        final token = snapshot.data;
        if (token == null || token.isEmpty) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (context.mounted) context.go('/login');
          });
          return const Scaffold(body: SizedBox.shrink());
        }

        return builder(token);
      },
    );
  }
}

class MainNavigationScaffold extends StatelessWidget {
  final Widget child;

  const MainNavigationScaffold({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: child,
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        currentIndex: _getCurrentIndex(context),
        onTap: (index) => _onItemTapped(context, index),
        selectedItemColor: AppTheme.primaryColor,
        unselectedItemColor: Colors.grey[600],
        showUnselectedLabels: true,
        backgroundColor: Theme.of(context).brightness == Brightness.light
            ? Colors.white
            : const Color(0xFF1E1E1E),
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.pets),
            label: 'Animals',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.chat),
            label: 'Chat',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.health_and_safety),
            label: 'Health',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.bar_chart),
            label: 'Analytics',
          ),
        ],
      ),
    );
  }

  int _getCurrentIndex(BuildContext context) {
    final location = GoRouterState.of(context).uri.path;

    if (location == '/home') return 0;
    if (location.startsWith('/animals')) return 1;
    if (location.startsWith('/chat')) return 2;
    if (location == '/health') return 3; // Apenas a página inicial do health
    if (location.startsWith('/analytics')) return 4;

    return 0;
  }

  void _onItemTapped(BuildContext context, int index) {
    switch (index) {
      case 0:
        context.go('/home');
        break;
      case 1:
        context.go('/animals');
        break;
      case 2:
        context.go('/chat');
        break;
      case 3:
        context.go('/health');
        break;
      case 4:
        context.go('/analytics');
        break;
    }
  }
}
