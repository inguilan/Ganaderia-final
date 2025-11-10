import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:get/get.dart';

import 'core/config/supabase_config.dart';
import 'core/constants/app_colors.dart';
import 'presentation/controllers/ai/ai_controller.dart';
import 'presentation/controllers/animal_controller.dart';
import 'presentation/controllers/auth_controller.dart';
import 'presentation/controllers/dashboard_controller.dart';
import 'presentation/controllers/pasture_controller.dart';
import 'presentation/controllers/production_controller.dart';
import 'presentation/pages/auth_gate.dart';
import 'presentation/pages/auth_page.dart';
import 'presentation/pages/dashboard_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  String? initError;
  try {
    // Cargar variables de entorno
    await dotenv.load(fileName: ".env");

    // Initialize Supabase
    await SupabaseConfig.initialize();
    // Register global AuthController
    Get.put(AuthController(), permanent: true);
  } catch (e) {
    initError = e.toString();
    // Keep going to show an error screen instead of letting the app run with an uninitialized client.
    print('Error initializing app: $e');
  }

  // Initialize controllers
  _initializeControllers();

  runApp(MyApp(initError: initError));
}

void _initializeControllers() {
  Get.put(AuthController());
  Get.put(AnimalController());
  Get.put(PastureController());
  Get.put(ProductionController());
  Get.put(AIController());
  Get.put(DashboardController());
}

class MyApp extends StatelessWidget {
  final String? initError;
  const MyApp({super.key, this.initError});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'Ganadería App',
      theme: ThemeData(
        primarySwatch: Colors.green,
        primaryColor: AppColors.primaryGreen,
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.primaryGreen,
          brightness: Brightness.light,
        ),
        scaffoldBackgroundColor: AppColors.backgroundColor,
        useMaterial3: true,
        fontFamily: 'Roboto',
      ),
      home: initError == null
          ? const AuthGate()
          : ErrorPage(message: initError!),
      debugShowCheckedModeBanner: false,
    );
  }
}

// Widget para manejar el estado de autenticación
class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    final AuthController authController = Get.find<AuthController>();

    return Obx(() {
      // Si el usuario está autenticado, mostrar el dashboard
      if (authController.isAuthenticated) {
        return const DashboardPage();
      }
      // Si no está autenticado, mostrar el login
      return const AuthPage();
    });
  }
}

class ErrorPage extends StatelessWidget {
  final String message;
  const ErrorPage({super.key, required this.message});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.red[900],
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Text(
            'Error initializing app:\n$message',
            style: const TextStyle(
              color: Colors.yellow,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }
}
