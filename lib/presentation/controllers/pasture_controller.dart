import 'package:get/get.dart';

import '../../data/repositories/pasture_repository_impl.dart';
import '../../domain/entities/animal_pasture_assignment.dart';
import '../../domain/entities/pasture.dart';
import '../../domain/repositories/pasture_repository.dart';

class PastureController extends GetxController {
  final PastureRepository _repository = PastureRepositoryImpl();
  
  // Observable variables
  final RxList<Pasture> pastures = <Pasture>[].obs;
  final RxList<AnimalPastureAssignment> assignments = <AnimalPastureAssignment>[].obs;
  final RxBool isLoading = false.obs;
  final RxString searchQuery = ''.obs;
  final Rx<PastureStatus?> selectedStatus = Rx<PastureStatus?>(null);
  final RxMap<String, dynamic> statistics = <String, dynamic>{}.obs;

  // Getters for filtered pastures
  List<Pasture> get filteredPastures {
    var filtered = pastures.where((pasture) {
      final matchesSearch = searchQuery.value.isEmpty ||
          pasture.name.toLowerCase().contains(searchQuery.value.toLowerCase()) ||
          (pasture.location?.toLowerCase().contains(searchQuery.value.toLowerCase()) ?? false);
      
      final matchesStatus = selectedStatus.value == null || pasture.status == selectedStatus.value;

      return matchesSearch && matchesStatus;
    }).toList();

    return filtered;
  }

  List<Pasture> get availablePastures => pastures.where((p) => p.status == PastureStatus.available).toList();
  List<Pasture> get occupiedPastures => pastures.where((p) => p.status == PastureStatus.occupied).toList();

  @override
  void onInit() {
    super.onInit();
    loadPastures();
    loadStatistics();
  }

  Future<void> loadPastures() async {
    try {
      isLoading(true);
      final result = await _repository.getAllPastures();
      pastures.value = result;
    } catch (e) {
      Get.snackbar('Error', e.toString());
    } finally {
      isLoading(false);
    }
  }

  Future<void> loadStatistics() async {
    try {
      final result = await _repository.getPastureStatistics();
      statistics.value = result;
    } catch (e) {
      print('Error loading pasture statistics: $e');
    }
  }

  Future<void> addPasture(Pasture pasture) async {
    try {
      isLoading(true);
      await _repository.addPasture(pasture);
      await loadPastures();
      await loadStatistics();
      // Get.back(); // Removido - se maneja en la página
      Get.snackbar('Éxito', 'Potrero agregado correctamente', 
          snackPosition: SnackPosition.BOTTOM);
    } catch (e) {
      Get.snackbar('Error', e.toString());
    } finally {
      isLoading(false);
    }
  }

  Future<void> updatePasture(Pasture pasture) async {
    try {
      isLoading(true);
      await _repository.updatePasture(pasture);
      await loadPastures();
      await loadStatistics();
      // Get.back(); // Removido - se maneja en la página
      Get.snackbar('Éxito', 'Potrero actualizado correctamente', 
          snackPosition: SnackPosition.BOTTOM);
    } catch (e) {
      Get.snackbar('Error', e.toString());
    } finally {
      isLoading(false);
    }
  }

  Future<void> deletePasture(String id) async {
    try {
      isLoading(true);
      await _repository.deletePasture(id);
      await loadPastures();
      await loadStatistics();
      Get.snackbar('Éxito', 'Potrero eliminado correctamente', 
          snackPosition: SnackPosition.BOTTOM);
    } catch (e) {
      Get.snackbar('Error', e.toString());
    } finally {
      isLoading(false);
    }
  }

  Future<void> assignAnimalToPasture(String animalId, String pastureId, {String? notes}) async {
    try {
      isLoading(true);
      await _repository.assignAnimalToPasture(animalId, pastureId, notes: notes);
      await loadPastures();
      Get.snackbar('Éxito', 'Animal asignado al potrero correctamente', 
          snackPosition: SnackPosition.BOTTOM);
    } catch (e) {
      Get.snackbar('Error', e.toString());
    } finally {
      isLoading(false);
    }
  }

  Future<void> removeAnimalFromPasture(String animalId, {String? notes}) async {
    try {
      isLoading(true);
      await _repository.removeAnimalFromPasture(animalId, notes: notes);
      await loadPastures();
      Get.snackbar('Éxito', 'Animal removido del potrero correctamente', 
          snackPosition: SnackPosition.BOTTOM);
    } catch (e) {
      Get.snackbar('Error', e.toString());
    } finally {
      isLoading(false);
    }
  }

  Future<void> loadPastureAssignments(String pastureId) async {
    try {
      final result = await _repository.getPastureAssignments(pastureId);
      assignments.value = result;
    } catch (e) {
      Get.snackbar('Error', e.toString());
    }
  }

  Future<AnimalPastureAssignment?> getCurrentAnimalAssignment(String animalId) async {
    try {
      return await _repository.getCurrentAnimalAssignment(animalId);
    } catch (e) {
      Get.snackbar('Error', e.toString());
      return null;
    }
  }

  Future<List<AnimalPastureAssignment>> getAssignmentHistory(String animalId) async {
    try {
      return await _repository.getAssignmentHistory(animalId);
    } catch (e) {
      Get.snackbar('Error', e.toString());
      return [];
    }
  }

  void setSearchQuery(String query) {
    searchQuery.value = query;
  }

  void setSelectedStatus(PastureStatus? status) {
    selectedStatus.value = status;
  }

  void clearFilters() {
    searchQuery.value = '';
    selectedStatus.value = null;
  }

  Future<void> refreshPastures() async {
    await loadPastures();
    await loadStatistics();
  }
}
