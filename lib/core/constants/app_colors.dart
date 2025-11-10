import 'package:flutter/material.dart';

class AppColors {
  // Colores primarios para ganadería
  static const Color primaryGreen = Color(0xFF4CAF50); // Verde principal
  static const Color secondaryGreen = Color(0xFF81C784); // Verde secundario
  static const Color darkGreen = Color(0xFF388E3C); // Verde oscuro
  static const Color primaryPurple = Color(
    0xFF9C27B0,
  ); // Morado principal para compatibilidad
  static const Color lightPurple = Color(0xFFE1BEE7); // Morado claro
  static const Color pendingTask = Color(
    0xFFFF9800,
  ); // Color para tareas pendientes

  // Colores complementarios
  static const Color brown = Color(0xFF8D6E63); // Marrón tierra
  static const Color lightBrown = Color(0xFFBCAAA4); // Marrón claro
  static const Color cream = Color(0xFFF5F5DC); // Crema

  // Colores de estado
  static const Color success = Color(0xFF4CAF50);
  static const Color warning = Color(0xFFFF9800);
  static const Color error = Color(0xFFF44336);
  static const Color info = Color(0xFF2196F3);

  // Colores neutros
  static const Color white = Color(0xFFFFFFFF);
  static const Color lightGrey = Color(0xFFF5F5F5);
  static const Color grey = Color(0xFF9E9E9E);
  static const Color darkGrey = Color(0xFF424242);
  static const Color black = Color(0xFF212121);

  // Gradientes
  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [primaryGreen, secondaryGreen],
  );

  static const LinearGradient earthGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [brown, lightBrown],
  );

  // Colores específicos para tipos de animales
  static const Color cowColor = Color(0xFF795548); // Marrón para vacas
  static const Color calfColor = Color(
    0xFFFFB74D,
  ); // Naranja claro para terneros
  static const Color bullColor = Color(0xFF424242); // Gris oscuro para toros

  // Colores para potreros
  static const Color availablePasture = Color(0xFF8BC34A); // Verde claro
  static const Color occupiedPasture = Color(0xFFFF9800); // Naranja
  static const Color restingPasture = Color(0xFF9C27B0); // Púrpura
  static const Color maintenancePasture = Color(0xFFF44336); // Rojo

  // Background colors
  static const Color backgroundColor = Color(0xFFF1F8E9);
  static const Color cardBackground = Colors.white;

  // Text colors
  static const Color primaryText = Color(0xFF2E7D32);
  static const Color secondaryText = Color(0xFF558B2F);
  static const Color whiteText = Colors.white;
}
