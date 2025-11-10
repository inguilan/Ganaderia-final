import 'package:flutter/material.dart';
import 'package:flutter_feather_icons/flutter_feather_icons.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_colors.dart';
import '../../controllers/pasture_controller.dart';
import 'add_pasture_page.dart';

class PasturesPage extends StatelessWidget {
  const PasturesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final PastureController controller = Get.find();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Potreros'),
        centerTitle: true,
        actions: [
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

        final pastures = controller.filteredPastures;

        if (pastures.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  FeatherIcons.map,
                  size: 80,
                  color: AppColors.grey.withOpacity(0.5),
                ),
                const SizedBox(height: 16),
                const Text(
                  'No hay potreros registrados',
                  style: TextStyle(fontSize: 18, color: AppColors.grey),
                ),
                const SizedBox(height: 20),
                ElevatedButton.icon(
                  onPressed: () {
                    // TODO: Navegar a formulario de nuevo potrero
                  },
                  icon: const Icon(FeatherIcons.plus),
                  label: const Text('Agregar Potrero'),
                ),
              ],
            ),
          );
        }

        return RefreshIndicator(
          onRefresh: controller.refreshPastures,
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: pastures.length,
            itemBuilder: (context, index) {
              final pasture = pastures[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                elevation: 2,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: () {
                    _showPastureDetails(pasture);
                  },
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: _getStatusColor(
                              pasture.status.value,
                            ).withOpacity(0.2),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(
                            FeatherIcons.map,
                            color: _getStatusColor(pasture.status.value),
                            size: 24,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                pasture.name,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      color: _getStatusColor(
                                        pasture.status.value,
                                      ),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text(
                                      pasture.status.value.toUpperCase(),
                                      style: const TextStyle(
                                        fontSize: 10,
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                  if (pasture.areaHectares != null) ...[
                                    const SizedBox(width: 8),
                                    Text(
                                      '${pasture.areaHectares!.toStringAsFixed(1)} ha',
                                      style: const TextStyle(
                                        fontSize: 12,
                                        color: AppColors.grey,
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Animales: ${pasture.currentAnimalsCount}${pasture.capacity != null ? "/${pasture.capacity}" : ""}',
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppColors.darkGrey,
                                ),
                              ),
                            ],
                          ),
                        ),
                        PopupMenuButton<String>(
                          icon: const Icon(FeatherIcons.moreVertical),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          onSelected: (value) {
                            if (value == 'edit') {
                              _editPasture(pasture);
                            } else if (value == 'delete') {
                              _deletePasture(pasture);
                            } else if (value == 'details') {
                              _showPastureDetails(pasture);
                            }
                          },
                          itemBuilder: (context) => [
                            const PopupMenuItem(
                              value: 'details',
                              child: Row(
                                children: [
                                  Icon(FeatherIcons.eye, size: 18),
                                  SizedBox(width: 12),
                                  Text('Ver Detalles'),
                                ],
                              ),
                            ),
                            const PopupMenuItem(
                              value: 'edit',
                              child: Row(
                                children: [
                                  Icon(FeatherIcons.edit, size: 18),
                                  SizedBox(width: 12),
                                  Text('Editar'),
                                ],
                              ),
                            ),
                            const PopupMenuItem(
                              value: 'delete',
                              child: Row(
                                children: [
                                  Icon(
                                    FeatherIcons.trash2,
                                    size: 18,
                                    color: Colors.red,
                                  ),
                                  SizedBox(width: 12),
                                  Text(
                                    'Eliminar',
                                    style: TextStyle(color: Colors.red),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        );
      }),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Get.to(() => const AddPasturePage());
        },
        backgroundColor: AppColors.primaryGreen,
        child: const Icon(FeatherIcons.plus, color: Colors.white),
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'disponible':
        return AppColors.availablePasture;
      case 'ocupado':
        return AppColors.occupiedPasture;
      case 'descanso':
        return AppColors.restingPasture;
      case 'mantenimiento':
        return AppColors.maintenancePasture;
      default:
        return AppColors.grey;
    }
  }

  void _showPastureDetails(pasture) {
    Get.dialog(
      Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Container(
          constraints: const BoxConstraints(maxWidth: 400),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Header
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: _getStatusColor(pasture.status.value),
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(20),
                    topRight: Radius.circular(20),
                  ),
                ),
                child: Column(
                  children: [
                    const Icon(FeatherIcons.map, color: Colors.white, size: 48),
                    const SizedBox(height: 12),
                    Text(
                      pasture.name,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      pasture.status.value.toUpperCase(),
                      style: const TextStyle(fontSize: 14, color: Colors.white),
                    ),
                  ],
                ),
              ),
              // Detalles
              Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    _buildDetailRow(
                      icon: FeatherIcons.square,
                      label: 'Área',
                      value: pasture.areaHectares != null
                          ? '${pasture.areaHectares!.toStringAsFixed(1)} hectáreas'
                          : 'No especificado',
                    ),
                    const Divider(height: 24),
                    _buildDetailRow(
                      icon: FeatherIcons.users,
                      label: 'Capacidad',
                      value: pasture.capacity != null
                          ? '${pasture.capacity} animales'
                          : 'No especificado',
                    ),
                    const Divider(height: 24),
                    _buildDetailRow(
                      icon: Icons.agriculture,
                      label: 'Animales actuales',
                      value: '${pasture.currentAnimalsCount} animales',
                    ),
                    if (pasture.grassType != null) ...[
                      const Divider(height: 24),
                      _buildDetailRow(
                        icon: FeatherIcons.sun,
                        label: 'Tipo de pasto',
                        value: pasture.grassType!,
                      ),
                    ],
                    if (pasture.location != null) ...[
                      const Divider(height: 24),
                      _buildDetailRow(
                        icon: FeatherIcons.mapPin,
                        label: 'Ubicación',
                        value: pasture.location!,
                      ),
                    ],
                    if (pasture.notes != null && pasture.notes!.isNotEmpty) ...[
                      const Divider(height: 24),
                      _buildDetailRow(
                        icon: FeatherIcons.fileText,
                        label: 'Notas',
                        value: pasture.notes!,
                      ),
                    ],
                  ],
                ),
              ),
              // Botones
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                child: Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () {
                          Get.back();
                          _editPasture(pasture);
                        },
                        icon: const Icon(FeatherIcons.edit, size: 18),
                        label: const Text('Editar'),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () => Get.back(),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primaryGreen,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                        child: const Text('Cerrar'),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDetailRow({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Row(
      children: [
        Icon(icon, size: 20, color: AppColors.primaryGreen),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(fontSize: 12, color: AppColors.grey),
              ),
              const SizedBox(height: 4),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  void _editPasture(pasture) {
    Get.to(() => AddPasturePage(pasture: pasture));
  }

  void _deletePasture(pasture) {
    Get.dialog(
      AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Row(
          children: [
            Icon(FeatherIcons.alertTriangle, color: Colors.red),
            SizedBox(width: 12),
            Text('Eliminar Potrero'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('¿Estás seguro de eliminar el potrero "${pasture.name}"?'),
            const SizedBox(height: 12),
            if (pasture.currentAnimalsCount > 0)
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.orange.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.orange),
                ),
                child: Row(
                  children: [
                    const Icon(
                      FeatherIcons.alertCircle,
                      color: Colors.orange,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Este potrero tiene ${pasture.currentAnimalsCount} animales asignados',
                        style: const TextStyle(fontSize: 13),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () async {
              Get.back();
              final controller = Get.find<PastureController>();

              try {
                await controller.deletePasture(pasture.id);
                Get.snackbar(
                  'Éxito',
                  'Potrero eliminado correctamente',
                  snackPosition: SnackPosition.BOTTOM,
                  backgroundColor: AppColors.success,
                  colorText: Colors.white,
                );
              } catch (e) {
                Get.snackbar(
                  'Error',
                  'No se pudo eliminar el potrero',
                  snackPosition: SnackPosition.BOTTOM,
                  backgroundColor: Colors.red,
                  colorText: Colors.white,
                );
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
  }
}
