import 'package:dartz/dartz.dart';
import '../../../../core/errors/failure.dart';
import '../repositories/animal_repository.dart';

class DeleteAnimalUseCase {
  final AnimalRepository repository;

  DeleteAnimalUseCase(this.repository);

  Future<Either<Failure, void>> call(String id) {
    return repository.deleteAnimal(id);
  }
}