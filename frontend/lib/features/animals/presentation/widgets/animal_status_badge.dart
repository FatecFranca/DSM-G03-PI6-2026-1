import 'package:flutter/material.dart';
import '../../domain/entities/animal.dart';

class AnimalStatusBadge extends StatelessWidget {
  final AnimalStatus status;

  const AnimalStatusBadge({super.key, required this.status});

  Color getStatusColor() {
    switch (status) {
      case AnimalStatus.healthy:
        return const Color(0xFF2E7D32);
      case AnimalStatus.sick:
        return const Color(0xFFB00020);
      case AnimalStatus.treatment:
        return const Color(0xFFF9A825);
      case AnimalStatus.observation:
        return const Color(0xFF0288D1);
      case AnimalStatus.unknown:
        // TODO: Handle this case.
        throw UnimplementedError();
    }
  }

  String getStatusIcon() {
    switch (status) {
      case AnimalStatus.healthy:
        return '✓';
      case AnimalStatus.sick:
        return '⚠';
      case AnimalStatus.treatment:
        return '💊';
      case AnimalStatus.observation:
        return '👁';
      case AnimalStatus.unknown:
        // TODO: Handle this case.
        throw UnimplementedError();
    }
  }

  String getStatusText() {
    switch (status) {
      case AnimalStatus.healthy:
        return 'Saudável';
      case AnimalStatus.sick:
        return 'Doente';
      case AnimalStatus.treatment:
        return 'Tratamento';
      case AnimalStatus.observation:
        return 'Observação';
      case AnimalStatus.unknown:
        // TODO: Handle this case.
        throw UnimplementedError();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: getStatusColor().withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            getStatusIcon(),
            style: TextStyle(
              fontSize: 12,
              color: getStatusColor(),
            ),
          ),
          const SizedBox(width: 4),
          Text(
            getStatusText(),
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: getStatusColor(),
            ),
          ),
        ],
      ),
    );
  }
}