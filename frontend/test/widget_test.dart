import 'package:flutter_test/flutter_test.dart';

import 'package:frontend/main.dart';

void main() {
  testWidgets('Muestra la pantalla de inicio de sesión al arrancar',
      (WidgetTester tester) async {
    await tester.pumpWidget(const ArgosApp());

    // Espera la animación inicial y el chequeo de sesión (falla sin backend,
    // así que debe terminar en la pantalla de login).
    await tester.pumpAndSettle();

    expect(find.text('Iniciar sesión'), findsOneWidget);
    expect(find.text('Número de control'), findsOneWidget);
    expect(find.text('Contraseña'), findsOneWidget);
  });
}
