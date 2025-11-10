import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_feather_icons/flutter_feather_icons.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_colors.dart';
import '../../../domain/entities/production_record.dart';
import '../../controllers/animal_controller.dart';
import '../../controllers/production_controller.dart';
import 'add_milk_production_page.dart';
import 'add_weight_record_page.dart';

class ProductionPageNew extends StatefulWidget {
  const ProductionPageNew({super.key});

  @override
  State<ProductionPageNew> createState() => _ProductionPageNewState();
}

class _ProductionPageNewState extends State<ProductionPageNew>
    with TickerProviderStateMixin {
  late TabController _tabController;
  final ProductionController controller = Get.find<ProductionController>();
  final AnimalController animalController = Get.find<AnimalController>();

  String? selectedAnimalId;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    controller.loadRecords();
    controller.loadDailyMilkProduction();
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
      backgroundColor: AppColors.backgroundColor,
      appBar: AppBar(
        title: const Text(
          'Producción',
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        backgroundColor: AppColors.primaryGreen,
        elevation: 0,
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          tabs: const [
            Tab(icon: Icon(FeatherIcons.list), text: 'Todos'),
            Tab(icon: Icon(FeatherIcons.droplet), text: 'Leche'),
            Tab(icon: Icon(FeatherIcons.activity), text: 'Peso'),
          ],
        ),
      ),
      body: Column(
        children: [
          _buildAnimalFilter(),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildAllRecordsTab(),
                _buildMilkProductionTab(),
                _buildWeightRecordsTab(),
              ],
            ),
          ),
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

  Widget _buildAnimalFilter() {
    return Container(
      margin: const EdgeInsets.all(16),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Filtrar por Animal',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primaryGreen,
                ),
              ),
              const SizedBox(height: 12),
              Obx(() {
                final animals = animalController.animals;

                return DropdownButtonFormField<String>(
                  value: selectedAnimalId,
                  decoration: InputDecoration(
                    labelText: 'Seleccionar Animal',
                    prefixIcon: const Icon(FeatherIcons.search),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                  ),
                  items: [
                    const DropdownMenuItem<String>(
                      value: null,
                      child: Text('Todos los animales'),
                    ),
                    ...animals.map((animal) {
                      return DropdownMenuItem<String>(
                        value: animal.id,
                        child: Text(
                          '${animal.tag} - ${animal.name ?? "Sin nombre"}',
                        ),
                      );
                    }).toList(),
                  ],
                  onChanged: (value) {
                    setState(() {
                      selectedAnimalId = value;
                    });
                  },
                );
              }),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAllRecordsTab() {
    return Obx(() {
      var records = controller.records.toList();

      // Filtrar por animal si está seleccionado
      if (selectedAnimalId != null) {
        records = records
            .where((record) => record.animalId == selectedAnimalId)
            .toList();
      }

      if (records.isEmpty) {
        return _buildEmptyState('No hay registros de producción');
      }

      return RefreshIndicator(
        onRefresh: () async {
          controller.loadRecords();
        },
        child: ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: records.length,
          itemBuilder: (context, index) {
            final record = records[index];
            return _buildProductionCard(record);
          },
        ),
      );
    });
  }

  Widget _buildMilkProductionTab() {
    return Obx(() {
      var milkRecords = controller.records
          .where((record) => record.recordType == ProductionType.milk)
          .toList();

      // Filtrar por animal si está seleccionado
      if (selectedAnimalId != null) {
        milkRecords = milkRecords
            .where((record) => record.animalId == selectedAnimalId)
            .toList();
      }

      if (milkRecords.isEmpty) {
        return _buildEmptyState('No hay registros de producción de leche');
      }

      return Column(
        children: [
          // Gráfico de producción de leche
          if (milkRecords.length >= 2) _buildMilkChart(milkRecords),
          // Lista de registros
          Expanded(
            child: RefreshIndicator(
              onRefresh: () async {
                controller.loadRecords();
              },
              child: ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: milkRecords.length,
                itemBuilder: (context, index) {
                  final record = milkRecords[index];
                  return _buildMilkCard(
                    record,
                    index > 0 ? milkRecords[index - 1] : null,
                  );
                },
              ),
            ),
          ),
        ],
      );
    });
  }

  Widget _buildWeightRecordsTab() {
    return Obx(() {
      var weightRecords = controller.records
          .where((record) => record.recordType == ProductionType.weight)
          .toList();

      // Filtrar por animal si está seleccionado
      if (selectedAnimalId != null) {
        weightRecords = weightRecords
            .where((record) => record.animalId == selectedAnimalId)
            .toList();
      }

      if (weightRecords.isEmpty) {
        return _buildEmptyState('No hay registros de peso');
      }

      return Column(
        children: [
          // Gráfico de evolución del peso
          if (weightRecords.length >= 2) _buildWeightChart(weightRecords),
          // Lista de registros
          Expanded(
            child: RefreshIndicator(
              onRefresh: () async {
                controller.loadRecords();
              },
              child: ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: weightRecords.length,
                itemBuilder: (context, index) {
                  final record = weightRecords[index];
                  return _buildWeightCard(
                    record,
                    index > 0 ? weightRecords[index - 1] : null,
                  );
                },
              ),
            ),
          ),
        ],
      );
    });
  }

  Widget _buildMilkChart(List<ProductionRecord> records) {
    // Ordenar registros por fecha
    records.sort((a, b) => a.recordDate.compareTo(b.recordDate));

    return Container(
      height: 300,
      margin: const EdgeInsets.all(16),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Tendencia de Producción de Leche',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primaryGreen,
                ),
              ),
              const SizedBox(height: 16),
              Expanded(
                child: LineChart(
                  LineChartData(
                    gridData: FlGridData(show: true),
                    titlesData: FlTitlesData(
                      leftTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          reservedSize: 50,
                          getTitlesWidget: (value, meta) {
                            return Text(
                              '${value.toInt()}L',
                              style: const TextStyle(fontSize: 12),
                            );
                          },
                        ),
                      ),
                      bottomTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          reservedSize: 30,
                          getTitlesWidget: (value, meta) {
                            if (value.toInt() < records.length) {
                              final record = records[value.toInt()];
                              return Text(
                                '${record.recordDate.day}/${record.recordDate.month}',
                                style: const TextStyle(fontSize: 10),
                              );
                            }
                            return const Text('');
                          },
                        ),
                      ),
                      topTitles: AxisTitles(
                        sideTitles: SideTitles(showTitles: false),
                      ),
                      rightTitles: AxisTitles(
                        sideTitles: SideTitles(showTitles: false),
                      ),
                    ),
                    borderData: FlBorderData(show: true),
                    lineBarsData: [
                      LineChartBarData(
                        spots: records.asMap().entries.map((entry) {
                          return FlSpot(
                            entry.key.toDouble(),
                            entry.value.milkLiters ?? 0,
                          );
                        }).toList(),
                        isCurved: true,
                        color: AppColors.info,
                        barWidth: 3,
                        belowBarData: BarAreaData(
                          show: true,
                          color: AppColors.info.withOpacity(0.1),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildWeightChart(List<ProductionRecord> records) {
    // Ordenar registros por fecha
    records.sort((a, b) => a.recordDate.compareTo(b.recordDate));

    return Container(
      height: 300,
      margin: const EdgeInsets.all(16),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Evolución del Peso',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primaryGreen,
                ),
              ),
              const SizedBox(height: 16),
              Expanded(
                child: LineChart(
                  LineChartData(
                    gridData: FlGridData(show: true),
                    titlesData: FlTitlesData(
                      leftTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          reservedSize: 60,
                          getTitlesWidget: (value, meta) {
                            return Text(
                              '${value.toInt()}kg',
                              style: const TextStyle(fontSize: 12),
                            );
                          },
                        ),
                      ),
                      bottomTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          reservedSize: 30,
                          getTitlesWidget: (value, meta) {
                            if (value.toInt() < records.length) {
                              final record = records[value.toInt()];
                              return Text(
                                '${record.recordDate.day}/${record.recordDate.month}',
                                style: const TextStyle(fontSize: 10),
                              );
                            }
                            return const Text('');
                          },
                        ),
                      ),
                      topTitles: AxisTitles(
                        sideTitles: SideTitles(showTitles: false),
                      ),
                      rightTitles: AxisTitles(
                        sideTitles: SideTitles(showTitles: false),
                      ),
                    ),
                    borderData: FlBorderData(show: true),
                    lineBarsData: [
                      LineChartBarData(
                        spots: records.asMap().entries.map((entry) {
                          return FlSpot(
                            entry.key.toDouble(),
                            entry.value.weightKg ?? 0,
                          );
                        }).toList(),
                        isCurved: true,
                        color: AppColors.primaryGreen,
                        barWidth: 3,
                        belowBarData: BarAreaData(
                          show: true,
                          color: AppColors.primaryGreen.withOpacity(0.1),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProductionCard(ProductionRecord record) {
    final animal = animalController.animals.firstWhereOrNull(
      (a) => a.id == record.animalId,
    );

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: record.recordType == ProductionType.milk
              ? AppColors.info
              : AppColors.primaryGreen,
          child: Icon(
            record.recordType == ProductionType.milk
                ? FeatherIcons.droplet
                : FeatherIcons.activity,
            color: Colors.white,
            size: 20,
          ),
        ),
        title: Text(
          record.recordType == ProductionType.milk
              ? 'Leche: ${record.milkLiters}L'
              : 'Peso: ${record.weightKg}kg',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Animal: ${animal?.tag ?? "Desconocido"} - ${animal?.name ?? ""}',
            ),
            Text(
              'Fecha: ${record.recordDate.day}/${record.recordDate.month}/${record.recordDate.year}',
            ),
            if (record.recordType == ProductionType.milk &&
                record.milkSession != null)
              Text('Sesión: ${record.milkSession!.value}'),
          ],
        ),
        trailing: record.notes != null
            ? Icon(FeatherIcons.fileText, color: AppColors.grey)
            : null,
      ),
    );
  }

  Widget _buildMilkCard(
    ProductionRecord record,
    ProductionRecord? previousRecord,
  ) {
    final animal = animalController.animals.firstWhereOrNull(
      (a) => a.id == record.animalId,
    );

    // Calcular tendencia
    String trend = '';
    Color trendColor = AppColors.grey;
    IconData trendIcon = FeatherIcons.minus;

    if (previousRecord != null &&
        previousRecord.milkLiters != null &&
        record.milkLiters != null) {
      final difference = record.milkLiters! - previousRecord.milkLiters!;
      if (difference > 0) {
        trend = '+${difference.toStringAsFixed(1)}L';
        trendColor = AppColors.success;
        trendIcon = FeatherIcons.trendingUp;
      } else if (difference < 0) {
        trend = '${difference.toStringAsFixed(1)}L';
        trendColor = AppColors.error;
        trendIcon = FeatherIcons.trendingDown;
      } else {
        trend = 'Sin cambio';
        trendIcon = FeatherIcons.minus;
      }
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: AppColors.info,
          child: const Icon(
            FeatherIcons.droplet,
            color: Colors.white,
            size: 20,
          ),
        ),
        title: Row(
          children: [
            Text(
              'Leche: ${record.milkLiters}L',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            if (trend.isNotEmpty) ...[
              const SizedBox(width: 8),
              Icon(trendIcon, color: trendColor, size: 16),
              Text(
                trend,
                style: TextStyle(
                  color: trendColor,
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
            ],
          ],
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Animal: ${animal?.tag ?? "Desconocido"} - ${animal?.name ?? ""}',
            ),
            Text(
              'Fecha: ${record.recordDate.day}/${record.recordDate.month}/${record.recordDate.year}',
            ),
            if (record.milkSession != null)
              Text('Sesión: ${record.milkSession!.value}'),
          ],
        ),
        trailing: record.notes != null
            ? Icon(FeatherIcons.fileText, color: AppColors.grey)
            : null,
      ),
    );
  }

  Widget _buildWeightCard(
    ProductionRecord record,
    ProductionRecord? previousRecord,
  ) {
    final animal = animalController.animals.firstWhereOrNull(
      (a) => a.id == record.animalId,
    );

    // Calcular tendencia
    String trend = '';
    Color trendColor = AppColors.grey;
    IconData trendIcon = FeatherIcons.minus;

    if (previousRecord != null &&
        previousRecord.weightKg != null &&
        record.weightKg != null) {
      final difference = record.weightKg! - previousRecord.weightKg!;
      if (difference > 0) {
        trend = '+${difference.toStringAsFixed(1)}kg';
        trendColor = AppColors.success;
        trendIcon = FeatherIcons.trendingUp;
      } else if (difference < 0) {
        trend = '${difference.toStringAsFixed(1)}kg';
        trendColor = AppColors.error;
        trendIcon = FeatherIcons.trendingDown;
      } else {
        trend = 'Sin cambio';
        trendIcon = FeatherIcons.minus;
      }
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: AppColors.primaryGreen,
          child: const Icon(
            FeatherIcons.activity,
            color: Colors.white,
            size: 20,
          ),
        ),
        title: Row(
          children: [
            Text(
              'Peso: ${record.weightKg}kg',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            if (trend.isNotEmpty) ...[
              const SizedBox(width: 8),
              Icon(trendIcon, color: trendColor, size: 16),
              Text(
                trend,
                style: TextStyle(
                  color: trendColor,
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
            ],
          ],
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Animal: ${animal?.tag ?? "Desconocido"} - ${animal?.name ?? ""}',
            ),
            Text(
              'Fecha: ${record.recordDate.day}/${record.recordDate.month}/${record.recordDate.year}',
            ),
          ],
        ),
        trailing: record.notes != null
            ? Icon(FeatherIcons.fileText, color: AppColors.grey)
            : null,
      ),
    );
  }

  Widget _buildEmptyState(String message) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            FeatherIcons.barChart2,
            size: 80,
            color: AppColors.grey.withOpacity(0.5),
          ),
          const SizedBox(height: 16),
          Text(message, style: TextStyle(fontSize: 16, color: AppColors.grey)),
          const SizedBox(height: 8),
          const Text(
            'Registra la primera producción para comenzar',
            style: TextStyle(fontSize: 14, color: AppColors.darkGrey),
          ),
        ],
      ),
    );
  }
}
