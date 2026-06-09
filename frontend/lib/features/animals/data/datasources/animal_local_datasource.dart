import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../core/errors/exceptions.dart';
import '../models/animal_model.dart';

abstract class AnimalLocalDataSource {
  Future<List<AnimalModel>> getCachedAnimals();
  Future<void> cacheAnimals(List<AnimalModel> animals);
  Future<AnimalModel> getCachedAnimal(String id);
  Future<void> cacheAnimal(AnimalModel animal);
}

class AnimalLocalDataSourceImpl implements AnimalLocalDataSource {
  final SharedPreferences sharedPreferences;
  static const String cachedAnimalsKey = 'CACHED_ANIMALS';

  AnimalLocalDataSourceImpl({required this.sharedPreferences});

  @override
  Future<List<AnimalModel>> getCachedAnimals() {
    final jsonString = sharedPreferences.getString(cachedAnimalsKey);
    if (jsonString != null) {
      final List decoded = json.decode(jsonString);
      final animals = decoded.map((item) => AnimalModel.fromJson(item)).toList();
      return Future.value(animals);
    } else {
      throw CacheException('No cached animals found');
    }
  }

  @override
  Future<void> cacheAnimals(List<AnimalModel> animals) {
    final jsonString = json.encode(animals.map((a) => a.toJson()).toList());
    return sharedPreferences.setString(cachedAnimalsKey, jsonString);
  }

  @override
  Future<AnimalModel> getCachedAnimal(String id) async {
    final animals = await getCachedAnimals();
    final animal = animals.firstWhere((a) => a.id == id);
    return animal;
  }

  @override
  Future<void> cacheAnimal(AnimalModel animal) async {
    try {
      final animals = await getCachedAnimals();
      final index = animals.indexWhere((a) => a.id == animal.id);
      if (index != -1) {
        animals[index] = animal;
      } else {
        animals.add(animal);
      }
      await cacheAnimals(animals);
    } on CacheException {
      await cacheAnimals([animal]);
    }
  }
}