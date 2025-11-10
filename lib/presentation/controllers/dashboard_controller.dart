import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'animal_controller.dart';
import 'pasture_controller.dart';
import 'production_controller.dart';
import 'ai/ai_controller.dart';

class DashboardController extends GetxController {
  final RxInt selectedIndex = 0.obs;
  final RxBool isLoading = false.obs;

  // Controllers de las otras secciones
  late final AnimalController animalController;
  late final PastureController pastureController;
  late final ProductionController productionController;
  late final AIController aiController;

  // Estadísticas generales
  final RxMap<String, dynamic> farmStats = <String, dynamic>{}.obs;
  final RxList<Map<String, dynamic>> milkTrend = <Map<String, dynamic>>[].obs;
  final RxList<Map<String, dynamic>> weightTrend = <Map<String, dynamic>>[].obs;

  final _supabase = Supabase.instance.client;

  @override
  void onInit() {
    super.onInit();
    _initializeControllers();
    // loadDashboardData(); // Removido - se carga cuando el usuario se autentica
  }

  void _initializeControllers() {
    animalController = Get.find<AnimalController>();
    pastureController = Get.find<PastureController>();
    productionController = Get.find<ProductionController>();
    aiController = Get.find<AIController>();
  }

  Future<void> loadDashboardData() async {
    try {
      isLoading(true);
      await Future.wait([
        _loadFarmStatistics(),
        _loadMilkTrend(),
        _loadWeightTrend(),
      ]);
    } catch (e) {
      print('Error loading dashboard data: $e');
      Get.snackbar(
        'Error',
        'No se pudieron cargar las estadísticas',
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isLoading(false);
    }
  }

  Future<void> _loadFarmStatistics() async {
    try {
      final userId = _supabase.auth.currentUser?.id;
      if (userId == null) {
        print('❌ No user logged in');
        return;
      }

      // Contar animales DEL USUARIO
      final animalsResponse = await _supabase
          .from('animals')
          .select('*')
          .eq('user_id', userId);
      final animalsCount = animalsResponse.length;

      final cowsResponse = await _supabase
          .from('animals')
          .select('*')
          .eq('user_id', userId)
          .eq('type', 'vaca');
      final cowsCount = cowsResponse.length;

      final calvesResponse = await _supabase
          .from('animals')
          .select('*')
          .eq('user_id', userId)
          .inFilter('type', ['ternero', 'ternera']);
      final calvesCount = calvesResponse.length;

      // Contar potreros DEL USUARIO
      final pasturesResponse = await _supabase
          .from('pastures')
          .select('*')
          .eq('user_id', userId);
      final pasturesCount = pasturesResponse.length;

      final availablePasturesResponse = await _supabase
          .from('pastures')
          .select('*')
          .eq('user_id', userId)
          .eq('status', 'disponible');
      final availablePasturesCount = availablePasturesResponse.length;

      // Producción de leche hoy DEL USUARIO
      final todayMilk = await _supabase
          .from('production_records')
          .select('milk_liters')
          .eq('user_id', userId)
          .eq('record_type', 'leche')
          .eq('record_date', DateTime.now().toIso8601String().split('T')[0]);

      double totalMilkToday = 0;
      for (var record in todayMilk) {
        totalMilkToday += (record['milk_liters'] as num?)?.toDouble() ?? 0.0;
      }

      // Promedio de leche últimos 7 días DEL USUARIO
      final last7DaysMilk = await _supabase
          .from('production_records')
          .select('milk_liters')
          .eq('user_id', userId)
          .eq('record_type', 'leche')
          .gte(
            'record_date',
            DateTime.now()
                .subtract(const Duration(days: 7))
                .toIso8601String()
                .split('T')[0],
          );

      double totalMilk7Days = 0;
      for (var record in last7DaysMilk) {
        totalMilk7Days += (record['milk_liters'] as num?)?.toDouble() ?? 0.0;
      }
      double avgMilk7Days = last7DaysMilk.isNotEmpty ? totalMilk7Days / 7 : 0.0;

      // Promedio de peso últimos 30 días DEL USUARIO
      final last30DaysWeight = await _supabase
          .from('production_records')
          .select('weight_kg')
          .eq('user_id', userId)
          .eq('record_type', 'peso')
          .gte(
            'record_date',
            DateTime.now()
                .subtract(const Duration(days: 30))
                .toIso8601String()
                .split('T')[0],
          );

      double totalWeight = 0;
      int weightCount = 0;
      for (var record in last30DaysWeight) {
        final weight = (record['weight_kg'] as num?)?.toDouble();
        if (weight != null) {
          totalWeight += weight;
          weightCount++;
        }
      }
      double avgWeight30Days = weightCount > 0
          ? totalWeight / weightCount
          : 0.0;

      farmStats.value = {
        'total_animals': animalsCount,
        'total_cows': cowsCount,
        'total_calves': calvesCount,
        'total_pastures': pasturesCount,
        'available_pastures': availablePasturesCount,
        'today_milk_production': totalMilkToday,
        'avg_milk_last_7_days': avgMilk7Days,
        'avg_weight_last_30_days': avgWeight30Days,
      };

      print('📊 Farm Stats loaded: $farmStats');
    } catch (e) {
      print('❌ Error loading farm statistics: $e');
    }
  }

  Future<void> _loadMilkTrend() async {
    try {
      final userId = _supabase.auth.currentUser?.id;
      if (userId == null) return;

      final sevenDaysAgo = DateTime.now().subtract(const Duration(days: 7));
      final dateString =
          '${sevenDaysAgo.year}-${sevenDaysAgo.month.toString().padLeft(2, '0')}-${sevenDaysAgo.day.toString().padLeft(2, '0')}';

      final response = await _supabase
          .from('production_records')
          .select('record_date, milk_liters')
          .eq('user_id', userId)
          .eq('record_type', 'leche')
          .gte('record_date', dateString)
          .order('record_date', ascending: true);

      // Agrupar por fecha
      final Map<String, double> grouped = {};
      for (var record in response) {
        final date = record['record_date'] as String;
        final liters = (record['milk_liters'] as num?)?.toDouble() ?? 0.0;
        grouped[date] = (grouped[date] ?? 0.0) + liters;
      }

      milkTrend.value = grouped.entries
          .map((e) => {'date': e.key, 'total_liters': e.value})
          .toList();

      print('📈 Milk Trend loaded: ${milkTrend.length} days');
    } catch (e) {
      print('❌ Error loading milk trend: $e');
    }
  }

  Future<void> _loadWeightTrend() async {
    try {
      final userId = _supabase.auth.currentUser?.id;
      if (userId == null) return;

      final thirtyDaysAgo = DateTime.now().subtract(const Duration(days: 30));
      final dateString =
          '${thirtyDaysAgo.year}-${thirtyDaysAgo.month.toString().padLeft(2, '0')}-${thirtyDaysAgo.day.toString().padLeft(2, '0')}';

      final response = await _supabase
          .from('production_records')
          .select('record_date, weight_kg')
          .eq('user_id', userId)
          .eq('record_type', 'peso')
          .gte('record_date', dateString)
          .order('record_date', ascending: true);

      // Calcular promedio por semana
      final Map<String, List<double>> weekly = {};
      for (var record in response) {
        final date = DateTime.parse(record['record_date'] as String);
        final weekKey = '${date.year}-W${((date.day - 1) / 7).floor() + 1}';
        final weight = (record['weight_kg'] as num?)?.toDouble() ?? 0.0;

        if (!weekly.containsKey(weekKey)) {
          weekly[weekKey] = [];
        }
        weekly[weekKey]!.add(weight);
      }

      weightTrend.value = weekly.entries
          .map(
            (e) => {
              'week': e.key,
              'average_weight':
                  e.value.reduce((a, b) => a + b) / e.value.length,
            },
          )
          .toList();

      print('📊 Weight Trend loaded: ${weightTrend.length} weeks');
    } catch (e) {
      print('❌ Error loading weight trend: $e');
    }
  }

  void changeTab(int index) {
    selectedIndex.value = index;
  }

  Future<void> refreshAll() async {
    await loadDashboardData();
  }

  // Getters para estadísticas rápidas desde farm_statistics
  int get totalAnimals => (farmStats['total_animals'] as int?) ?? 0;
  int get totalCows => (farmStats['total_cows'] as int?) ?? 0;
  int get totalCalves => (farmStats['total_calves'] as int?) ?? 0;
  int get totalPastures => (farmStats['total_pastures'] as int?) ?? 0;
  int get availablePastures => (farmStats['available_pastures'] as int?) ?? 0;
  double get todayMilkProduction =>
      (farmStats['today_milk_production'] as num?)?.toDouble() ?? 0.0;
  double get avgMilkLast7Days =>
      (farmStats['avg_milk_last_7_days'] as num?)?.toDouble() ?? 0.0;
  double get avgWeightLast30Days =>
      (farmStats['avg_weight_last_30_days'] as num?)?.toDouble() ?? 0.0;

  // Getter para datos de producción diaria
  List<Map<String, dynamic>> get dailyMilkProduction => milkTrend;

  // Métodos de navegación
  void goToAnimals() => changeTab(1);
  void goToProduction() => changeTab(2);
  void goToPastures() => changeTab(3);
  void goToDashboard() => changeTab(0);
}
