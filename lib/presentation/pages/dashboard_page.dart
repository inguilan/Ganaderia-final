import 'package:animate_do/animate_do.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_feather_icons/flutter_feather_icons.dart';
import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/constants/app_colors.dart';
import '../controllers/auth_controller.dart';
import '../controllers/dashboard_controller.dart';
import '../widgets/custom_bottom_nav.dart';
import '../widgets/quick_actions.dart';
import 'animals/animals_page.dart';
import 'pastures/pastures_page.dart';
import 'production/production_page_new.dart';
import 'ai/ai_dashboard_page.dart';

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    final DashboardController controller = Get.find();

    return Scaffold(
      body: Obx(() {
        switch (controller.selectedIndex.value) {
          case 0:
            return _buildDashboard(controller);
          case 1:
            return const AnimalsPage();
          case 2:
            return const ProductionPageNew();
          case 3:
            return const PasturesPage();
          case 4:
            return const AIDashboardPage();
          default:
            return _buildDashboard(controller);
        }
      }),
      bottomNavigationBar: Obx(
        () => CustomBottomNav(
          currentIndex: controller.selectedIndex.value,
          onTap: controller.changeTab,
        ),
      ),
    );
  }

  Widget _buildDashboard(DashboardController controller) {
    return RefreshIndicator(
      onRefresh: controller.refreshAll,
      child: CustomScrollView(
        slivers: [
          _buildAppBar(controller),
          SliverPadding(
            padding: const EdgeInsets.all(16),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                _buildStatsGrid(controller),
                const SizedBox(height: 20),
                _buildAveragesCard(controller),
                const SizedBox(height: 20),
                _buildQuickActions(controller),
                const SizedBox(height: 20),
                _buildMilkProductionChart(controller),
                const SizedBox(height: 20),
                _buildWeightChart(controller),
                const SizedBox(height: 100), // Space for bottom nav
              ]),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAppBar(DashboardController controller) {
    final AuthController authController = Get.find<AuthController>();

    return SliverAppBar(
      expandedHeight: 100,
      floating: false,
      pinned: true,
      elevation: 0,
      backgroundColor: AppColors.primaryGreen,
      flexibleSpace: FlexibleSpaceBar(
        centerTitle: false,
        titlePadding: const EdgeInsets.only(left: 16, bottom: 16),
        title: Row(
          children: [
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '¡Hola, ${authController.userName}! 👋',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    Supabase.instance.client.auth.currentUser?.email ??
                        'Usuario',
                    style: const TextStyle(fontSize: 10, color: Colors.white70),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
        background: Container(
          decoration: const BoxDecoration(gradient: AppColors.primaryGradient),
        ),
      ),
      actions: [
        IconButton(
          icon: const Icon(FeatherIcons.bell),
          onPressed: () {
            // TODO: Implementar notificaciones
          },
        ),
        PopupMenuButton<String>(
          icon: const Icon(FeatherIcons.moreVertical, color: Colors.white),
          onSelected: (value) {
            if (value == 'logout') {
              _showLogoutDialog();
            } else if (value == 'profile') {
              _showProfileDialog();
            }
          },
          itemBuilder: (BuildContext context) => [
            const PopupMenuItem<String>(
              value: 'profile',
              child: Row(
                children: [
                  Icon(FeatherIcons.user, size: 18),
                  SizedBox(width: 12),
                  Text('Mi Perfil'),
                ],
              ),
            ),
            const PopupMenuItem<String>(
              value: 'logout',
              child: Row(
                children: [
                  Icon(FeatherIcons.logOut, size: 18, color: Colors.red),
                  SizedBox(width: 12),
                  Text('Cerrar Sesión', style: TextStyle(color: Colors.red)),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }

  void _showLogoutDialog() {
    final AuthController authController = Get.find<AuthController>();

    showDialog(
      context: Get.context!,
      builder: (BuildContext context) => AlertDialog(
        title: const Text('Cerrar Sesión'),
        content: const Text('¿Estás seguro de que deseas cerrar sesión?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop();
              authController.signOut();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('Cerrar Sesión'),
          ),
        ],
      ),
    );
  }

  void _showProfileDialog() {
    final AuthController authController = Get.find<AuthController>();
    final DashboardController dashboardController =
        Get.find<DashboardController>();

    showDialog(
      context: Get.context!,
      builder: (BuildContext context) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Container(
          constraints: BoxConstraints(
            maxWidth: 500,
            maxHeight: MediaQuery.of(Get.context!).size.height * 0.85,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Header con gradiente
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(24),
                  decoration: const BoxDecoration(
                    gradient: AppColors.primaryGradient,
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(20),
                      topRight: Radius.circular(20),
                    ),
                  ),
                  child: Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          FeatherIcons.user,
                          size: 48,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        authController.userName,
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        authController.userEmail,
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.white.withOpacity(0.9),
                        ),
                      ),
                    ],
                  ),
                ),
                // Estadísticas del usuario
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          const Icon(
                            FeatherIcons.barChart2,
                            size: 18,
                            color: AppColors.primaryGreen,
                          ),
                          const SizedBox(width: 8),
                          const Text(
                            'Tus Estadísticas',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Obx(
                        () => Row(
                          children: [
                            Expanded(
                              child: _buildProfileStat(
                                icon: FeatherIcons.users,
                                label: 'Animales',
                                value: dashboardController.totalAnimals
                                    .toString(),
                                color: const Color(0xFF667eea),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _buildProfileStat(
                                icon: FeatherIcons.map,
                                label: 'Potreros',
                                value: dashboardController.totalPastures
                                    .toString(),
                                color: const Color(0xFF4facfe),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      Obx(
                        () => Row(
                          children: [
                            Expanded(
                              child: _buildProfileStat(
                                icon: FeatherIcons.droplet,
                                label: 'Leche Hoy',
                                value:
                                    '${dashboardController.todayMilkProduction.toStringAsFixed(1)}L',
                                color: const Color(0xFF43e97b),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _buildProfileStat(
                                icon: Icons.agriculture,
                                label: 'Vacas',
                                value: dashboardController.totalCows.toString(),
                                color: const Color(0xFFf5576c),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),
                      const Divider(),
                      const SizedBox(height: 12),
                      // Opciones
                      ListTile(
                        leading: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: AppColors.info.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Icon(
                            FeatherIcons.settings,
                            color: AppColors.info,
                            size: 20,
                          ),
                        ),
                        title: const Text('Configuración'),
                        subtitle: const Text('Ajustes de la aplicación'),
                        trailing: const Icon(
                          FeatherIcons.chevronRight,
                          size: 20,
                        ),
                        onTap: () {
                          if (Get.isDialogOpen!) Get.back();
                          Get.snackbar(
                            'Próximamente',
                            'Configuración estará disponible pronto',
                            snackPosition: SnackPosition.BOTTOM,
                            backgroundColor: AppColors.info,
                            colorText: Colors.white,
                          );
                        },
                      ),
                      ListTile(
                        leading: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: AppColors.warning.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Icon(
                            FeatherIcons.helpCircle,
                            color: AppColors.warning,
                            size: 20,
                          ),
                        ),
                        title: const Text('Ayuda'),
                        subtitle: const Text('Centro de soporte'),
                        trailing: const Icon(
                          FeatherIcons.chevronRight,
                          size: 20,
                        ),
                        onTap: () {
                          if (Get.isDialogOpen!) Get.back();
                          Get.snackbar(
                            'Ayuda',
                            'Para soporte, contacta a soporte@ganaderia.com',
                            snackPosition: SnackPosition.BOTTOM,
                            backgroundColor: AppColors.warning,
                            colorText: Colors.white,
                            duration: const Duration(seconds: 4),
                          );
                        },
                      ),
                    ],
                  ),
                ),
                // Botón cerrar
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                  child: SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () => Navigator.of(context).pop(),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryGreen,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text(
                        'Cerrar',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildProfileStat({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3), width: 1),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: const TextStyle(fontSize: 11, color: AppColors.grey),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsGrid(DashboardController controller) {
    return FadeInUp(
      duration: const Duration(milliseconds: 500),
      child: LayoutBuilder(
        builder: (context, constraints) {
          // Responsive: 2 columnas en móvil, 4 en tablet/desktop
          final crossAxisCount = constraints.maxWidth > 600 ? 4 : 2;
          final childAspectRatio = constraints.maxWidth > 600
              ? 1.2
              : 0.6; // Aún más compacto para móviles

          return Obx(
            () => GridView.count(
              crossAxisCount: crossAxisCount,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 8, // Reducido de 12 a 8
              mainAxisSpacing: 8, // Reducido de 12 a 8
              childAspectRatio: childAspectRatio,
              children: [
                _buildEnhancedStatCard(
                  title: 'Total Animales',
                  value: controller.totalAnimals.toString(),
                  icon: FeatherIcons.users,
                  gradient: const LinearGradient(
                    colors: [Color(0xFF667eea), Color(0xFF764ba2)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  onTap: controller.goToAnimals,
                ),
                _buildEnhancedStatCard(
                  title: 'Vacas',
                  value: controller.totalCows.toString(),
                  icon: Icons.agriculture,
                  gradient: const LinearGradient(
                    colors: [Color(0xFFf093fb), Color(0xFFf5576c)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  onTap: controller.goToAnimals,
                ),
                _buildEnhancedStatCard(
                  title: 'Potreros',
                  value:
                      '${controller.availablePastures}/${controller.totalPastures}',
                  subtitle: '${controller.availablePastures} disponibles',
                  icon: FeatherIcons.map,
                  gradient: const LinearGradient(
                    colors: [Color(0xFF4facfe), Color(0xFF00f2fe)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  onTap: controller.goToPastures,
                ),
                _buildEnhancedStatCard(
                  title: 'Leche Hoy',
                  value: controller.todayMilkProduction.toStringAsFixed(1),
                  subtitle: 'Litros',
                  icon: FeatherIcons.droplet,
                  gradient: const LinearGradient(
                    colors: [Color(0xFF43e97b), Color(0xFF38f9d7)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  onTap: controller.goToProduction,
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildEnhancedStatCard({
    required String title,
    required String value,
    String? subtitle,
    required IconData icon,
    required Gradient gradient,
    required VoidCallback onTap,
  }) {
    return Card(
      elevation: 4,
      shadowColor: Colors.black26,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          decoration: BoxDecoration(
            gradient: gradient,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Padding(
            padding: const EdgeInsets.all(10), // Reducido de 12 a 10
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        title,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12, // Reducido de 13 a 12
                          fontWeight: FontWeight.w500,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(icon, color: Colors.white, size: 18),
                    ),
                  ],
                ),
                const SizedBox(height: 2), // Reducido de 4 a 2
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        value,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 18, // Reducido de 22 a 18
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    if (subtitle != null)
                      Text(
                        subtitle,
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.9),
                          fontSize: 11,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildQuickActions(DashboardController controller) {
    return FadeInUp(
      duration: const Duration(milliseconds: 600),
      child: QuickActions(
        onAnimalTap: controller.goToAnimals,
        onProductionTap: controller.goToProduction,
        onPastureTap: controller.goToPastures,
      ),
    );
  }

  Widget _buildAveragesCard(DashboardController controller) {
    return FadeInUp(
      duration: const Duration(milliseconds: 550),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Row(
                children: [
                  Icon(FeatherIcons.barChart2, color: AppColors.primaryGreen),
                  SizedBox(width: 8),
                  Text(
                    'Promedios',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              LayoutBuilder(
                builder: (context, constraints) {
                  // Responsive: columna en móvil pequeño, fila en más grande
                  if (constraints.maxWidth > 400) {
                    return Obx(
                      () => Row(
                        children: [
                          Expanded(
                            child: _buildAverageItem(
                              icon: FeatherIcons.droplet,
                              label: 'Leche (7 días)',
                              value:
                                  '${controller.avgMilkLast7Days.toStringAsFixed(1)} L',
                              color: AppColors.info,
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: _buildAverageItem(
                              icon: FeatherIcons.activity,
                              label: 'Peso (30 días)',
                              value:
                                  '${controller.avgWeightLast30Days.toStringAsFixed(1)} kg',
                              color: AppColors.warning,
                            ),
                          ),
                        ],
                      ),
                    );
                  } else {
                    return Obx(
                      () => Column(
                        children: [
                          _buildAverageItem(
                            icon: FeatherIcons.droplet,
                            label: 'Leche (7 días)',
                            value:
                                '${controller.avgMilkLast7Days.toStringAsFixed(1)} L',
                            color: AppColors.info,
                          ),
                          const SizedBox(height: 12),
                          _buildAverageItem(
                            icon: FeatherIcons.activity,
                            label: 'Peso (30 días)',
                            value:
                                '${controller.avgWeightLast30Days.toStringAsFixed(1)} kg',
                            color: AppColors.warning,
                          ),
                        ],
                      ),
                    );
                  }
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAverageItem({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 16, color: color),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  label,
                  style: TextStyle(fontSize: 12, color: AppColors.grey),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMilkProductionChart(DashboardController controller) {
    return FadeInUp(
      duration: const Duration(milliseconds: 800),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(FeatherIcons.trendingUp, color: AppColors.info),
                  const SizedBox(width: 8),
                  const Expanded(
                    child: Text(
                      'Producción de Leche (7 días)',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  TextButton(
                    onPressed: controller.goToProduction,
                    child: const Text(
                      'Ver más',
                      style: TextStyle(
                        color: AppColors.primaryGreen,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Obx(() {
                final milkData = controller.dailyMilkProduction;
                if (milkData.isEmpty) {
                  return Container(
                    height: 200,
                    child: const Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            FeatherIcons.droplet,
                            size: 48,
                            color: AppColors.grey,
                          ),
                          SizedBox(height: 16),
                          Text(
                            'Sin datos de producción',
                            style: TextStyle(
                              color: AppColors.grey,
                              fontSize: 16,
                            ),
                          ),
                          Text(
                            'Registra la primera producción para ver el gráfico',
                            style: TextStyle(
                              color: AppColors.darkGrey,
                              fontSize: 12,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  );
                }

                return SizedBox(
                  height: 250,
                  child: LineChart(
                    LineChartData(
                      gridData: FlGridData(
                        show: true,
                        drawVerticalLine: true,
                        horizontalInterval: 10,
                        verticalInterval: 1,
                        getDrawingHorizontalLine: (value) {
                          return FlLine(
                            color: AppColors.grey.withOpacity(0.2),
                            strokeWidth: 1,
                          );
                        },
                        getDrawingVerticalLine: (value) {
                          return FlLine(
                            color: AppColors.grey.withOpacity(0.2),
                            strokeWidth: 1,
                          );
                        },
                      ),
                      titlesData: FlTitlesData(
                        show: true,
                        rightTitles: const AxisTitles(
                          sideTitles: SideTitles(showTitles: false),
                        ),
                        topTitles: const AxisTitles(
                          sideTitles: SideTitles(showTitles: false),
                        ),
                        bottomTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            reservedSize: 30,
                            interval: 1,
                            getTitlesWidget: (double value, TitleMeta meta) {
                              if (value.toInt() >= milkData.length) {
                                return const Text('');
                              }
                              final date = DateTime.parse(
                                milkData[value.toInt()]['date'],
                              );
                              return Padding(
                                padding: const EdgeInsets.only(top: 8.0),
                                child: Text(
                                  '${date.day}/${date.month}',
                                  style: const TextStyle(
                                    color: AppColors.grey,
                                    fontSize: 10,
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                        leftTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            interval: 10,
                            getTitlesWidget: (double value, TitleMeta meta) {
                              return Text(
                                '${value.toInt()}L',
                                style: const TextStyle(
                                  color: AppColors.grey,
                                  fontSize: 10,
                                ),
                              );
                            },
                            reservedSize: 42,
                          ),
                        ),
                      ),
                      borderData: FlBorderData(
                        show: true,
                        border: Border.all(
                          color: AppColors.grey.withOpacity(0.2),
                          width: 1,
                        ),
                      ),
                      minX: 0,
                      maxX: (milkData.length - 1).toDouble(),
                      minY: 0,
                      maxY:
                          milkData
                              .map(
                                (d) =>
                                    (d['total_liters'] as num?)?.toDouble() ??
                                    0.0,
                              )
                              .reduce((a, b) => a > b ? a : b) *
                          1.2,
                      lineBarsData: [
                        LineChartBarData(
                          spots: milkData.asMap().entries.map((entry) {
                            return FlSpot(
                              entry.key.toDouble(),
                              (entry.value['total_liters'] as num?)
                                      ?.toDouble() ??
                                  0.0,
                            );
                          }).toList(),
                          isCurved: true,
                          color: AppColors.info,
                          barWidth: 3,
                          isStrokeCapRound: true,
                          dotData: const FlDotData(show: true),
                          belowBarData: BarAreaData(
                            show: true,
                            color: AppColors.info.withOpacity(0.15),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildWeightChart(DashboardController controller) {
    return FadeInUp(
      duration: const Duration(milliseconds: 850),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(FeatherIcons.activity, color: AppColors.warning),
                  const SizedBox(width: 8),
                  const Expanded(
                    child: Text(
                      'Peso Promedio Semanal',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  TextButton(
                    onPressed: controller.goToProduction,
                    child: const Text(
                      'Ver más',
                      style: TextStyle(
                        color: AppColors.primaryGreen,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Obx(() {
                final weightData = controller.weightTrend;
                if (weightData.isEmpty) {
                  return Container(
                    height: 200,
                    child: const Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            FeatherIcons.activity,
                            size: 48,
                            color: AppColors.grey,
                          ),
                          SizedBox(height: 16),
                          Text(
                            'Sin datos de peso',
                            style: TextStyle(
                              color: AppColors.grey,
                              fontSize: 16,
                            ),
                          ),
                          Text(
                            'Registra el primer peso para ver el gráfico',
                            style: TextStyle(
                              color: AppColors.darkGrey,
                              fontSize: 12,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  );
                }

                return SizedBox(
                  height: 250,
                  child: LineChart(
                    LineChartData(
                      gridData: FlGridData(
                        show: true,
                        drawVerticalLine: true,
                        horizontalInterval: 50,
                        verticalInterval: 1,
                        getDrawingHorizontalLine: (value) {
                          return FlLine(
                            color: AppColors.grey.withOpacity(0.2),
                            strokeWidth: 1,
                          );
                        },
                        getDrawingVerticalLine: (value) {
                          return FlLine(
                            color: AppColors.grey.withOpacity(0.2),
                            strokeWidth: 1,
                          );
                        },
                      ),
                      titlesData: FlTitlesData(
                        show: true,
                        rightTitles: const AxisTitles(
                          sideTitles: SideTitles(showTitles: false),
                        ),
                        topTitles: const AxisTitles(
                          sideTitles: SideTitles(showTitles: false),
                        ),
                        bottomTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            reservedSize: 30,
                            interval: 1,
                            getTitlesWidget: (double value, TitleMeta meta) {
                              if (value.toInt() >= weightData.length) {
                                return const Text('');
                              }
                              final week = weightData[value.toInt()]['week'];
                              return Padding(
                                padding: const EdgeInsets.only(top: 8.0),
                                child: Text(
                                  week.toString().split('-W').last,
                                  style: const TextStyle(
                                    color: AppColors.grey,
                                    fontSize: 10,
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                        leftTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            interval: 50,
                            getTitlesWidget: (double value, TitleMeta meta) {
                              return Text(
                                '${value.toInt()}kg',
                                style: const TextStyle(
                                  color: AppColors.grey,
                                  fontSize: 10,
                                ),
                              );
                            },
                            reservedSize: 42,
                          ),
                        ),
                      ),
                      borderData: FlBorderData(
                        show: true,
                        border: Border.all(
                          color: AppColors.grey.withOpacity(0.2),
                          width: 1,
                        ),
                      ),
                      minX: 0,
                      maxX: (weightData.length - 1).toDouble(),
                      minY:
                          weightData
                              .map(
                                (d) =>
                                    (d['average_weight'] as num?)?.toDouble() ??
                                    0.0,
                              )
                              .reduce((a, b) => a < b ? a : b) *
                          0.8,
                      maxY:
                          weightData
                              .map(
                                (d) =>
                                    (d['average_weight'] as num?)?.toDouble() ??
                                    0.0,
                              )
                              .reduce((a, b) => a > b ? a : b) *
                          1.2,
                      lineBarsData: [
                        LineChartBarData(
                          spots: weightData.asMap().entries.map((entry) {
                            return FlSpot(
                              entry.key.toDouble(),
                              (entry.value['average_weight'] as num?)
                                      ?.toDouble() ??
                                  0.0,
                            );
                          }).toList(),
                          isCurved: true,
                          color: AppColors.warning,
                          barWidth: 3,
                          isStrokeCapRound: true,
                          dotData: const FlDotData(show: true),
                          belowBarData: BarAreaData(
                            show: true,
                            color: AppColors.warning.withOpacity(0.15),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ],
          ),
        ),
      ),
    );
  }
}
