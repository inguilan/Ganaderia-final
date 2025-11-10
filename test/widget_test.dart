// Test básico para el Sistema de Ganadería.
//
// Para realizar interacciones con widgets en tu test, usa WidgetTester
// de flutter_test package. Por ejemplo, puedes enviar gestos de tap y scroll.
// También puedes usar WidgetTester para encontrar widgets hijos en el árbol,
// leer texto, y verificar que los valores de las propiedades son correctos.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:todo/main.dart';

void main() {
  testWidgets('Sistema Ganadero App Test', (WidgetTester tester) async {
    // Construir nuestra app y generar un frame.
    await tester.pumpWidget(const MyApp());

    // Verificar que el sistema ganadero se cargue correctamente
    // Buscar elementos básicos del sistema de autenticación
    expect(find.byType(MaterialApp), findsOneWidget);

    // Verificar que la app se construye sin errores
    await tester.pumpAndSettle();
  });
}
