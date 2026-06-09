import 'package:flutter/material.dart';
import 'session_manager.dart';

class TokenBuilder extends StatefulWidget {
  final Widget Function(String token) builder;

  const TokenBuilder({super.key, required this.builder});

  @override
  State<TokenBuilder> createState() => _TokenBuilderState();
}

// token_builder.dart
class _TokenBuilderState extends State<TokenBuilder> {
  String? _token; // ← null = ainda carregando

  @override
  void initState() {
    super.initState();
    _loadToken();
  }

  Future<void> _loadToken() async {
    final token = await SessionManager.getToken() ?? '';
    if (mounted) setState(() => _token = token);
  }

  @override
  Widget build(BuildContext context) {
    // ← não renderiza o filho até ter o token
    if (_token == null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }
    return widget.builder(_token!);
  }
}