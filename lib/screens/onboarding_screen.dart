import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';

import '../services/ubicacion_service.dart';
import '../state/ajustes_provider.dart';
import '../state/ubicacion_provider.dart';

class _Slide {
  const _Slide(this.icono, this.titulo, this.texto);
  final IconData icono;
  final String titulo;
  final String texto;
}

const _slides = [
  _Slide(
    Icons.travel_explore,
    'Descubre Esmeraldas',
    'Playas, manglares, historia y sabores de la provincia verde, '
        'disponibles incluso sin señal.',
  ),
  _Slide(
    Icons.add_a_photo,
    'Sella tu visita',
    'Toma una foto en el lugar. Con el GPS verificamos que estés a menos '
        'de 300 m y ganas un sello.',
  ),
  _Slide(
    Icons.menu_book,
    'Tu pasaporte',
    'Colecciona sellos, sube de nivel y descubre tu siguiente parada. '
        'Tus fotos y ubicaciones nunca salen del teléfono.',
  ),
];

/// Tres slides + solicitud de permiso de ubicacion (F1).
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key, this.desdeAjustes = false});
  final bool desdeAjustes;

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _controlador = PageController();
  int _pagina = 0;
  EstadoUbicacion? _permiso;
  bool _pidiendo = false;

  @override
  void dispose() {
    _controlador.dispose();
    super.dispose();
  }

  bool get _esUltima => _pagina == _slides.length - 1;

  Future<void> _pedirPermiso() async {
    setState(() => _pidiendo = true);
    final estado = await context.read<UbicacionProvider>().solicitarPermiso();
    if (!mounted) return;
    setState(() {
      _permiso = estado;
      _pidiendo = false;
    });
  }

  Future<void> _terminar() async {
    if (widget.desdeAjustes) {
      Navigator.pop(context);
      return;
    }
    await context.read<AjustesProvider>().completarOnboarding();
  }

  @override
  Widget build(BuildContext context) {
    final esquema = Theme.of(context).colorScheme;
    final texto = Theme.of(context).textTheme;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: _terminar,
                child: const Text('Omitir'),
              ),
            ),
            Expanded(
              child: PageView.builder(
                controller: _controlador,
                itemCount: _slides.length,
                onPageChanged: (i) => setState(() => _pagina = i),
                itemBuilder: (_, i) {
                  final s = _slides[i];
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 32),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          width: 180,
                          height: 180,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: LinearGradient(
                              colors: [esquema.primary, esquema.secondary],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                          ),
                          child: Icon(s.icono, size: 84, color: Colors.white),
                        )
                            .animate(key: ValueKey('icono-$i'))
                            .scale(
                                begin: const Offset(0.7, 0.7),
                                duration: 500.ms,
                                curve: Curves.easeOutBack)
                            .fadeIn(),
                        const SizedBox(height: 40),
                        Text(s.titulo,
                            style: texto.headlineMedium,
                            textAlign: TextAlign.center),
                        const SizedBox(height: 12),
                        Text(s.texto,
                            style: texto.bodyLarge?.copyWith(
                                color: esquema.onSurfaceVariant),
                            textAlign: TextAlign.center),
                      ],
                    ),
                  );
                },
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (var i = 0; i < _slides.length; i++)
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    width: i == _pagina ? 24 : 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: i == _pagina
                          ? esquema.primary
                          : esquema.outlineVariant,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
              child: _esUltima ? _accionesFinales() : _botonSiguiente(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _botonSiguiente() => SizedBox(
        width: double.infinity,
        child: FilledButton(
          onPressed: () => _controlador.nextPage(
              duration: const Duration(milliseconds: 350),
              curve: Curves.easeOut),
          child: const Text('Siguiente'),
        ),
      );

  Widget _accionesFinales() {
    final concedido = _permiso == EstadoUbicacion.ok;
    final mensaje = switch (_permiso) {
      null => null,
      EstadoUbicacion.ok => 'Ubicación permitida. ¡Listo para explorar!',
      EstadoUbicacion.servicioApagado =>
        'El GPS está apagado. Puedes activarlo después.',
      _ => 'Sin permiso de ubicación. Podrás explorar, pero no sellar '
          'visitas hasta permitirlo en Ajustes.',
    };
    return Column(
      children: [
        if (mensaje != null) ...[
          Text(mensaje, textAlign: TextAlign.center),
          const SizedBox(height: 12),
        ],
        if (!concedido)
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: _pidiendo ? null : _pedirPermiso,
              icon: const Icon(Icons.my_location),
              label: const Text('Permitir ubicación'),
            ),
          ),
        const SizedBox(height: 8),
        const Text(
          'La cámara se pedirá solo cuando selles una visita.',
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          child: FilledButton(
            onPressed: _terminar,
            child: const Text('Comenzar'),
          ),
        ),
      ],
    );
  }
}
