// lib/features/health/models/health_event.dart
class HealthEvent {
  final String id;
  final String animal;
  final String animalId;
  final String type;
  final String title;
  final String description;
  final String status;
  final DateTime date;
  final DateTime? endDate;
  final DateTime? nextDate;
  final String? veterinarian;
  final String? veterinarianId;
  final String? registeredBy;
  final String? registeredById;
  final String? medication;
  final String? dosage;
  final String badge; // 'success', 'warning', 'info', 'danger'
  final String? treatment;
  final List<String>? symptoms;
  final List<Map<String, dynamic>>? treatmentUpdates;
  final String? deathCause;

  HealthEvent({
    required this.id,
    required this.animal,
    required this.animalId,
    required this.type,
    required this.title,
    required this.description,
    required this.status,
    required this.date,
    required this.badge,
    this.endDate,
    this.nextDate,
    this.veterinarian,
    this.veterinarianId,
    this.registeredBy,
    this.registeredById,
    this.medication,
    this.dosage,
    this.symptoms,
    this.treatmentUpdates,
    this.deathCause,
    this.treatment,
  });

 factory HealthEvent.fromJson(Map<String, dynamic> json) {
  final status = json['status'] ?? 'active';
  final type = json['type'] ?? 'Outro';

  // determina badge baseado em status/tipo
  String badge;
  if (status == 'death') {
    badge = 'danger';
  } else if (status == 'active' || type == 'Doença') {
    badge = 'warning';
  } else if (status == 'completed' || status == 'recovered') {
    badge = 'success';
  } else {
    badge = 'info';
  }

  return HealthEvent(
    id: json['id'] ?? json['_id'] ?? '',
    animal: json['animalName'] ?? json['animal'] ?? '-',
    animalId: json['animalId'] ?? '',
    type: type,
    title: json['title'] ?? type,
    description: json['description'] ?? '',
    status: status,
    date: json['date'] != null ? DateTime.parse(json['date'].toString()) : DateTime.now(),
    endDate: json['endDate'] != null ? DateTime.parse(json['endDate'].toString()) : null,
    nextDate: json['nextDate'] != null ? DateTime.parse(json['nextDate'].toString()) : null,
    veterinarian: json['veterinarian'],
    registeredBy: json['registeredBy'],
    medication: json['medication'],
    dosage: json['dosage'],
    symptoms: json['symptoms'] != null ? List<String>.from(json['symptoms']) : null,
    treatment: json['treatment'],
    deathCause: json['deathCause'],
    badge: badge,
  );
}
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'animalName': animal,
      'animalId': animalId,
      'type': type,
      'title': title,
      'description': description,
      'status': status,
      'date': date.toIso8601String(),
      if (endDate != null) 'endDate': endDate!.toIso8601String(),
      if (nextDate != null) 'nextDate': nextDate!.toIso8601String(),
      if (veterinarian != null) 'veterinarian': veterinarian,
      if (veterinarianId != null) 'veterinarianId': veterinarianId,
      if (registeredBy != null) 'registeredBy': registeredBy,
      if (registeredById != null) 'registeredById': registeredById,
      if (medication != null) 'medication': medication,
      if (dosage != null) 'dosage': dosage,
      if (symptoms != null) 'symptoms': symptoms,
      if (treatmentUpdates != null) 'treatmentUpdates': treatmentUpdates,
      if (deathCause != null) 'deathCause': deathCause,
    };
  }
}

class UpcomingEvent {
  final String id;
  final String title;
  final DateTime date;
  final String time;
  final int animals;
  final String? type;

  UpcomingEvent({
    required this.id,
    required this.title,
    required this.date,
    required this.time,
    required this.animals,
    this.type,
  });

  String get formattedDate {
    return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
  }
}


