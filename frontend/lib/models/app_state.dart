import 'package:flutter/material.dart';

class Disease {
  String id;
  String name;
  DateTime diagnosedDate;
  String status; // 'active', 'recovered', 'treated'
  List<String> symptoms;
  String? treatment;

  Disease({
    required this.id,
    required this.name,
    required this.diagnosedDate,
    required this.status,
    required this.symptoms,
    this.treatment,
  });
}

class Treatment {
  String id;
  String medication;
  String dosage;
  String frequency;
  DateTime startDate;
  DateTime? endDate;
  String status; // 'active', 'completed'

  Treatment({
    required this.id,
    required this.medication,
    required this.dosage,
    required this.frequency,
    required this.startDate,
    this.endDate,
    required this.status,
  });
}

class Vaccination {
  String id;
  String name;
  DateTime date;
  DateTime nextDue;

  Vaccination({
    required this.id,
    required this.name,
    required this.date,
    required this.nextDue,
  });
}

class Animal {
  String id;
  String name;
  String species;
  String breed;
  String age;
  String status; // 'healthy', 'sick', 'treatment', 'observation'
  DateTime lastCheckup;
  List<Disease> diseases;
  List<Treatment> treatments;
  List<Vaccination> vaccinations;
  List<String> notes;

  Animal({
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
}

class HealthRecord {
  String id;
  String animalId;
  String animalName;
  String type; // 'disease', 'treatment', 'vaccination', 'checkup'
  String title;
  String description;
  DateTime date;
  String status;
  String? animalImage;

  HealthRecord({
    required this.id,
    required this.animalId,
    required this.animalName,
    required this.type,
    required this.title,
    required this.description,
    required this.date,
    required this.status,
    this.animalImage,
  });
}

class AppState extends ChangeNotifier {
  List<Animal> _animais = [];
  List<HealthRecord> _healthRecords = [];

  List<Animal> get animais => _animais;
  List<HealthRecord> get healthRecords => _healthRecords;

  void addAnimal(Animal animal) {
    _animais.add(animal);
    notifyListeners();
  }

  void addHealthRecord(HealthRecord record) {
    _healthRecords.add(record);
    notifyListeners();
  }
}