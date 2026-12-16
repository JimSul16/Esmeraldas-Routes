import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../screens/cuenta/acceso_screen.dart';
import '../state/cuenta_provider.dart';

/// Seccion "Cuenta" de Ajustes.
class SeccionCuenta extends StatelessWidget {
  const SeccionCuenta({super.key});

  @override
  Widget build(BuildContext context) {
    final cuenta = context.watch<CuentaProvider>();
    final esquema = Theme.of(context).colorScheme;
    const relleno = EdgeInsets.symmetric(horizontal: 20);

    switch (cuenta.estado) {
      case EstadoCuenta.sinNube:
        return const ListTile(
          contentPadding: relleno,
          leading: Icon(Icons.cloud_off_outlined),
          title: Text('Cuentas no disponibles'),
          subtitle: Text('Esta versión de la app funciona solo en el '
              'teléfono, sin cuenta.'),
        );
      case EstadoCuenta.invitado:
      case EstadoCuenta.pendienteConfirmar:
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Crea una cuenta para respaldar tu pasaporte y '
                  'llevarlo a otro teléfono.'),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: () => _abrir(context, registrar: true),
                      icon: const Icon(Icons.person_add_alt),
                      label: const Text('Crear cuenta'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _abrir(context),
                      icon: const Icon(Icons.login),
                      label: const Text('Entrar'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      case EstadoCuenta.conectado:
        final u = cuenta.usuario!;
        return Column(
          children: [
            ListTile(
              contentPadding: relleno,
              leading: CircleAvatar(
                backgroundColor: esquema.primaryContainer,
                child: Text(
                  u.nombre.characters.first.toUpperCase(),
                  style: TextStyle(color: esquema.onPrimaryContainer),
                ),
              ),
              title: Text(u.nombre),
              subtitle: Text([
                u.correo,
                if (u.numeroPasaporte != null) 'Pasaporte ${u.numeroPasaporte}',
              ].join('\n')),
              isThreeLine: u.numeroPasaporte != null,
            ),
            ListTile(
              contentPadding: relleno,
              leading: const Icon(Icons.logout),
              title: const Text('Cerrar sesión'),
              subtitle: const Text('Tus sellos siguen guardados en este '
                  'teléfono.'),
              enabled: !cuenta.ocupado,
              onTap: () => _confirmarCierre(context),
            ),
          ],
        );
    }
  }

  void _abrir(BuildContext context, {bool registrar = false}) {
    Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => AccesoScreen(registrar: registrar),
    ));
  }

  Future<void> _confirmarCierre(BuildContext context) async {
    final cuenta = context.read<CuentaProvider>();
    final si = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('¿Cerrar sesión?'),
        content: const Text('Podrás volver a entrar con tu correo y '
            'contraseña.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(c, false),
              child: const Text('Cancelar')),
          FilledButton(
              onPressed: () => Navigator.pop(c, true),
              child: const Text('Cerrar sesión')),
        ],
      ),
    );
    if (si == true) await cuenta.cerrarSesion();
  }
}
