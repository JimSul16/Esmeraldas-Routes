import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../state/ajustes_provider.dart';
import '../state/lugares_provider.dart';
import '../widgets/chip_categoria.dart';
import '../widgets/seccion_cuenta.dart';
import 'onboarding_screen.dart';

/// Ajustes: cuenta, categorias favoritas, modo demo, creditos y acerca de.
class AjustesScreen extends StatelessWidget {
  const AjustesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final ajustes = context.watch<AjustesProvider>();
    final lugares = context.watch<LugaresProvider>();
    final texto = Theme.of(context).textTheme;
    final esquema = Theme.of(context).colorScheme;
    final lugarDemo = lugares.porId(ajustes.demoLugarId);

    return Scaffold(
      appBar: AppBar(title: const Text('Ajustes')),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: 8),
        children: [
          _Titulo('Cuenta'),
          const SeccionCuenta(),
          const Divider(height: 32),
          _Titulo('Categorías favoritas'),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Text(
              'Las usamos para recomendarte tu siguiente parada.',
              style: texto.bodySmall,
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final c in lugares.categorias)
                  ChipCategoria(
                    categoria: c,
                    seleccionado: ajustes.categoriasFavoritas.contains(c.id),
                    onTap: () => ajustes.alternarCategoriaFavorita(c.id),
                  ),
              ],
            ),
          ),
          const Divider(height: 32),
          _Titulo('Modo demo'),
          SwitchListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 20),
            secondary: const Icon(Icons.science_outlined),
            title: const Text('Simular ubicación'),
            subtitle: const Text('Para presentar la app lejos de Esmeraldas. '
                'Las visitas quedan marcadas como "Demo".'),
            value: ajustes.modoDemo,
            onChanged: lugares.lugares.isEmpty
                ? null
                : (v) => ajustes.cambiarModoDemo(v,
                    lugarPorDefecto: lugares.lugares
                        .firstWhere((l) => l.categoriaId == 'playa',
                            orElse: () => lugares.lugares.first)
                        .id),
          ),
          AnimatedSize(
            duration: const Duration(milliseconds: 250),
            child: ajustes.modoDemo
                ? Padding(
                    padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
                    child: DropdownButtonFormField<String>(
                      initialValue: lugarDemo?.id,
                      isExpanded: true,
                      decoration: const InputDecoration(
                        labelText: 'Estoy cerca de...',
                        prefixIcon: Icon(Icons.place),
                      ),
                      items: [
                        for (final l in lugares.lugares)
                          DropdownMenuItem(
                            value: l.id,
                            child: Text(l.nombre,
                                overflow: TextOverflow.ellipsis),
                          ),
                      ],
                      onChanged: (id) {
                        if (id != null) ajustes.elegirLugarDemo(id);
                      },
                    ),
                  )
                : const SizedBox(width: double.infinity),
          ),
          const Divider(height: 32),
          _Titulo('Privacidad'),
          const ListTile(
            contentPadding: EdgeInsets.symmetric(horizontal: 20),
            leading: Icon(Icons.lock_outline),
            title: Text('Tus datos se quedan en el teléfono'),
            subtitle: Text('Las fotos, visitas y ubicaciones se guardan solo '
                'en este dispositivo. Para el clima se envían coordenadas '
                'aproximadas (~1 km) a Open-Meteo.'),
          ),
          const Divider(height: 32),
          _Titulo('Información'),
          ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 20),
            leading: const Icon(Icons.photo_library_outlined),
            title: const Text('Créditos de imágenes'),
            onTap: () => _mostrarCreditos(context),
          ),
          ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 20),
            leading: const Icon(Icons.replay),
            title: const Text('Ver la introducción otra vez'),
            onTap: () => Navigator.of(context).push(MaterialPageRoute(
              builder: (_) => const OnboardingScreen(desdeAjustes: true),
            )),
          ),
          ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 20),
            leading: const Icon(Icons.info_outline),
            title: const Text('Acerca de'),
            onTap: () => showAboutDialog(
              context: context,
              applicationName: 'Esmeraldas Explorer',
              applicationVersion: '1.0.0',
              applicationIcon: Icon(Icons.explore, color: esquema.primary),
              children: const [
                Text('Guía turística offline de la provincia de Esmeraldas '
                    'con Pasaporte de sellos verificados por GPS.'),
                SizedBox(height: 8),
                Text('Proyecto académico: Desarrollo de Aplicaciones '
                    'Móviles, ESFOT - EPN, 2026.'),
                SizedBox(height: 8),
                Text('Mapas: © colaboradores de OpenStreetMap. '
                    'Clima: Open-Meteo.com.'),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _mostrarCreditos(BuildContext context) {
    final lugares = context.read<LugaresProvider>().lugares;
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (_) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.6,
        builder: (_, controlador) => ListView(
          controller: controlador,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
          children: [
            Text('Créditos de imágenes',
                style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8),
            for (final l in lugares)
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(l.nombre),
                subtitle: Text(l.creditoImagen),
              ),
          ],
        ),
      ),
    );
  }
}

class _Titulo extends StatelessWidget {
  const _Titulo(this.texto);
  final String texto;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 4),
        child: Text(
          texto,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: Theme.of(context).colorScheme.primary),
        ),
      );
}

