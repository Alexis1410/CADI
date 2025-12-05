// test/widget_test.dart
//
// Prueba de interfaz para CADI:
// - Renderiza la pantalla de Login.
// - Verifica campos de correo y contraseña.
// - Simula el login (mock) y navega a Home.
// - Comprueba que aparecen tiles básicos en Home.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:cadi_app/main.dart';

void main() {
  testWidgets('Login muestra campos y navega a Home', (WidgetTester tester) async {
    // Monta la app CADI
    await tester.pumpWidget(const CadiApp());

    // Login visible
    expect(find.text('CADI'), findsOneWidget);
    expect(find.widgetWithText(TextFormField, 'Correo'), findsOneWidget);
    expect(find.widgetWithText(TextFormField, 'Contraseña'), findsOneWidget);
    expect(find.widgetWithText(FilledButton, 'Entrar'), findsOneWidget);

    // Ingresa credenciales válidas
    await tester.enterText(find.widgetWithText(TextFormField, 'Correo'), 'test@mail.com');
    await tester.enterText(find.widgetWithText(TextFormField, 'Contraseña'), '123456');

    // Toca "Entrar"
    await tester.tap(find.widgetWithText(FilledButton, 'Entrar'));

    // Espera animación/mock login y navegación
    await tester.pumpAndSettle(const Duration(milliseconds: 700));

    // Ya en Home: verifica elementos clave
    expect(find.text('CADI'), findsOneWidget);
    expect(find.text('Escanear'), findsOneWidget);
    expect(find.text('Inventario'), findsOneWidget);
    expect(find.text('Mermas'), findsOneWidget);
    expect(find.text('Dashboard'), findsOneWidget);
  });
}