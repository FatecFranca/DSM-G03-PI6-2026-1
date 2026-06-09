import 'package:flutter/material.dart';

class AgScaffold extends StatelessWidget {
  final Widget? body;
  final String? title;
  final List<Widget>? actions;
  final Widget? floatingActionButton;
  final bool isLoading;
  final String? emptyMessage;
  final VoidCallback? onRefresh;
  final Widget? bottomNavigationBar;

  const AgScaffold({
    super.key,
    this.body,
    this.title,
    this.actions,
    this.floatingActionButton,
    this.isLoading = false,
    this.emptyMessage,
    this.onRefresh,
    this.bottomNavigationBar,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: title != null
          ? AppBar(
              title: Text(title!),
              actions: actions,
            )
          : null,
      body: Stack(
        children: [
          // Conteúdo principal
          if (isLoading)
            const Center(child: CircularProgressIndicator())
          else if (body == null && emptyMessage != null)
            Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.inbox,
                    size: 80,
                    color: Colors.grey[400],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    emptyMessage!,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: Colors.grey[600],
                    ),
                  ),
                  if (onRefresh != null) ...[
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: onRefresh,
                      child: const Text('Tentar novamente'),
                    ),
                  ],
                ],
              ),
            )
          else
            RefreshIndicator(
              onRefresh: () async => onRefresh?.call(),
              child: body!,
            ),
        ],
      ),
      floatingActionButton: floatingActionButton,
      bottomNavigationBar: bottomNavigationBar,
    );
  }
}