import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_colors.dart';
import '../../controllers/ai/ai_controller.dart';
import 'predictions_page.dart';
import 'recommendations_page.dart';
import 'veterinary_chat_page.dart';

class AIDashboardPage extends StatefulWidget {
  const AIDashboardPage({super.key});

  @override
  State<AIDashboardPage> createState() => _AIDashboardPageState();
}

class _AIDashboardPageState extends State<AIDashboardPage> {
  late AIController aiController;

  @override
  void initState() {
    super.initState();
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
            // Header con gradiente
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
                          'Inteligencia Artificial',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Icon(
                            Icons.psychology,
                            color: Colors.white,
                            size: 24,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    const Text(
                      'Predicciones inteligentes y recomendaciones para tu ganado',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.white70, fontSize: 16),
                    ),
                  ],
                ),
              ),
            ),

            // Contenido
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    // Estadísticas rápidas
                    _buildQuickStats(aiController),

                    const SizedBox(height: 24),

                    // Opciones principales
                    Expanded(
                      child: GridView.count(
                        crossAxisCount: 2,
                        crossAxisSpacing: 16,
                        mainAxisSpacing: 16,
                        childAspectRatio: 1.1,
                        children: [
                          _buildFeatureCard(
                            icon: Icons.trending_up,
                            title: 'Predicciones',
                            subtitle: 'Producción y peso',
                            color: Colors.blue,
                            onTap: () => Get.to(() => const PredictionsPage()),
                          ),
                          _buildFeatureCard(
                            icon: Icons.lightbulb_outline,
                            title: 'Recomendaciones',
                            subtitle: 'Manejo inteligente',
                            color: Colors.orange,
                            onTap: () =>
                                Get.to(() => const RecommendationsPage()),
                          ),
                          _buildFeatureCard(
                            icon: Icons.chat_bubble_outline,
                            title: 'Chat con IA',
                            subtitle: 'Asistente inteligente',
                            color: Colors.green,
                            onTap: () =>
                                Get.to(() => const VeterinaryChatPage()),
                          ),
                          _buildFeatureCard(
                            icon: Icons.refresh,
                            title: 'Actualizar Todo',
                            subtitle: 'Datos de IA',
                            color: Colors.purple,
                            onTap: () => _updateAllAIData(aiController),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickStats(AIController aiController) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            spreadRadius: 1,
            blurRadius: 6,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Obx(() {
        final stats = aiController.getAIStatistics();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Estado de IA',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.primaryText,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildStatItem(
                  'Predicciones',
                  stats['total_predictions'].toString(),
                  Icons.trending_up,
                  Colors.blue,
                ),
                _buildStatItem(
                  'Recomendaciones',
                  stats['active_recommendations'].toString(),
                  Icons.lightbulb,
                  Colors.orange,
                ),
                _buildStatItem(
                  'Consultas',
                  stats['consultations'].toString(),
                  Icons.chat,
                  Colors.green,
                ),
              ],
            ),
            if (stats['urgent_recommendations'] > 0) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.red.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.warning, color: Colors.red, size: 20),
                    const SizedBox(width: 8),
                    Text(
                      '${stats['urgent_recommendations']} recomendaciones urgentes',
                      style: const TextStyle(
                        color: Colors.red,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        );
      }),
    );
  }

  Widget _buildStatItem(
    String label,
    String value,
    IconData icon,
    Color color,
  ) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: color, size: 24),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        Text(
          label,
          style: const TextStyle(fontSize: 12, color: AppColors.secondaryText),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildFeatureCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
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
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color, size: 32),
            ),
            const SizedBox(height: 12),
            Text(
              title,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: AppColors.primaryText,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: const TextStyle(
                fontSize: 12,
                color: AppColors.secondaryText,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  void _updateAllAIData(AIController aiController) async {
    Get.snackbar(
      'Actualizando',
      'Generando predicciones y recomendaciones...',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: AppColors.primaryGreen.withOpacity(0.9),
      colorText: Colors.white,
      showProgressIndicator: true,
      isDismissible: false,
      duration: null, // No se cierra automáticamente
    );

    try {
      await aiController.updateAllAIData();

      // Cerrar snackbars de forma segura
      try {
        Get.closeAllSnackbars();
      } catch (e) {
        // Ignorar error de snackbar
      }

      Get.snackbar(
        '✅ Completado',
        'Datos de IA actualizados exitosamente',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green,
        colorText: Colors.white,
        duration: const Duration(seconds: 3),
      );
    } catch (e) {
      Get.closeAllSnackbars();
      Get.snackbar(
        '❌ Error',
        'No se pudieron actualizar los datos: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
        duration: const Duration(seconds: 5),
      );
    }
  }
}
