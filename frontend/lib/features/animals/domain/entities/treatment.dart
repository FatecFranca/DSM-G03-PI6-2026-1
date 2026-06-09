import 'package:equatable/equatable.dart';

enum TreatmentStatus { active, completed, cancelled }

class Treatment extends Equatable {
  final String id;
  final String medication;
  final String dosage;
  final String frequency;
  final DateTime startDate;
  final TreatmentStatus status;

  const Treatment({
    required this.id,
    required this.medication,
    required this.dosage,
    required this.frequency,
    required this.startDate,
    required this.status,
  });

  @override
  List<Object?> get props =>
      [id, medication, dosage, frequency, startDate, status];
}