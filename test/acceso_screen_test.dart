import 'package:esmeraldas_explorer/screens/cuenta/acceso_screen.dart';
import 'package:esmeraldas_explorer/state/cuenta_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'apoyo/servicio_cuenta_falso.dart';

Widget _app(CuentaProvider cuenta, {bool registrar = false}) =>
    ChangeNotifierProvider.value(
      value: cuenta,
      child: MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: TextButton(
                onPressed: () => Navigator.of(context).push(MaterialPageRoute(
                    builder: (_) => AccesoScreen(registrar: registrar))),
                child: const Text('abrir'),
              ),
            ),
          ),
        ),
      ),
    );

Future<void> _abrir(WidgetTester t) async {
  // Pantalla de telefono (412 x 915 dp) para que todo el formulario quepa.
  t.view.physicalSize = const Size(1236, 2745);
  t.view.devicePixelRatio = 3;
  addTearDown(t.view.reset);
  await t.pump();
  await t.tap(find.text('abrir'));
  await t.pumpAndSettle();
}

void main() {
  testWidgets('valida los campos antes de enviar', (t) async {
    await t.pumpWidget(_app(CuentaProvider(ServicioCuentaFalso())));
    await _abrir(t);

    await t.ensureVisible(find.widgetWithText(FilledButton, 'Entrar'));
    await t.tap(find.widgetWithText(FilledButton, 'Entrar'));
    await t.pumpAndSettle();
    expect(find.text('Escribe tu correo.'), findsOneWidget);
    expect(find.text('Escribe tu contraseña.'), findsOneWidget);
  });

  testWidgets('el modo crear cuenta muestra nombre y confirmacion', (t) async {
    await t.pumpWidget(_app(CuentaProvider(ServicioCuentaFalso())));
    await _abrir(t);
    expect(find.text('Tu nombre'), findsNothing);

    await t.tap(find.text('Crear cuenta'));
    await t.pumpAndSettle();
    expect(find.text('Tu nombre'), findsOneWidget);
    expect(find.text('Repite la contraseña'), findsOneWidget);
  });

  testWidgets('credenciales malas muestran el error en espanol', (t) async {
    final s = ServicioCuentaFalso()..cuentas['ana@correo.ec'] = 'playa2026';
    await t.pumpWidget(_app(CuentaProvider(s)));
    await _abrir(t);

    await t.enterText(find.byType(TextFormField).at(0), 'ana@correo.ec');
    await t.enterText(find.byType(TextFormField).at(1), 'otra1234');
    await t.ensureVisible(find.widgetWithText(FilledButton, 'Entrar'));
    await t.tap(find.widgetWithText(FilledButton, 'Entrar'));
    await t.pumpAndSettle();
    expect(find.text('Correo o contraseña incorrectos.'), findsOneWidget);
  });

  testWidgets('registro con codigo y luego vuelve con saludo', (t) async {
    final s = ServicioCuentaFalso(pideConfirmacion: true);
    await t.pumpWidget(_app(CuentaProvider(s), registrar: true));
    await _abrir(t);

    await t.enterText(find.widgetWithText(TextFormField, 'Tu nombre'), 'Ana');
    await t.enterText(
        find.widgetWithText(TextFormField, 'Correo'), 'ana@correo.ec');
    await t.enterText(
        find.widgetWithText(TextFormField, 'Contraseña'), 'playa2026');
    await t.enterText(
        find.widgetWithText(TextFormField, 'Repite la contraseña'),
        'playa2026');
    await t.ensureVisible(find.text('Crear mi pasaporte'));
    await t.tap(find.text('Crear mi pasaporte'));
    await t.pumpAndSettle();

    expect(find.text('Confirma tu correo'), findsOneWidget);
    await t.enterText(find.byType(TextFormField), '123456');
    await t.tap(find.text('Confirmar'));
    await t.pumpAndSettle();

    expect(find.byType(AccesoScreen), findsNothing);
    expect(find.text('¡Bienvenido, Ana!'), findsOneWidget);
  });

  testWidgets('al cambiar de modo se borran los errores del otro', (t) async {
    await t.pumpWidget(_app(CuentaProvider(ServicioCuentaFalso()),
        registrar: true));
    await _abrir(t);
    await t.ensureVisible(find.text('Crear mi pasaporte'));
    await t.tap(find.text('Crear mi pasaporte'));
    await t.pumpAndSettle();
    expect(find.text('Escribe una contraseña.'), findsOneWidget);

    await t.tap(find.text('Entrar').first);
    await t.pumpAndSettle();
    expect(find.text('Escribe una contraseña.'), findsNothing);
    expect(find.text('Escribe tu correo.'), findsNothing);
  });
}
