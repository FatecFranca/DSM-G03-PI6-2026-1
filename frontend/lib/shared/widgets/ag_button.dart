import 'package:flutter/material.dart';

enum AgButtonType { primary, secondary, outline, destructive }

class AgButton extends StatelessWidget {
  final String label;
  final IconData? icon;
  final VoidCallback onPressed;
  final bool isLoading;
  final bool fullWidth;
  final AgButtonType type;

  const AgButton({
    super.key,
    required this.label,
    this.icon,
    required this.onPressed,
    this.isLoading = false,
    this.fullWidth = false,
    this.type = AgButtonType.primary,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    ButtonStyle getStyle() {
      switch (type) {
        case AgButtonType.primary:
          return ElevatedButton.styleFrom(
            backgroundColor: theme.colorScheme.primary,
            foregroundColor: theme.colorScheme.onPrimary,
          );
        case AgButtonType.secondary:
          return ElevatedButton.styleFrom(
            backgroundColor: theme.colorScheme.secondary,
            foregroundColor: theme.colorScheme.onSecondary,
          );
        case AgButtonType.outline:
          return OutlinedButton.styleFrom(
            foregroundColor: theme.colorScheme.primary,
            side: BorderSide(color: theme.colorScheme.primary),
          );
        case AgButtonType.destructive:
          return ElevatedButton.styleFrom(
            backgroundColor: theme.colorScheme.error,
            foregroundColor: theme.colorScheme.onError,
          );
      }
    }

    Widget buildChild() {
      if (isLoading) {
        return SizedBox(
          height: 20,
          width: 20,
          child: CircularProgressIndicator(
            strokeWidth: 2,
            valueColor: AlwaysStoppedAnimation<Color>(
              type == AgButtonType.outline
                  ? theme.colorScheme.primary
                  : theme.colorScheme.onPrimary,
            ),
          ),
        );
      }
      
      if (icon != null) {
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 18),
            const SizedBox(width: 8),
            Text(label),
          ],
        );
      }
      
      return Text(label);
    }

    final button = type == AgButtonType.outline
        ? OutlinedButton(
            onPressed: isLoading ? null : onPressed,
            style: getStyle(),
            child: buildChild(),
          )
        : ElevatedButton(
            onPressed: isLoading ? null : onPressed,
            style: getStyle(),
            child: buildChild(),
          );

    if (fullWidth) {
      return SizedBox(
        width: double.infinity,
        height: 48,
        child: button,
      );
    }

    return button;
  }
}