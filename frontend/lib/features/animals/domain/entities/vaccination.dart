import 'package:equatable/equatable.dart';

class Vaccination extends Equatable {
  final String id;
  final String name;
  final DateTime date;
  final DateTime nextDue;

  const Vaccination({
    required this.id,
    required this.name,
    required this.date,
    required this.nextDue,
  });

  @override
  List<Object> get props => [id, name, date, nextDue];
}