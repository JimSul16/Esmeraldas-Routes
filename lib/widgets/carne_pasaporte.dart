import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../logic/carne.dart';
import '../logic/niveles.dart';
import '../theme.dart';

/// Carne del Pasaporte Esmeraldeno. Al tocarlo se voltea en 3D y muestra
/// un codigo QR con los datos publicos del pasaporte.
class CarnePasaporte extends StatefulWidget {
  const CarnePasaporte({
    super.key,
    required this.numero,
    required this.nombre,
    required this.nivel,
    required this.sellos,
    required this.totalLugares,
    this.conCuenta = false,
  });

  final String numero;
  final String nombre;
  final Nivel nivel;
  final int sellos;
  final int totalLugares;

  /// true si el numero viene de la cuenta en la nube.
  final bool conCuenta;

  @override
  State<CarnePasaporte> createState() => _CarnePasaporteState();
}

class _CarnePasaporteState extends State<CarnePasaporte>
    with SingleTickerProviderStateMixin {
  late final _giro = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 650),
  );
  late final _curva = CurvedAnimation(
    parent: _giro,
    curve: Curves.easeInOutCubic,
  );

  @override
  void dispose() {
    _giro.dispose();
    super.dispose();
  }

  void _voltear() {
    HapticFeedback.selectionClick();
    if (MediaQuery.of(context).disableAnimations) {
      _giro.value = _giro.value < 0.5 ? 1 : 0;
      return;
    }
    _giro.isCompleted || _giro.value > 0.5 ? _giro.reverse() : _giro.forward();
  }

  @override
  Widget build(BuildContext context) {
    final verReverso = _giro.value >= 0.5;
    return Semantics(
      button: true,
      label:
          'Carné del pasaporte ${widget.numero}. Toca para '
          '${verReverso ? 'ver el frente' : 'ver el código QR'}.',
      child: GestureDetector(
        onTap: _voltear,
        child: AspectRatio(
          aspectRatio: 1.6,
          child: AnimatedBuilder(
            animation: _curva,
            builder: (context, _) {
              final angulo = _curva.value * pi;
              final reverso = angulo > pi / 2;
              return Transform(
                alignment: Alignment.center,
                transform: Matrix4.identity()
                  ..setEntry(3, 2, 0.0012) // perspectiva
                  ..rotateY(angulo),
                child: reverso
                    ? Transform(
                        alignment: Alignment.center,
                        transform: Matrix4.rotationY(pi),
                        child: _Reverso(widget: widget),
                      )
                    : _Frente(widget: widget),
              );
            },
          ),
        ),
      ),
    );
  }
}

BoxDecoration _fondo(BuildContext context) {
  // Colores fijos: en tema oscuro el primario es claro y el texto blanco
  // perdia contraste.
  return BoxDecoration(
    borderRadius: BorderRadius.circular(TemaApp.radio + 2),
    gradient: const LinearGradient(
      colors: [ColoresApp.manglar, Color(0xFF0B7480), Color(0xFF0A8C99)],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ),
    boxShadow: [
      BoxShadow(
        color: Colors.black.withValues(alpha: 0.25),
        blurRadius: 16,
        offset: const Offset(0, 8),
      ),
    ],
  );
}

class _Frente extends StatelessWidget {
  const _Frente({required this.widget});
  final CarnePasaporte widget;

  @override
  Widget build(BuildContext context) {
    final texto = Theme.of(context).textTheme;
    const blanco = Colors.white;
    const tenue = Colors.white70;
    return Container(
      decoration: _fondo(context),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          // Olas decorativas.
          Positioned.fill(child: CustomPaint(painter: _Olas())),
          Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.menu_book, color: blanco, size: 20),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'PASAPORTE ESMERALDEÑO',
                        style: texto.labelLarge?.copyWith(
                          color: blanco,
                          letterSpacing: 1.6,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const Icon(Icons.qr_code_2, color: tenue, size: 20),
                  ],
                ),
                const Spacer(),
                Text(
                  'Titular',
                  style: texto.labelSmall?.copyWith(color: tenue),
                ),
                Text(
                  widget.nombre,
                  style: texto.headlineSmall?.copyWith(color: blanco),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    _Dato(etiqueta: 'N.º', valor: widget.numero),
                    _Dato(etiqueta: 'Nivel', valor: widget.nivel.nombre),
                    _Dato(
                      etiqueta: 'Sellos',
                      valor: '${widget.sellos}/${widget.totalLugares}',
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Dato extends StatelessWidget {
  const _Dato({required this.etiqueta, required this.valor});
  final String etiqueta;
  final String valor;

  @override
  Widget build(BuildContext context) {
    final texto = Theme.of(context).textTheme;
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            etiqueta,
            style: texto.labelSmall?.copyWith(color: Colors.white70),
          ),
          Text(
            valor,
            style: texto.titleSmall?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w600,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

class _Reverso extends StatelessWidget {
  const _Reverso({required this.widget});
  final CarnePasaporte widget;

  @override
  Widget build(BuildContext context) {
    final texto = Theme.of(context).textTheme;
    final datos = textoQrCarne(
      numero: widget.numero,
      nombre: widget.nombre,
      sellos: widget.sellos,
      totalLugares: widget.totalLugares,
      nivel: widget.nivel.nombre,
    );
    return Container(
      decoration: _fondo(context),
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          AspectRatio(
            aspectRatio: 1,
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
              ),
              child: QrImageView(
                data: datos,
                padding: const EdgeInsets.all(8),
                errorCorrectionLevel: QrErrorCorrectLevel.M,
                semanticsLabel: 'Código QR del pasaporte',
                eyeStyle: const QrEyeStyle(
                  eyeShape: QrEyeShape.square,
                  color: ColoresApp.noche,
                ),
                dataModuleStyle: const QrDataModuleStyle(
                  dataModuleShape: QrDataModuleShape.square,
                  color: ColoresApp.noche,
                ),
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.numero,
                  style: texto.titleMedium?.copyWith(color: Colors.white),
                ),
                const SizedBox(height: 6),
                Text(
                  'Muestra este código para compartir tu nivel y tus sellos.',
                  style: texto.bodySmall?.copyWith(color: Colors.white),
                ),
                const SizedBox(height: 6),
                Text(
                  widget.conCuenta
                      ? 'Respaldado en tu cuenta.'
                      : 'Guardado en este teléfono.',
                  style: texto.labelSmall?.copyWith(color: Colors.white70),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Dos olas suaves en la parte inferior del carne.
class _Olas extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final pintura = Paint()..color = Colors.white.withValues(alpha: 0.08);
    for (final (alto, fase) in [(0.70, 0.0), (0.80, 1.4)]) {
      final camino = Path()..moveTo(0, size.height * alto);
      for (double x = 0; x <= size.width; x += 4) {
        camino.lineTo(
          x,
          size.height * alto +
              sin(x / size.width * 2 * pi + fase) * size.height * 0.05,
        );
      }
      camino
        ..lineTo(size.width, size.height)
        ..lineTo(0, size.height)
        ..close();
      canvas.drawPath(camino, pintura);
    }
  }

  @override
  bool shouldRepaint(_Olas oldDelegate) => false;
}
