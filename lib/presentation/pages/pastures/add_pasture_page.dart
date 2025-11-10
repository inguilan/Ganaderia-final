import 'package:flutter/material.dart';
import 'package:flutter_feather_icons/flutter_feather_icons.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_colors.dart';
import '../../../domain/entities/pasture.dart';
import '../../controllers/pasture_controller.dart';

class AddPasturePage extends StatefulWidget {
  final Pasture? pasture; // Para edición

  const AddPasturePage({Key? key, this.pasture}) : super(key: key);

  @override
  State<AddPasturePage> createState() => _AddPasturePageState();
}

class _AddPasturePageState extends State<AddPasturePage> {
  final PastureController pastureController = Get.find<PastureController>();
  final _formKey = GlobalKey<FormState>();

  // Controladores de texto
  final _nameController = TextEditingController();
  final _areaController = TextEditingController();
  final _grassTypeController = TextEditingController();
  final _capacityController = TextEditingController();
  final _locationController = TextEditingController();
  final _notesController = TextEditingController();

  // Variables de selección
  PastureStatus _selectedStatus = PastureStatus.available;

  @override
  void initState() {
    super.initState();
    // Si es edición, cargar datos
    if (widget.pasture != null) {
      _nameController.text = widget.pasture!.name;
      _areaController.text = widget.pasture!.areaHectares?.toString() ?? '';
      _grassTypeController.text = widget.pasture!.grassType ?? '';
      _capacityController.text = widget.pasture!.capacity?.toString() ?? '';
      _locationController.text = widget.pasture!.location ?? '';
      _notesController.text = widget.pasture!.notes ?? '';
      _selectedStatus = widget.pasture!.status;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _areaController.dispose();
    _grassTypeController.dispose();
    _capacityController.dispose();
    _locationController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  bool get isEditing => widget.pasture != null;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      appBar: AppBar(
        title: Text(
          isEditing ? 'Editar Potrero' : 'Registrar Potrero',
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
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
            _buildBasicInfoCard(),
            const SizedBox(height: 16),
            _buildDetailsCard(),
            const SizedBox(height: 16),
            _buildLocationCard(),
            const SizedBox(height: 24),
            _buildSubmitButton(),
          ],
        ),
      ),
    );
  }

  Widget _buildBasicInfoCard() {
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

            // Nombre del potrero
            TextFormField(
              controller: _nameController,
              decoration: InputDecoration(
                labelText: 'Nombre del Potrero',
                prefixIcon: const Icon(FeatherIcons.map),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                helperText: 'Ej: Potrero Norte, La Pradera, etc.',
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'El nombre es obligatorio';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),

            // Área en hectáreas
            TextFormField(
              controller: _areaController,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: InputDecoration(
                labelText: 'Área',
                prefixIcon: const Icon(FeatherIcons.square),
                suffixText: 'hectáreas',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              validator: (value) {
                if (value != null && value.isNotEmpty) {
                  final area = double.tryParse(value);
                  if (area == null || area <= 0) {
                    return 'Ingrese un área válida';
                  }
                }
                return null;
              },
            ),
            const SizedBox(height: 16),

            // Estado del potrero
            DropdownButtonFormField<PastureStatus>(
              value: _selectedStatus,
              decoration: InputDecoration(
                labelText: 'Estado del Potrero',
                prefixIcon: const Icon(FeatherIcons.checkCircle),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              items: PastureStatus.values.map((status) {
                return DropdownMenuItem(
                  value: status,
                  child: Row(
                    children: [
                      Container(
                        width: 12,
                        height: 12,
                        decoration: BoxDecoration(
                          color: _getPastureStatusColor(status),
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(status.value),
                    ],
                  ),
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
              'Detalles del Potrero',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.primaryGreen,
              ),
            ),
            const SizedBox(height: 16),

            // Tipo de pasto
            TextFormField(
              controller: _grassTypeController,
              decoration: InputDecoration(
                labelText: 'Tipo de Pasto (opcional)',
                prefixIcon: const Icon(FeatherIcons.award),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                helperText: 'Ej: Brachiaria, Guinea, Estrella, etc.',
              ),
            ),
            const SizedBox(height: 16),

            // Capacidad de animales
            TextFormField(
              controller: _capacityController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: 'Capacidad de Animales (opcional)',
                prefixIcon: const Icon(FeatherIcons.users),
                suffixText: 'animales',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                helperText: 'Número máximo de animales recomendado',
              ),
              validator: (value) {
                if (value != null && value.isNotEmpty) {
                  final capacity = int.tryParse(value);
                  if (capacity == null || capacity <= 0) {
                    return 'Ingrese una capacidad válida';
                  }
                }
                return null;
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLocationCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Ubicación y Observaciones',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.primaryGreen,
              ),
            ),
            const SizedBox(height: 16),

            // Ubicación/descripción
            TextFormField(
              controller: _locationController,
              decoration: InputDecoration(
                labelText: 'Ubicación (opcional)',
                prefixIcon: const Icon(FeatherIcons.mapPin),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                helperText: 'Describe la ubicación del potrero',
              ),
            ),
            const SizedBox(height: 16),

            // Notas adicionales
            TextFormField(
              controller: _notesController,
              maxLines: 3,
              decoration: InputDecoration(
                labelText: 'Notas Adicionales (opcional)',
                prefixIcon: const Icon(FeatherIcons.fileText),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                helperText: 'Características especiales, condiciones, etc.',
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
        onPressed: pastureController.isLoading.value ? null : _submitForm,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primaryGreen,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          elevation: 2,
        ),
        icon: pastureController.isLoading.value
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
          pastureController.isLoading.value
              ? (isEditing ? 'Actualizando...' : 'Guardando...')
              : (isEditing ? 'Actualizar Potrero' : 'Registrar Potrero'),
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }

  Color _getPastureStatusColor(PastureStatus status) {
    switch (status) {
      case PastureStatus.available:
        return AppColors.availablePasture;
      case PastureStatus.occupied:
        return AppColors.occupiedPasture;
      case PastureStatus.resting:
        return AppColors.restingPasture;
      case PastureStatus.maintenance:
        return AppColors.maintenancePasture;
    }
  }

  void _submitForm() async {
    if (_formKey.currentState!.validate()) {
      try {
        final pasture = Pasture(
          id: isEditing
              ? widget.pasture!.id
              : '', // Usar ID existente si es edición
          name: _nameController.text.trim(),
          areaHectares: _areaController.text.trim().isNotEmpty
              ? double.parse(_areaController.text.trim())
              : null,
          grassType: _grassTypeController.text.trim().isNotEmpty
              ? _grassTypeController.text.trim()
              : null,
          capacity: _capacityController.text.trim().isNotEmpty
              ? int.parse(_capacityController.text.trim())
              : null,
          status: _selectedStatus,
          location: _locationController.text.trim().isNotEmpty
              ? _locationController.text.trim()
              : null,
          notes: _notesController.text.trim().isNotEmpty
              ? _notesController.text.trim()
              : null,
          createdAt: isEditing ? widget.pasture!.createdAt : DateTime.now(),
          updatedAt: DateTime.now(),
          currentAnimalsCount: isEditing
              ? widget.pasture!.currentAnimalsCount
              : 0,
        );

        if (isEditing) {
          await pastureController.updatePasture(pasture);
        } else {
          await pastureController.addPasture(pasture);
        }

        if (mounted) Navigator.pop(context);
        Get.snackbar(
          'Éxito',
          isEditing
              ? 'Potrero actualizado correctamente'
              : 'Potrero registrado correctamente',
          backgroundColor: AppColors.success,
          colorText: Colors.white,
          icon: const Icon(FeatherIcons.checkCircle, color: Colors.white),
        );
      } catch (e) {
        Get.snackbar(
          'Error',
          isEditing
              ? 'No se pudo actualizar el potrero: $e'
              : 'No se pudo registrar el potrero: $e',
          backgroundColor: AppColors.error,
          colorText: Colors.white,
          icon: const Icon(FeatherIcons.alertCircle, color: Colors.white),
        );
      }
    }
  }
}
