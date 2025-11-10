import 'package:flutter/material.dart';
import 'package:flutter_feather_icons/flutter_feather_icons.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_colors.dart';
import '../../../domain/entities/animal.dart';
import '../../controllers/animal_controller.dart';

class AddAnimalPage extends StatefulWidget {
  const AddAnimalPage({Key? key}) : super(key: key);

  @override
  State<AddAnimalPage> createState() => _AddAnimalPageState();
}

class _AddAnimalPageState extends State<AddAnimalPage> {
  final AnimalController animalController = Get.find<AnimalController>();
  final _formKey = GlobalKey<FormState>();

  // Controladores de texto
  final _tagController = TextEditingController();
  final _nameController = TextEditingController();
  final _breedController = TextEditingController();
  final _notesController = TextEditingController();
  final _weightController = TextEditingController();

  // Variables de selección
  AnimalType _selectedType = AnimalType.cow;
  Gender _selectedGender = Gender.female;
  AnimalStatus _selectedStatus = AnimalStatus.active;
  DateTime? _birthDate;

  @override
  void dispose() {
    _tagController.dispose();
    _nameController.dispose();
    _breedController.dispose();
    _notesController.dispose();
    _weightController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      appBar: AppBar(
        title: const Text(
          'Registrar Animal',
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
            _buildInfoCard(),
            const SizedBox(height: 16),
            _buildDetailsCard(),
            const SizedBox(height: 16),
            _buildAdditionalInfoCard(),
            const SizedBox(height: 24),
            _buildSubmitButton(),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Información Básica',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.primaryGreen,
              ),
            ),
            const SizedBox(height: 16),

            // Campo Tag (ID)
            TextFormField(
              controller: _tagController,
              decoration: InputDecoration(
                labelText: 'Número de Identificación (Tag)',
                prefixIcon: const Icon(FeatherIcons.tag),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'El tag es obligatorio';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),

            // Campo Nombre
            TextFormField(
              controller: _nameController,
              decoration: InputDecoration(
                labelText: 'Nombre (opcional)',
                prefixIcon: const Icon(FeatherIcons.user),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Selección de Tipo
            DropdownButtonFormField<AnimalType>(
              value: _selectedType,
              decoration: InputDecoration(
                labelText: 'Tipo de Animal',
                prefixIcon: const Icon(FeatherIcons.circle),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              items: AnimalType.values.map((type) {
                return DropdownMenuItem(value: type, child: Text(type.value));
              }).toList(),
              onChanged: (value) {
                if (value != null) {
                  setState(() {
                    _selectedType = value;
                  });
                }
              },
            ),
            const SizedBox(height: 16),

            // Selección de Género
            DropdownButtonFormField<Gender>(
              value: _selectedGender,
              decoration: InputDecoration(
                labelText: 'Género',
                prefixIcon: const Icon(FeatherIcons.users),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              items: Gender.values.map((gender) {
                return DropdownMenuItem(
                  value: gender,
                  child: Text(gender.value),
                );
              }).toList(),
              onChanged: (value) {
                if (value != null) {
                  setState(() {
                    _selectedGender = value;
                  });
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailsCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Detalles',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.primaryGreen,
              ),
            ),
            const SizedBox(height: 16),

            // Campo Raza
            TextFormField(
              controller: _breedController,
              decoration: InputDecoration(
                labelText: 'Raza',
                prefixIcon: const Icon(FeatherIcons.award),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Fecha de Nacimiento
            InkWell(
              onTap: () async {
                final date = await showDatePicker(
                  context: context,
                  initialDate: DateTime.now(),
                  firstDate: DateTime(2000),
                  lastDate: DateTime.now(),
                );
                if (date != null) {
                  setState(() {
                    _birthDate = date;
                  });
                }
              },
              child: InputDecorator(
                decoration: InputDecoration(
                  labelText: 'Fecha de Nacimiento',
                  prefixIcon: const Icon(FeatherIcons.calendar),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text(
                  _birthDate != null
                      ? '${_birthDate!.day}/${_birthDate!.month}/${_birthDate!.year}'
                      : 'Seleccionar fecha',
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Peso Actual
            TextFormField(
              controller: _weightController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: 'Peso Actual (kg)',
                prefixIcon: const Icon(FeatherIcons.activity),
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

            // Estado del Animal
            DropdownButtonFormField<AnimalStatus>(
              value: _selectedStatus,
              decoration: InputDecoration(
                labelText: 'Estado',
                prefixIcon: const Icon(FeatherIcons.checkCircle),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              items: AnimalStatus.values.map((status) {
                return DropdownMenuItem(
                  value: status,
                  child: Text(status.value),
                );
              }).toList(),
              onChanged: (value) {
                if (value != null) {
                  setState(() {
                    _selectedStatus = value;
                  });
                }
              },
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
        onPressed: animalController.isLoading.value ? null : _submitForm,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primaryGreen,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          elevation: 2,
        ),
        icon: animalController.isLoading.value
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
          animalController.isLoading.value
              ? 'Guardando...'
              : 'Registrar Animal',
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }

  void _submitForm() async {
    if (_formKey.currentState!.validate()) {
      try {
        // Crear nueva entidad Animal
        final animal = Animal(
          id: '', // Se generará en el servidor
          tag: _tagController.text.trim(),
          name: _nameController.text.trim().isNotEmpty
              ? _nameController.text.trim()
              : null,
          type: _selectedType,
          breed: _breedController.text.trim().isNotEmpty
              ? _breedController.text.trim()
              : null,
          birthDate: _birthDate,
          gender: _selectedGender,
          motherId: null, // Por ahora null, se puede agregar después
          fatherId: null, // Por ahora null, se puede agregar después
          currentWeight: _weightController.text.trim().isNotEmpty
              ? double.tryParse(_weightController.text.trim())
              : null,
          status: _selectedStatus,
          notes: _notesController.text.trim().isNotEmpty
              ? _notesController.text.trim()
              : null,
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        );

        await animalController.addAnimal(animal);

        if (mounted) Navigator.pop(context);
        Get.snackbar(
          'Éxito',
          'Animal registrado correctamente',
          backgroundColor: AppColors.success,
          colorText: Colors.white,
          icon: const Icon(FeatherIcons.checkCircle, color: Colors.white),
        );
      } catch (e) {
        Get.snackbar(
          'Error',
          'No se pudo registrar el animal: $e',
          backgroundColor: AppColors.error,
          colorText: Colors.white,
          icon: const Icon(FeatherIcons.alertCircle, color: Colors.white),
        );
      }
    }
  }
}
