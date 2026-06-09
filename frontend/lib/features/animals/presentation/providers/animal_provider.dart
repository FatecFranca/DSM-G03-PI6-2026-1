import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/animal.dart';
import '../../domain/entities/disease.dart'; // Este é o novo
import '../../domain/entities/treatment.dart'; // Este é o novo
import '../../domain/entities/vaccination.dart'; // Este é o novo

// Provider simplificado sem dependências externas
class AnimalListState {
  final List<Animal> animals;
  final bool isLoading;
  final String? error;
  final String? searchQuery;
  final String? filterType;

  AnimalListState({
    required this.animals,
    required this.isLoading,
    this.error,
    this.searchQuery,
    this.filterType,
  });

  AnimalListState copyWith({
    List<Animal>? animals,
    bool? isLoading,
    String? error,
    String? searchQuery,
    String? filterType,
  }) {
    return AnimalListState(
      animals: animals ?? this.animals,
      isLoading: isLoading ?? this.isLoading,
      error: error ?? this.error,
      searchQuery: searchQuery ?? this.searchQuery,
      filterType: filterType ?? this.filterType,
    );
  }
}

class AnimalListNotifier extends StateNotifier<AnimalListState> {
  AnimalListNotifier() : super(AnimalListState(animals: [], isLoading: true)) {
    loadAnimals();
  }

  List<Animal> get filteredAnimals {
    var filtered = state.animals;
    
    if (state.searchQuery != null && state.searchQuery!.isNotEmpty) {
      filtered = filtered.where((a) =>
        a.name.toLowerCase().contains(state.searchQuery!.toLowerCase()) ||
        a.breed.toLowerCase().contains(state.searchQuery!.toLowerCase())
      ).toList();
    }
    
    if (state.filterType != null) {
      filtered = filtered.where((a) => a.species == state.filterType).toList();
    }
    
    return filtered;
  }

  Future<void> loadAnimals() async {
    state = state.copyWith(isLoading: true, error: null);
    
    try {
      state = state.copyWith(
        isLoading: false,
        animals: [],
        error: null,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Erro ao carregar animais: $e',
      );
    }
  }

  void setSearchQuery(String query) {
    state = state.copyWith(searchQuery: query);
  }

  void setFilterType(String? type) {
    state = state.copyWith(filterType: type);
  }

  Future<void> addAnimal(Animal animal) async {
    final newList = List<Animal>.from(state.animals)..add(animal);
    state = state.copyWith(animals: newList);
  }

  Future<void> updateAnimal(Animal animal) async {
    final index = state.animals.indexWhere((a) => a.id == animal.id);
    if (index != -1) {
      final newList = List<Animal>.from(state.animals);
      newList[index] = animal;
      state = state.copyWith(animals: newList);
    }
  }
}

final animalListProvider = StateNotifierProvider<AnimalListNotifier, AnimalListState>((ref) {
  return AnimalListNotifier();
});

// Provider para um animal específico
final animalDetailProvider = FutureProvider.family<Animal, String>((ref, id) async {
  final state = ref.watch(animalListProvider);
  final animal = state.animals.firstWhere((a) => a.id == id);
  return animal;
});

// Providers dos use cases simplificados
final getAnimalsUseCaseProvider = Provider<GetAnimalsUseCase>((ref) {
  return GetAnimalsUseCase(ref.watch(animalListProvider.notifier));
});

final createAnimalUseCaseProvider = Provider<CreateAnimalUseCase>((ref) {
  return CreateAnimalUseCase(ref.watch(animalListProvider.notifier));
});

final updateAnimalUseCaseProvider = Provider<UpdateAnimalUseCase>((ref) {
  return UpdateAnimalUseCase(ref.watch(animalListProvider.notifier));
});

// Use cases simplificados
class GetAnimalsUseCase {
  final AnimalListNotifier notifier;

  GetAnimalsUseCase(this.notifier);

  Future<List<Animal>> call() async {
    return notifier.filteredAnimals;
  }
}

class CreateAnimalUseCase {
  final AnimalListNotifier notifier;

  CreateAnimalUseCase(this.notifier);

  Future<Animal> call(Animal animal) async {
    await notifier.addAnimal(animal);
    return animal;
  }
}

class UpdateAnimalUseCase {
  final AnimalListNotifier notifier;

  UpdateAnimalUseCase(this.notifier);

  Future<Animal> call(Animal animal) async {
    await notifier.updateAnimal(animal);
    return animal;
  }
}