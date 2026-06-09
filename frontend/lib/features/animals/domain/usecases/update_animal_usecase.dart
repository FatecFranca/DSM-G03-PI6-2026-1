import 'package:dartz/dartz.dart';
import '../../../../core/errors/failure.dart';
import '../entities/animal.dart';
import '../repositories/animal_repository.dart';

class UpdateAnimalUseCase {
  final AnimalRepository repository;

  UpdateAnimalUseCase(this.repository);

  Future<Either<Failure, Animal>> call(Animal animal) {
    return repository.updateAnimal(animal);
  }
}