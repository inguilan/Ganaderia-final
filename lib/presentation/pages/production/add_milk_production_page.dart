import 'package:flutter/material.dart';
import 'package:flutter_feather_icons/flutter_feather_icons.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_colors.dart';
import '../../../domain/entities/production_record.dart';
import '../../controllers/animal_controller.dart';
import '../../controllers/production_controller.dart';

class AddMilkProductionPage extends StatefulWidget {
  const AddMilkProductionPage({Key? key}) : super(key: key);

  @override
  State<AddMilkProductionPage> createState() => _AddMilkProductionPageState();
}

class _AddMilkProductionPageState extends State<AddMilkProductionPage> {
  final ProductionController productionController =
      Get.find<ProductionController>();
  final AnimalController animalController = Get.find<AnimalController>();
  final _formKey = GlobalKey<FormState>();

  // Controladores de texto
  final _milkLitersController = TextEditingController();
  final _notesController = TextEditingController();
  final _recordedByController = TextEditingController();

  // Variables de selección
  String? _selectedAnimalId;
  MilkingSession _selectedSession = MilkingSession.morning;
  DateTime _selectedDate = DateTime.now();

  @override
  void initState() {
    super.initState();
    // Cargar animales que pueden producir leche
    animalController.loadAnimals();
  }

  @override
  void dispose() {
    _milkLitersController.dispose();
    _notesController.dispose();
    _recordedByController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      appBar: AppBar(
        title: const Text(
          'Registrar Producción de Leche',
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        backgroundColor: AppColors.primaryGreen,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(FeatherIcons.arrowLeft, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _buildAnimalSelectionCard(),
            const SizedBox(height: 16),
            _buildProductionDetailsCard(),
            const SizedBox(height: 16),
            _buildAdditionalInfoCard(),
            const SizedBox(height: 24),
            _buildSubmitButton(),
          ],
        ),
      ),
    );
  }

  Widget _buildAnimalSelectionCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Seleccionar Animal',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.primaryGreen,
              ),
            ),
            const SizedBox(height: 16),

            Obx(() {
              // Filtrar solo animales que pueden producir leche
              final milkProducers = animalController.animals
                  .where((animal) => animal.canProduceMilk)
                  .toList();

              if (milkProducers.isEmpty) {
                return Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.lightGrey,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Text(
                    'No hay vacas registradas que puedan producir leche',
                    style: TextStyle(color: AppColors.darkGrey),
                  ),
                );
              }

              return DropdownButtonFormField<String>(
                value: _selectedAnimalId,
                decoration: InputDecoration(
                  labelText: 'Vaca Productora',
                  prefixIcon: const Icon(FeatherIcons.circle),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                items: milkProducers.map((animal) {
                  return DropdownMenuItem(
                    value: animal.id,
                    child: Text(
                      '${animal.tag} - ${animal.name ?? "Sin nombre"}',
                    ),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    _selectedAnimalId = value;
                  });
                },
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Debe seleccionar un animal';
                  }
                  return null;
                },
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildProductionDetailsCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Detalles de Producción',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.primaryGreen,
              ),
            ),
            const SizedBox(height: 16),

            // Fecha de registro
            InkWell(
              onTap: () async {
                final date = await showDatePicker(
                  context: context,
                  initialDate: _selectedDate,
                  firstDate: DateTime.now().subtract(const Duration(days: 30)),
                  lastDate: DateTime.now(),
                );
                if (date != null) {
                  setState(() {
                    _selectedDate = date;
                  });
                }
              },
              child: InputDecorator(
                decoration: InputDecoration(
                  labelText: 'Fecha de Ordeño',
                  prefixIcon: const Icon(FeatherIcons.calendar),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text(
                  '${_selectedDate.day}/${_selectedDate.month}/${_selectedDate.year}',
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Sesión de ordeño
            DropdownButtonFormField<MilkingSession>(
              value: _selectedSession,
              decoration: InputDecoration(
                labelText: 'Sesión de Ordeño',
                prefixIcon: const Icon(FeatherIcons.sun),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              items: MilkingSession.values.map((session) {
                return DropdownMenuItem(
                  value: session,
                  child: Text(session.displayName),
                );
              }).toList(),
              onChanged: (value) {
                if (value != null) {
                  setState(() {
                    _selectedSession = value;
                  });
                }
              },
            ),
            const SizedBox(height: 16),

            // Litros de leche
            TextFormField(
              controller: _milkLitersController,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: InputDecoration(
                labelText: 'Litros de Leche',
                prefixIcon: const Icon(FeatherIcons.droplet),
                suffixText: 'L',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Los litros son obligatorios';
                }
                final liters = double.tryParse(value);
                if (liters == null || liters <= 0) {
                  return 'Ingrese una cantidad válida';
                }
                return null;
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAdditionalInfoCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Información Adicional',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.primaryGreen,
              ),
            ),
            const SizedBox(height: 16),

            // Quien registró
            TextFormField(
              controller: _recordedByController,
              decoration: InputDecoration(
                labelText: 'Registrado por (opcional)',
                prefixIcon: const Icon(FeatherIcons.user),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Notas
            TextFormField(
              controller: _notesController,
              maxLines: 3,
              decoration: InputDecoration(
                labelText: 'Notas (opcional)',
                prefixIcon: const Icon(FeatherIcons.fileText),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSubmitButton() {
    return Obx(
      () => ElevatedButton.icon(
        onPressed: productionController.isLoading.value ? null : _submitForm,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primaryGreen,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          elevation: 2,
        ),
        icon: productionController.isLoading.value
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              )
            : const Icon(FeatherIcons.save),
        label: Text(
          productionController.isLoading.value
              ? 'Guardando...'
              : 'Registrar Producción de Leche',
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }

  void _submitForm() async {
    if (_formKey.currentState!.validate()) {
      try {
        final productionRecord = ProductionRecord(
          id: '', // Se generará en el servidor
          animalId: _selectedAnimalId!,
          recordDate: _selectedDate,
          recordType: ProductionType.milk,
          weightKg: null, // Solo para registros de peso
          milkLiters: double.parse(_milkLitersController.text.trim()),
          milkSession: _selectedSession,
          notes: _notesController.text.trim().isNotEmpty
              ? _notesController.text.trim()
              : null,
          recordedBy: _recordedByController.text.trim().isNotEmpty
              ? _recordedByController.text.trim()
              : null,
          createdAt: DateTime.now(),
        );

        await productionController.addRecord(productionRecord);

        if (mounted) Navigator.pop(context);
        Get.snackbar(
          'Éxito',
          'Producción de leche registrada correctamente',
          backgroundColor: AppColors.success,
          colorText: Colors.white,
          icon: const Icon(FeatherIcons.checkCircle, color: Colors.white),
        );
      } catch (e) {
        Get.snackbar(
          'Error',
          'No se pudo registrar la producción: $e',
          backgroundColor: AppColors.error,
          colorText: Colors.white,
          icon: const Icon(FeatherIcons.alertCircle, color: Colors.white),
        );
      }
    }
  }
}
