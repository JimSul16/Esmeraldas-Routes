import 'package:esmeraldas_explorer/logic/niveles.dart';
import 'package:esmeraldas_explorer/widgets/carne_pasaporte.dart';
import 'package:esmeraldas_explorer/widgets/confeti.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:qr_flutter/qr_flutter.dart';

Widget _envolver(Widget hijo, {bool sinAnimaciones = false}) => MaterialApp(
      home: MediaQuery(
        data: MediaQueryData(disableAnimations: sinAnimaciones),
        child: Scaffold(
          body: Padding(padding: const EdgeInsets.all(20), child: hijo),
        ),
      ),
    );

const _carne = CarnePasaporte(
  numero: 'ESM-0A1B2C',
  nombre: 'Ana',
  nivel: Nivel.explorador,
  sellos: 4,
  totalLugares: 14,
);

void main() {
  testWidgets('el carne muestra los datos y al tocarlo el QR', (t) async {
    await t.pumpWidget(_envolver(_carne));
    expect(find.text('Ana'), findsOneWidget);
    expect(find.text('ESM-0A1B2C'), findsOneWidget);
    expect(find.text('Explorador'), findsOneWidget);
    expect(find.text('4/14'), findsOneWidget);
    expect(find.byType(QrImageView), findsNothing);

    await t.tap(find.byType(CarnePasaporte));
    await t.pumpAndSettle();
    expect(find.byType(QrImageView), findsOneWidget);
    expect(find.text('Guardado en este teléfono.'), findsOneWidget);

    await t.tap(find.byType(CarnePasaporte));
    await t.pumpAndSettle();
    expect(find.byType(QrImageView), findsNothing);
  });

  testWidgets('con animaciones reducidas el carne voltea sin giro',
      (t) async {
    await t.pumpWidget(_envolver(_carne, sinAnimaciones: true));
    await t.tap(find.byType(CarnePasaporte));
    await t.pump();
    expect(find.byType(QrImageView), findsOneWidget);
  });

  testWidgets('el confeti se pinta y termina', (t) async {
    await t.pumpWidget(_envolver(const Confeti(semilla: 1)));
    expect(find.byType(CustomPaint), findsWidgets);
    await t.pump(const Duration(milliseconds: 1400));
    await t.pumpAndSettle();
  });

  testWidgets('el confeti no aparece si se reducen las animaciones',
      (t) async {
    await t.pumpWidget(
        _envolver(const Confeti(semilla: 1), sinAnimaciones: true));
    expect(
        find.descendant(
            of: find.byType(Confeti), matching: find.byType(CustomPaint)),
        findsNothing);
  });
}
