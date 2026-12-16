import 'dart:math';

import 'package:flutter/material.dart';

import '../theme.dart';

/// Lluvia de confeti que se reproduce una vez al aparecer.
/// No captura toques y no se muestra si el sistema pide reducir animaciones.
class Confeti extends StatefulWidget {
  const Confeti({
    super.key,
    this.cantidad = 90,
    this.duracion = const Duration(milliseconds: 2800),
    this.semilla,
  });

  final int cantidad;
  final Duration duracion;

  /// Semilla fija para pruebas.
  final int? semilla;

  @override
  State<Confeti> createState() => _ConfetiState();
}

class _ConfetiState extends State<Confeti> with SingleTickerProviderStateMixin {
  late final _anim = AnimationController(
    vsync: this,
    duration: widget.duracion,
  );
  late final List<_Pieza> _piezas;

  static const _colores = [
    ColoresApp.turquesa,
    ColoresApp.coral,
    ColoresApp.manglar,
    Color(0xFFFFC857), // sol
    Color(0xFFFFFFFF),
  ];

  @override
  void initState() {
    super.initState();
    final r = Random(widget.semilla);
    _piezas = List.generate(widget.cantidad, (_) {
      return _Pieza(
        x: r.nextDouble(),
        retraso: r.nextDouble() * 0.25,
        velocidadX: (r.nextDouble() - 0.5) * 0.5,
        velocidadY: 0.7 + r.nextDouble() * 0.6,
        giro: (r.nextDouble() - 0.5) * 18,
        ancho: 6 + r.nextDouble() * 6,
        alto: 4 + r.nextDouble() * 4,
        color: _colores[r.nextInt(_colores.length)],
        oscilacion: r.nextDouble() * 2 * pi,
      );
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!MediaQuery.of(context).disableAnimations && !_anim.isAnimating) {
      _anim.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _anim.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.of(context).disableAnimations) {
      return const SizedBox.shrink();
    }
    return IgnorePointer(
      child: RepaintBoundary(
        child: CustomPaint(
          size: Size.infinite,
          painter: _PintorConfeti(_piezas, _anim),
        ),
      ),
    );
  }
}

class _Pieza {
  const _Pieza({
    required this.x,
    required this.retraso,
    required this.velocidadX,
    required this.velocidadY,
    required this.giro,
    required this.ancho,
    required this.alto,
    required this.color,
    required this.oscilacion,
  });

  final double x, retraso, velocidadX, velocidadY, giro, ancho, alto;
  final double oscilacion;
  final Color color;
}

class _PintorConfeti extends CustomPainter {
  _PintorConfeti(this.piezas, this.anim) : super(repaint: anim);
  final List<_Pieza> piezas;
  final Animation<double> anim;

  @override
  void paint(Canvas canvas, Size size) {
    final t = anim.value;
    if (t == 0 || t == 1) return;
    final pintura = Paint();
    for (final p in piezas) {
      final local = ((t - p.retraso) / (1 - p.retraso)).clamp(0.0, 1.0);
      if (local == 0) continue;
      // Caida con gravedad y un vaiven lateral.
      final y = -0.1 + p.velocidadY * local + 0.6 * local * local;
      final x =
          p.x + p.velocidadX * local + sin(local * 10 + p.oscilacion) * 0.02;
      final opacidad = local > 0.8 ? (1 - local) / 0.2 : 1.0;
      pintura.color = p.color.withValues(alpha: opacidad);
      canvas
        ..save()
        ..translate(x * size.width, y * size.height)
        ..rotate(p.giro * local)
        ..drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(
              center: Offset.zero,
              // El ancho cambia para simular que la pieza gira en 3D.
              width: p.ancho * cos(local * 12 + p.oscilacion).abs() + 1,
              height: p.alto,
            ),
            const Radius.circular(1.5),
          ),
          pintura,
        )
        ..restore();
    }
  }

  @override
  bool shouldRepaint(_PintorConfeti oldDelegate) => false;
}
