import 'package:get/get.dart';

import '../../data/repositories/animal_repository_impl.dart';
import '../../domain/entities/animal.dart';
import '../../domain/repositories/animal_repository.dart';

class AnimalController extends GetxController {
  final AnimalRepository _repository = AnimalRepositoryImpl();

  // Observable variables
  final RxList<Animal> animals = <Animal>[].obs;
  final RxBool isLoading = false.obs;
  final RxString searchQuery = ''.obs;
  final Rx<AnimalType?> selectedType = Rx<AnimalType?>(null);
  final Rx<AnimalStatus> selectedStatus = AnimalStatus.active.obs;
  final RxMap<String, dynamic> statistics = <String, dynamic>{}.obs;

  // Getters for filtered animals
  List<Animal> get filteredAnimals {
    var filtered = animals.where((animal) {
      final matchesSearch =
          searchQuery.value.isEmpty ||
          animal.tag.toLowerCase().contains(searchQuery.value.toLowerCase()) ||
          (animal.name?.toLowerCase().contains(
                searchQuery.value.toLowerCase(),
              ) ??
              false);

      final matchesType =
          selectedType.value == null || animal.type == selectedType.value;
      final matchesStatus = animal.status == selectedStatus.value;

      return matchesSearch && matchesType && matchesStatus;
    }).toList();

    return filtered;
  }

  List<Animal> get cows =>
      animals.where((a) => a.type == AnimalType.cow).toList();
  List<Animal> get calves => animals
      .where((a) => a.type == AnimalType.calf || a.type == AnimalType.heifer)
      .toList();
  List<Animal> get animalsWithoutPasture =>
      animals.where((a) => a.currentPastureId == null).toList();

  @override
  void onInit() {
    super.onInit();
    loadAnimals();
    loadStatistics();
  }

  Future<void> loadAnimals() async {
    try {
      isLoading(true);
      final result = await _repository.getAllAnimals();
      animals.value = result;
    } catch (e) {
      print('Error loading animals: $e');
      // Get.snackbar('Error', e.toString());
    } finally {
      isLoading(false);
    }
  }

  Future<void> loadStatistics() async {
    try {
      final result = await _repository.getAnimalStatistics();
      statistics.value = result;
    } catch (e) {
      print('Error loading statistics: $e');
    }
  }

  Future<void> addAnimal(Animal animal) async {
    try {
      isLoading(true);
      await _repository.addAnimal(animal);
      await loadAnimals();
      await loadStatistics();
      // Get.back(); // Removido - se maneja en la página
      Get.snackbar(
        'Éxito',
        'Animal agregado correctamente',
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (e) {
      print('Error adding animal: $e');
      // Get.snackbar('Error', e.toString());
    } finally {
      isLoading(false);
    }
  }

  Future<void> updateAnimal(Animal animal) async {
    try {
      isLoading(true);
      await _repository.updateAnimal(animal);
      await loadAnimals();
      await loadStatistics();
      // Get.back(); // Removido - se maneja en la página
      Get.snackbar(
        'Éxito',
        'Animal actualizado correctamente',
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (e) {
      Get.snackbar('Error', e.toString());
    } finally {
      isLoading(false);
    }
  }

  Future<void> deleteAnimal(String id) async {
    try {
      isLoading(true);
      await _repository.deleteAnimal(id);
      await loadAnimals();
      await loadStatistics();
      Get.snackbar(
        'Éxito',
        'Animal eliminado correctamente',
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (e) {
      Get.snackbar('Error', e.toString());
    } finally {
      isLoading(false);
    }
  }

  Future<List<Animal>> searchAnimals(String query) async {
    try {
      return await _repository.searchAnimals(query);
    } catch (e) {
      Get.snackbar('Error', e.toString());
      return [];
    }
  }

  void setSearchQuery(String query) {
    searchQuery.value = query;
  }

  void setSelectedType(AnimalType? type) {
    selectedType.value = type;
  }

  void setSelectedStatus(AnimalStatus status) {
    selectedStatus.value = status;
  }

  void clearFilters() {
    searchQuery.value = '';
    selectedType.value = null;
    selectedStatus.value = AnimalStatus.active;
  }

  Future<void> refreshAnimals() async {
    await loadAnimals();
    await loadStatistics();
  }
}
