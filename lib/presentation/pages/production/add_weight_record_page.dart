import 'package:flutter/material.dart';
import 'package:flutter_feather_icons/flutter_feather_icons.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_colors.dart';
import '../../../domain/entities/animal.dart';
import '../../../domain/entities/production_record.dart';
import '../../controllers/animal_controller.dart';
import '../../controllers/production_controller.dart';

class AddWeightRecordPage extends StatefulWidget {
  const AddWeightRecordPage({Key? key}) : super(key: key);

  @override
  State<AddWeightRecordPage> createState() => _AddWeightRecordPageState();
}

class _AddWeightRecordPageState extends State<AddWeightRecordPage> {
  final ProductionController productionController =
      Get.find<ProductionController>();
  final AnimalController animalController = Get.find<AnimalController>();
  final _formKey = GlobalKey<FormState>();

  // Controladores de texto
  final _weightController = TextEditingController();
  final _notesController = TextEditingController();
  final _recordedByController = TextEditingController();

  // Variables de selección
  String? _selectedAnimalId;
  DateTime _selectedDate = DateTime.now();

  @override
  void initState() {
    super.initState();
    // Cargar todos los animales
    animalController.loadAnimals();
  }

  @override
  void dispose() {
    _weightController.dispose();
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
          'Registrar Peso de Animal',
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
            _buildWeightDetailsCard(),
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
              final animals = animalController.animals
                  .where((animal) => animal.status == AnimalStatus.active)
                  .toList();

              if (animals.isEmpty) {
                return Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.lightGrey,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Text(
                    'No hay animales activos registrados',
                    style: TextStyle(color: AppColors.darkGrey),
                  ),
                );
              }

              return DropdownButtonFormField<String>(
                value: _selectedAnimalId,
                decoration: InputDecoration(
                  labelText: 'Animal',
                  prefixIcon: const Icon(FeatherIcons.circle),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                items: animals.map((animal) {
                  return DropdownMenuItem(
                    value: animal.id,
                    child: Text(
                      '${animal.tag} - ${animal.name ?? "Sin nombre"} (${animal.type.value})',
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

  Widget _buildWeightDetailsCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Detalles del Pesaje',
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
                  labelText: 'Fecha de Pesaje',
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

            // Peso en kilogramos
            TextFormField(
              controller: _weightController,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: InputDecoration(
                labelText: 'Peso del Animal',
                prefixIcon: const Icon(FeatherIcons.activity),
                suffixText: 'kg',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                helperText: 'Ingrese el peso en kilogramos',
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'El peso es obligatorio';
                }
                final weight = double.tryParse(value);
                if (weight == null || weight <= 0) {
                  return 'Ingrese un peso válido';
                }
                if (weight > 2000) {
                  return 'El peso parece muy alto, verifique';
                }
                return null;
              },
            ),
            const SizedBox(height: 8),

            // Información adicional sobre el peso
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.info.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Icon(FeatherIcons.info, color: AppColors.info, size: 16),
                  const SizedBox(width: 8),
                  const Expanded(
                    child: Text(
                      'El peso se actualizará automáticamente en el perfil del animal',
                      style: TextStyle(fontSize: 12),
                    ),
                  ),
                ],
              ),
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
                hintText: 'Condición del animal, observaciones, etc.',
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
              : 'Registrar Peso',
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
          recordType: ProductionType.weight,
          weightKg: double.parse(_weightController.text.trim()),
          milkLiters: null, // Solo para registros de leche
          milkSession: null,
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
          'Peso registrado correctamente',
          backgroundColor: AppColors.success,
          colorText: Colors.white,
          icon: const Icon(FeatherIcons.checkCircle, color: Colors.white),
        );
      } catch (e) {
        Get.snackbar(
          'Error',
          'No se pudo registrar el peso: $e',
          backgroundColor: AppColors.error,
          colorText: Colors.white,
          icon: const Icon(FeatherIcons.alertCircle, color: Colors.white),
        );
      }
    }
  }
}
