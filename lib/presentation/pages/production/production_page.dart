import 'package:flutter/material.dart';
import 'package:flutter_feather_icons/flutter_feather_icons.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_colors.dart';
import '../../controllers/animal_controller.dart';
import '../../controllers/production_controller.dart';
import 'add_milk_production_page.dart';
import 'add_weight_record_page.dart';

class ProductionPage extends StatefulWidget {
  const ProductionPage({super.key});

  @override
  State<ProductionPage> createState() => _ProductionPageState();
}

class _ProductionPageState extends State<ProductionPage>
    with TickerProviderStateMixin {
  late TabController _tabController;
  final ProductionController controller = Get.find();
  final AnimalController animalController = Get.find();

  String? selectedAnimalId;
  String selectedProductionType = 'all'; // 'all', 'milk', 'weight'

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    controller.loadRecords();
    animalController.loadAnimals();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Producción'),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(FeatherIcons.calendar),
            onPressed: () {
              // TODO: Implementar filtro por fecha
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
      body: Column(
        children: [
          _buildStatsHeader(controller),
          Expanded(child: _buildRecordsList(controller)),
        ],
      ),
      floatingActionButton: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          FloatingActionButton.extended(
            onPressed: () {
              Get.to(() => const AddWeightRecordPage());
            },
            backgroundColor: AppColors.primaryGreen,
            icon: const Icon(FeatherIcons.activity, color: Colors.white),
            label: const Text('Peso', style: TextStyle(color: Colors.white)),
            heroTag: "weight",
          ),
          const SizedBox(height: 8),
          FloatingActionButton.extended(
            onPressed: () {
              Get.to(() => const AddMilkProductionPage());
            },
            backgroundColor: AppColors.info,
            icon: const Icon(FeatherIcons.droplet, color: Colors.white),
            label: const Text('Leche', style: TextStyle(color: Colors.white)),
            heroTag: "milk",
          ),
        ],
      ),
    );
  }

  Widget _buildStatsHeader(ProductionController controller) {
    return Obx(
      () => Container(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Expanded(
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      const Icon(
                        FeatherIcons.droplet,
                        size: 32,
                        color: AppColors.info,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '${controller.todayMilkTotal.toStringAsFixed(1)} L',
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const Text(
                        'Leche Hoy',
                        style: TextStyle(color: AppColors.grey, fontSize: 14),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      const Icon(
                        FeatherIcons.activity,
                        size: 32,
                        color: AppColors.warning,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '${controller.records.length}',
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const Text(
                        'Registros',
                        style: TextStyle(color: AppColors.grey, fontSize: 14),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRecordsList(ProductionController controller) {
    return Obx(() {
      if (controller.isLoading.value) {
        return const Center(child: CircularProgressIndicator());
      }

      final records = controller.filteredRecords;

      if (records.isEmpty) {
        return Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                FeatherIcons.trendingUp,
                size: 80,
                color: AppColors.grey.withOpacity(0.5),
              ),
              const SizedBox(height: 16),
              const Text(
                'No hay registros de producción',
                style: TextStyle(fontSize: 18, color: AppColors.grey),
              ),
              const SizedBox(height: 20),
              ElevatedButton.icon(
                onPressed: () {
                  // TODO: Navegar a formulario de nuevo registro
                },
                icon: const Icon(FeatherIcons.plus),
                label: const Text('Agregar Registro'),
              ),
            ],
          ),
        );
      }

      return RefreshIndicator(
        onRefresh: controller.refreshRecords,
        child: ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: records.length,
          itemBuilder: (context, index) {
            final record = records[index];
            return Card(
              margin: const EdgeInsets.only(bottom: 12),
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: record.recordType.value == 'leche'
                      ? AppColors.info
                      : AppColors.warning,
                  child: Icon(
                    record.recordType.value == 'leche'
                        ? FeatherIcons.droplet
                        : FeatherIcons.activity,
                    color: AppColors.white,
                  ),
                ),
                title: Text(
                  record.description,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Animal: ${record.animalTag ?? record.animalId}'),
                    Text('Fecha: ${_formatDate(record.recordDate)}'),
                  ],
                ),
                trailing: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      '${record.mainValue?.toStringAsFixed(1)} ${record.unit}',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    if (record.milkSession != null)
                      Text(
                        record.milkSession!.displayName,
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.grey,
                        ),
                      ),
                  ],
                ),
                onTap: () {
                  // TODO: Navegar a detalles del registro
                },
              ),
            );
          },
        ),
      );
    });
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inDays == 0) {
      return 'Hoy';
    } else if (difference.inDays == 1) {
      return 'Ayer';
    } else if (difference.inDays < 7) {
      return '${difference.inDays} días atrás';
    } else {
      return '${date.day}/${date.month}/${date.year}';
    }
  }
}
