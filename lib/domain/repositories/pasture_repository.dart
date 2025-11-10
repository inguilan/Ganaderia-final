import '../entities/animal_pasture_assignment.dart';
import '../entities/pasture.dart';

abstract class PastureRepository {
  Future<List<Pasture>> getAllPastures();
  Future<Pasture> getPastureById(String id);
  Future<List<Pasture>> getPasturesByStatus(PastureStatus status);
  Future<void> addPasture(Pasture pasture);
  Future<void> updatePasture(Pasture pasture);
  Future<void> deletePasture(String id);

  // Asignaciones de animales a potreros
  Future<void> assignAnimalToPasture(
    String animalId,
    String pastureId, {
    String? notes,
  });
  Future<void> removeAnimalFromPasture(String animalId, {String? notes});
  Future<List<AnimalPastureAssignment>> getPastureAssignments(String pastureId);
  Future<AnimalPastureAssignment?> getCurrentAnimalAssignment(String animalId);
  Future<List<AnimalPastureAssignment>> getAssignmentHistory(String animalId);

  Future<Map<String, dynamic>> getPastureStatistics();
}
