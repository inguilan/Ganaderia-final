import 'package:flutter/material.dart';

import 'dashboard_page.dart';

class HomeMenuPage extends StatelessWidget {
  const HomeMenuPage({super.key});

  @override
  Widget build(BuildContext context) {
    // Si aún se navega aquí, mostrar directamente el Dashboard para evitar
    // pantallas intermedias duplicadas.
    return const DashboardPage();
  }
}
