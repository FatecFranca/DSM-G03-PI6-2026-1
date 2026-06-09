
import 'package:dartz/dartz.dart';

import '../../../../core/errors/failure.dart';
import '../../../../core/errors/exceptions.dart';
import '../../domain/entities/animal.dart';
import '../../domain/repositories/animal_repository.dart';
import '../datasources/animal_local_datasource.dart';
import '../models/animal_model.dart';

class AnimalRepositoryImpl implements AnimalRepository {
  final AnimalLocalDataSource localDataSource;

  AnimalRepositoryImpl({required this.localDataSource});

  @override
  Future<Either<Failure, List<Animal>>> getAnimals() async {
    try {
      final animals = await localDataSource.getCachedAnimals();
      return Right(animals);
    } on CacheException catch (e) {
      return Left(CacheFailure(e.message));
    }
  }

  @override
  Future<Either<Failure, Animal>> getAnimalById(String id) async {
    try {
      final animal = await localDataSource.getCachedAnimal(id);
      return Right(animal);
    } on CacheException catch (e) {
      return Left(CacheFailure(e.message));
    }
  }

  @override
  Future<Either<Failure, Animal>> createAnimal(Animal animal) async {
    try {
      final animalModel = AnimalModel(
        id: animal.id,
        name: animal.name,
        species: animal.species,
        breed: animal.breed,
        age: animal.age,
        status: animal.status,
        lastCheckup: animal.lastCheckup,
        diseases: animal.diseases,
        treatments: animal.treatments,
        vaccinations: animal.vaccinations,
        notes: animal.notes,
      );
      
      await localDataSource.cacheAnimal(animalModel);
      return Right(animalModel);
    } on CacheException catch (e) {
      return Left(CacheFailure(e.message));
    }
  }

  @override
  Future<Either<Failure, Animal>> updateAnimal(Animal animal) async {
    try {
      final animalModel = AnimalModel(
        id: animal.id,
        name: animal.name,
        species: animal.species,
        breed: animal.breed,
        age: animal.age,
        status: animal.status,
        lastCheckup: animal.lastCheckup,
        diseases: animal.diseases,
        treatments: animal.treatments,
        vaccinations: animal.vaccinations,
        notes: animal.notes,
      );
      
      await localDataSource.cacheAnimal(animalModel);
      return Right(animalModel);
    } on CacheException catch (e) {
      return Left(CacheFailure(e.message));
    }
  }

  @override
  Future<Either<Failure, void>> deleteAnimal(String id) async {
    try {
      final animals = await localDataSource.getCachedAnimals();
      animals.removeWhere((a) => a.id == id);
      await localDataSource.cacheAnimals(animals);
      return const Right(null);
    } on CacheException catch (e) {
      return Left(CacheFailure(e.message));
    }
  }
}