import 'package:equatable/equatable.dart';

enum DiseaseStatus { active, recovered, treated }

class Disease extends Equatable {
  final String id;
  final String name;
  final DateTime diagnosedDate;
  final DiseaseStatus status;
  final List<String> symptoms;
  final String? treatment;

  const Disease({
    required this.id,
    required this.name,
    required this.diagnosedDate,
    required this.status,
    required this.symptoms,
    this.treatment,
  });

  @override
  List<Object?> get props =>
      [id, name, diagnosedDate, status, symptoms, treatment];
}