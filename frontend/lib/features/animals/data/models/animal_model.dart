import 'package:agro_diagnostico/features/animals/domain/entities/animal.dart';
import 'package:agro_diagnostico/models/app_state.dart' hide Animal;

import '../../../../models/app_state.dart' hide Animal, Disease;
import '../../domain/entities/animal.dart' hide Animal;
import '../../domain/entities/disease.dart' hide Disease;


class AnimalModel extends Animal {
  const AnimalModel({
    required super.id,
    required super.name,
    required super.species,
    required super.breed,
    required super.age,
    required super.status,
    required super.lastCheckup,
    super.diseases,
    super.treatments,
    super.vaccinations,
    super.notes,
  });

  factory AnimalModel.fromJson(Map<String, dynamic> json) {
    return AnimalModel(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      species: json['species'] ?? '',
      breed: json['breed'] ?? '',
      age: json['age']?.toString() ?? '0',
      status: _parseAnimalStatus(json['status'] ?? 'healthy'),
      lastCheckup: json['lastCheckup'] != null 
          ? DateTime.parse(json['lastCheckup']) 
          : DateTime.now(),
      diseases: _parseDiseases(json['diseases']),
      treatments: _parseTreatments(json['treatments']),
      vaccinations: _parseVaccinations(json['vaccinations']),
      notes: List<String>.from(json['notes'] ?? []),
    );
  }

static List<Disease> _parseDiseases(dynamic diseasesJson) {
  if (diseasesJson == null) return [];

  return (diseasesJson as List)
      .map((d) {
        final data = d as Map<String, dynamic>; // 👈 ESSENCIAL

        return Disease(
          id: data['id'] ?? '',
          name: data['name'] ?? '',
          diagnosedDate: data['diagnosedDate'] != null
              ? DateTime.parse(data['diagnosedDate'])
              : DateTime.now(),
        
          treatment: data['treatment'], status: '', symptoms: [],
        );
      })
      .toList();
}
  static List<Treatment> _parseTreatments(dynamic treatmentsJson) {
    if (treatmentsJson == null) return [];
    
    return (treatmentsJson as List)
        .map((t) => Treatment(
              id: t['id'] ?? '',
              medication: t['medication'] ?? '',
              dosage: t['dosage'] ?? '',
              frequency: t['frequency'] ?? '',
              startDate: t['startDate'] != null 
                  ? DateTime.parse(t['startDate']) 
                  : DateTime.now(),
              endDate: t['endDate'] != null 
                  ? DateTime.parse(t['endDate']) 
                  : null,
              status: t['status'] ?? 'active',
            ))
        .toList();
  }

  static List<Vaccination> _parseVaccinations(dynamic vaccinationsJson) {
    if (vaccinationsJson == null) return [];
    
    return (vaccinationsJson as List)
        .map((v) => Vaccination(
              id: v['id'] ?? '',
              name: v['name'] ?? '',
              date: v['date'] != null 
                  ? DateTime.parse(v['date']) 
                  : DateTime.now(),
              nextDue: v['nextDue'] != null 
                  ? DateTime.parse(v['nextDue']) 
                  : DateTime.now().add(const Duration(days: 180)),
            ))
        .toList();
  }

  static AnimalStatus _parseAnimalStatus(String status) {
    switch (status.toLowerCase()) {
      case 'healthy':
        return AnimalStatus.healthy;
      case 'sick':
        return AnimalStatus.sick;
      case 'treatment':
        return AnimalStatus.treatment;
      case 'observation':
        return AnimalStatus.observation;
      default:
        return AnimalStatus.healthy;
    }
  }

  static DiseaseStatus _parseDiseaseStatus(String status) {
    switch (status.toLowerCase()) {
      case 'active':
        return DiseaseStatus.active;
      case 'recovered':
        return DiseaseStatus.recovered;
      case 'treated':
        return DiseaseStatus.treated;
      default:
        return DiseaseStatus.active;
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'species': species,
      'breed': breed,
      'age': age,
      'status': status.toString().split('.').last,
      'lastCheckup': lastCheckup.toIso8601String(),
      'diseases': diseases.map((d) => {
        'id': d.id,
        'name': d.name,
        'diagnosedDate': d.diagnosedDate.toIso8601String(),
        'status': d.status.toString().split('.').last,
        'symptoms': d.symptoms,
        'treatment': d.treatment,
      }).toList(),
      'treatments': treatments.map((t) => {
        'id': t.id,
        'medication': t.medication,
        'dosage': t.dosage,
        'frequency': t.frequency,
        'startDate': t.startDate.toIso8601String(),
        'endDate': t.endDate?.toIso8601String(),
        'status': t.status,
      }).toList(),
      'vaccinations': vaccinations.map((v) => {
        'id': v.id,
        'name': v.name,
        'date': v.date.toIso8601String(),
        'nextDue': v.nextDue.toIso8601String(),
      }).toList(),
      'notes': notes,
    };
  }
}