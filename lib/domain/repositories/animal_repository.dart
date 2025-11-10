import '../entities/animal.dart';

abstract class AnimalRepository {
  Future<List<Animal>> getAllAnimals();
  Future<Animal> getAnimalById(String id);
  Future<List<Animal>> getAnimalsByType(AnimalType type);
  Future<List<Animal>> getAnimalsByStatus(AnimalStatus status);
  Future<List<Animal>> getAnimalsByPasture(String pastureId);
  Future<List<Animal>> getAnimalsWithoutPasture();
  Future<void> addAnimal(Animal animal);
  Future<void> updateAnimal(Animal animal);
  Future<void> deleteAnimal(String id);
  Future<List<Animal>> searchAnimals(String query);
  Future<Map<String, dynamic>> getAnimalStatistics();
}
