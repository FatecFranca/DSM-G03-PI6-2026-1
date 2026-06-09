import 'package:agro_diagnostico/models/app_state.dart';
import 'package:equatable/equatable.dart';
import 'disease.dart' hide Disease;

enum AnimalStatus { healthy, sick, treatment, observation, unknown }

class Animal extends Equatable {
  final String id;
  final String name;
  final String species;
  final String breed;
  final String age;
  final AnimalStatus status;
  final DateTime lastCheckup;
  final List<Disease> diseases;
  final List<Treatment> treatments;
  final List<Vaccination> vaccinations;
  final List<String> notes;

  const Animal({
    required this.id,
    required this.name,
    required this.species,
    required this.breed,
    required this.age,
    required this.status,
    required this.lastCheckup,
    this.diseases = const [],
    this.treatments = const [],
    this.vaccinations = const [],
    this.notes = const [],
  });

  Animal copyWith({
    String? id,
    String? name,
    String? species,
    String? breed,
    String? age,
    AnimalStatus? status,
    DateTime? lastCheckup,
    List<Disease>? diseases,
    List<Treatment>? treatments,
    List<Vaccination>? vaccinations,
    List<String>? notes,
  }) {
    return Animal(
      id: id ?? this.id,
      name: name ?? this.name,
      species: species ?? this.species,
      breed: breed ?? this.breed,
      age: age ?? this.age,
      status: status ?? this.status,
      lastCheckup: lastCheckup ?? this.lastCheckup,
      diseases: diseases ?? this.diseases,
      treatments: treatments ?? this.treatments,
      vaccinations: vaccinations ?? this.vaccinations,
      notes: notes ?? this.notes,
    );
  }

  @override
  List<Object?> get props => [
    id, name, species, breed, age, status, lastCheckup, diseases, treatments, vaccinations, notes
  ];
}