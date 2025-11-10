import 'package:flutter/material.dart';
import 'package:flutter_feather_icons/flutter_feather_icons.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_colors.dart';
import '../../controllers/animal_controller.dart';
import 'add_animal_page.dart';

class AnimalsPage extends StatelessWidget {
  const AnimalsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final AnimalController controller = Get.find();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Animales'),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(FeatherIcons.search),
            onPressed: () {
              // TODO: Implementar búsqueda
            },
          ),
          IconButton(
            icon: const Icon(FeatherIcons.filter),
            onPressed: () {
              // TODO: Implementar filtros
            },
          ),
        ],
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }

        final animals = controller.filteredAnimals;

        if (animals.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.agriculture,
                  size: 80,
                  color: AppColors.grey.withOpacity(0.5),
                ),
                const SizedBox(height: 16),
                const Text(
                  'No hay animales registrados',
                  style: TextStyle(fontSize: 18, color: AppColors.grey),
                ),
                const SizedBox(height: 20),
                ElevatedButton.icon(
                  onPressed: () {
                    // TODO: Navegar a formulario de nuevo animal
                  },
                  icon: const Icon(FeatherIcons.plus),
                  label: const Text('Agregar Animal'),
                ),
              ],
            ),
          );
        }

        return RefreshIndicator(
          onRefresh: controller.refreshAnimals,
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: animals.length,
            itemBuilder: (context, index) {
              final animal = animals[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: _getAnimalColor(animal.type.value),
                    child: Icon(Icons.agriculture, color: AppColors.white),
                  ),
                  title: Text(
                    '${animal.tag} ${animal.name ?? ""}',
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${animal.type.value.toUpperCase()} • ${animal.breed ?? "N/A"}',
                      ),
                      if (animal.currentPastureName != null)
                        Text('Potrero: ${animal.currentPastureName}'),
                    ],
                  ),
                  trailing: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: _getStatusColor(animal.status.value),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          animal.status.value.toUpperCase(),
                          style: const TextStyle(
                            fontSize: 10,
                            color: AppColors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      if (animal.currentWeight != null)
                        Text(
                          '${animal.currentWeight!.toStringAsFixed(0)} kg',
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.grey,
                          ),
                        ),
                    ],
                  ),
                  onTap: () {
                    // TODO: Navegar a detalles del animal
                  },
                ),
              );
            },
          ),
        );
      }),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Get.to(() => const AddAnimalPage());
        },
        backgroundColor: AppColors.primaryGreen,
        child: const Icon(FeatherIcons.plus, color: Colors.white),
      ),
    );
  }

  Color _getAnimalColor(String type) {
    switch (type) {
      case 'vaca':
        return AppColors.cowColor;
      case 'ternero':
      case 'ternera':
        return AppColors.calfColor;
      case 'toro':
        return AppColors.bullColor;
      default:
        return AppColors.grey;
    }
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'activo':
        return AppColors.success;
      case 'vendido':
        return AppColors.info;
      case 'enfermo':
        return AppColors.warning;
      case 'muerto':
        return AppColors.error;
      default:
        return AppColors.grey;
    }
  }
}
