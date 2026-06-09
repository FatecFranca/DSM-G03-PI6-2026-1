
import 'package:agro_diagnostico/web/pages/web_layout.dart';
import 'package:agro_diagnostico/web/pages/web_login_page.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/theme_provider.dart';
import '../core/config/theme.dart';
import '../core/session/session_manager.dart';

class WebApp extends StatelessWidget {
  const WebApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
      ],
      child: Consumer<ThemeProvider>(
        builder: (context, themeProvider, _) {
          return MaterialApp(
            title: 'AgroTech Web',
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: themeProvider.themeMode,
            debugShowCheckedModeBanner: false,
            home: const WebAuthWrapper(),
          );
        },
      ),
    );
  }
}

class WebAuthWrapper extends StatefulWidget {
  const WebAuthWrapper({super.key});

  @override
  State<WebAuthWrapper> createState() => _WebAuthWrapperState();
}

class _WebAuthWrapperState extends State<WebAuthWrapper> {
  Future<String?>? _tokenFuture;

  @override
  void initState() {
    super.initState();
    _tokenFuture = SessionManager.getToken();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<String?>(
      future: _tokenFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Scaffold(body: Center(child: CircularProgressIndicator()));
        }

        final token = snapshot.data;
        if (token == null || token.isEmpty) {
          return const WebLoginPage();
        }

        return WebLayout(token: token);
      },
    );
  }
}