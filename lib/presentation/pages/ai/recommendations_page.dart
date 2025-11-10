import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_colors.dart';
import '../../../domain/entities/ai/recommendation.dart';
import '../../controllers/ai/ai_controller.dart';

class RecommendationsPage extends StatefulWidget {
  const RecommendationsPage({super.key});

  @override
  State<RecommendationsPage> createState() => _RecommendationsPageState();
}

class _RecommendationsPageState extends State<RecommendationsPage> {
  late AIController aiController;

  @override
  void initState() {
    super.initState();
    // Asegurar que el controlador esté disponible
    try {
      aiController = Get.find<AIController>();
    } catch (e) {
      aiController = Get.put(AIController());
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Container(
              decoration: const BoxDecoration(
                gradient: AppColors.primaryGradient,
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(20),
                  bottomRight: Radius.circular(20),
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        IconButton(
                          icon: const Icon(
                            Icons.arrow_back_ios_new,
                            color: Colors.white,
                            size: 22,
                          ),
                          onPressed: () => Navigator.pop(context),
                        ),
                        const Text(
                          'Recomendaciones IA',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        IconButton(
                          icon: const Icon(
                            Icons.refresh,
                            color: Colors.white,
                            size: 24,
                          ),
                          onPressed: () =>
                              aiController.generateAllRecommendations(),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Recomendaciones inteligentes para el manejo de tu ganado',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.white70, fontSize: 16),
                    ),
                  ],
                ),
              ),
            ),

            // Filtros
            Container(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      decoration: const InputDecoration(
                        labelText: 'Filtrar por prioridad',
                        border: OutlineInputBorder(),
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                      ),
                      value: null,
                      items: const [
                        DropdownMenuItem(
                          value: 'urgent',
                          child: Text('🔴 Urgente'),
                        ),
                        DropdownMenuItem(value: 'high', child: Text('🟡 Alta')),
                        DropdownMenuItem(
                          value: 'medium',
                          child: Text('🟢 Media'),
                        ),
                        DropdownMenuItem(value: 'low', child: Text('⚪ Baja')),
                      ],
                      onChanged: (value) {
                        // Implementar filtrado si es necesario
                      },
                    ),
                  ),
                ],
              ),
            ),

            // Contenido
            Expanded(
              child: Obx(() {
                if (aiController.isLoadingRecommendations.value) {
                  return const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        CircularProgressIndicator(),
                        SizedBox(height: 16),
                        Text(
                          'Generando recomendaciones...',
                          style: TextStyle(
                            fontSize: 16,
                            color: AppColors.secondaryText,
                          ),
                        ),
                      ],
                    ),
                  );
                }

                final recommendations =
                    aiController.recommendations
                        .where((r) => !r.isCompleted)
                        .toList()
                      ..sort(
                        (a, b) => _getPriorityValue(
                          b.priority,
                        ).compareTo(_getPriorityValue(a.priority)),
                      );

                if (recommendations.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.lightbulb_outline,
                          size: 80,
                          color: AppColors.secondaryText,
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          'No hay recomendaciones pendientes',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                            color: AppColors.primaryText,
                          ),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          '¡Excelente! Tu ganado está bien cuidado',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 14,
                            color: AppColors.secondaryText,
                          ),
                        ),
                        const SizedBox(height: 24),
                        ElevatedButton(
                          onPressed: () =>
                              aiController.generateAllRecommendations(),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primaryGreen,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 32,
                              vertical: 16,
                            ),
                          ),
                          child: const Text('Actualizar Recomendaciones'),
                        ),
                        const SizedBox(height: 16),
                        Obx(() {
                          final lastUpdate =
                              aiController.lastRecommendationUpdate.value;
                          return Text(
                            lastUpdate != null
                                ? 'Última actualización: ${_formatDateTime(lastUpdate)}'
                                : 'Sin actualizaciones aún',
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.secondaryText,
                            ),
                          );
                        }),
                      ],
                    ),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: recommendations.length,
                  itemBuilder: (context, index) {
                    final recommendation = recommendations[index];
                    return _buildRecommendationCard(
                      recommendation,
                      aiController,
                    );
                  },
                );
              }),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRecommendationCard(
    Recommendation recommendation,
    AIController aiController,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: _getPriorityColor(recommendation.priority).withOpacity(0.3),
          width: 2,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            spreadRadius: 1,
            blurRadius: 6,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header con prioridad y tipo
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: _getPriorityColor(
                recommendation.priority,
              ).withOpacity(0.1),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(12),
                topRight: Radius.circular(12),
              ),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: _getPriorityColor(
                      recommendation.priority,
                    ).withOpacity(0.2),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    _getTypeIcon(recommendation.type),
                    color: _getPriorityColor(recommendation.priority),
                    size: 24,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        recommendation.title,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: AppColors.primaryText,
                        ),
                      ),
                      Row(
                        children: [
                          _buildPriorityChip(recommendation.priority),
                          const SizedBox(width: 8),
                          _buildTypeChip(recommendation.type),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Contenido
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Descripción
                Text(
                  recommendation.description,
                  style: const TextStyle(
                    fontSize: 14,
                    color: AppColors.primaryText,
                    height: 1.4,
                  ),
                ),

                const SizedBox(height: 16),

                // Fecha límite
                if (recommendation.dueDate != null)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.orange.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.schedule,
                          size: 16,
                          color: Colors.orange,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          'Fecha límite: ${_formatDate(recommendation.dueDate!)}',
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.orange,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),

                const SizedBox(height: 16),

                // Acciones a realizar
                if (recommendation.actions.isNotEmpty) ...[
                  const Text(
                    'Acciones a realizar:',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.primaryText,
                    ),
                  ),
                  const SizedBox(height: 8),
                  ...recommendation.actions.asMap().entries.map((entry) {
                    final action = entry.value;
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            margin: const EdgeInsets.only(top: 6),
                            width: 6,
                            height: 6,
                            decoration: BoxDecoration(
                              color: _getPriorityColor(recommendation.priority),
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              action,
                              style: const TextStyle(
                                fontSize: 13,
                                color: AppColors.primaryText,
                                height: 1.3,
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ],

                const SizedBox(height: 16),

                // Botón de completar
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      aiController.markRecommendationCompleted(
                        recommendation.id,
                      );
                      Get.snackbar(
                        '✅ Completado',
                        'Recomendación marcada como completada',
                        snackPosition: SnackPosition.BOTTOM,
                        backgroundColor: Colors.green,
                        colorText: Colors.white,
                        duration: const Duration(seconds: 2),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _getPriorityColor(
                        recommendation.priority,
                      ),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: const Text('Marcar como Completada'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPriorityChip(Priority priority) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: _getPriorityColor(priority).withOpacity(0.2),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        _getPriorityText(priority),
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: _getPriorityColor(priority),
        ),
      ),
    );
  }

  Widget _buildTypeChip(RecommendationType type) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.grey.withOpacity(0.2),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        _getTypeText(type),
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w500,
          color: AppColors.secondaryText,
        ),
      ),
    );
  }

  Color _getPriorityColor(Priority priority) {
    switch (priority) {
      case Priority.urgent:
        return Colors.red;
      case Priority.high:
        return Colors.orange;
      case Priority.medium:
        return Colors.blue;
      case Priority.low:
        return Colors.green;
    }
  }

  String _getPriorityText(Priority priority) {
    switch (priority) {
      case Priority.urgent:
        return 'URGENTE';
      case Priority.high:
        return 'ALTA';
      case Priority.medium:
        return 'MEDIA';
      case Priority.low:
        return 'BAJA';
    }
  }

  int _getPriorityValue(Priority priority) {
    switch (priority) {
      case Priority.urgent:
        return 4;
      case Priority.high:
        return 3;
      case Priority.medium:
        return 2;
      case Priority.low:
        return 1;
    }
  }

  IconData _getTypeIcon(RecommendationType type) {
    switch (type) {
      case RecommendationType.health:
        return Icons.medical_services;
      case RecommendationType.nutrition:
        return Icons.restaurant;
      case RecommendationType.pasture:
        return Icons.grass;
      case RecommendationType.breeding:
        return Icons.family_restroom;
      case RecommendationType.general:
        return Icons.info;
    }
  }

  String _getTypeText(RecommendationType type) {
    switch (type) {
      case RecommendationType.health:
        return 'Salud';
      case RecommendationType.nutrition:
        return 'Nutrición';
      case RecommendationType.pasture:
        return 'Potrero';
      case RecommendationType.breeding:
        return 'Reproducción';
      case RecommendationType.general:
        return 'General';
    }
  }

  String _formatDateTime(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);

    if (difference.inMinutes < 1) return 'Hace un momento';
    if (difference.inMinutes < 60)
      return 'Hace ${difference.inMinutes} minuto${difference.inMinutes > 1 ? 's' : ''}';
    if (difference.inHours < 24)
      return 'Hace ${difference.inHours} hora${difference.inHours > 1 ? 's' : ''}';

    return '${dateTime.day}/${dateTime.month}/${dateTime.year} ${dateTime.hour}:${dateTime.minute.toString().padLeft(2, '0')}';
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final difference = date.difference(now).inDays;

    if (difference < 0) return 'Vencida';
    if (difference == 0) return 'Hoy';
    if (difference == 1) return 'Mañana';
    if (difference < 7) return 'En $difference días';
    return 'En ${(difference / 7).ceil()} semanas';
  }
}
