import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';

import '../../logic/validaciones_cuenta.dart';
import '../../state/cuenta_provider.dart';
import '../../widgets/campo_contrasena.dart';
import 'recuperar_screen.dart';

enum _Modo { entrar, registrar }

/// Iniciar sesion o crear cuenta. Si el correo necesita confirmacion,
/// muestra el paso del codigo.
class AccesoScreen extends StatefulWidget {
  const AccesoScreen({super.key, this.registrar = false});
  final bool registrar;

  @override
  State<AccesoScreen> createState() => _AccesoScreenState();
}

class _AccesoScreenState extends State<AccesoScreen> {
  // Se renueva al cambiar de modo para no arrastrar errores del otro
  // formulario.
  var _form = GlobalKey<FormState>();
  final _nombre = TextEditingController();
  final _correo = TextEditingController();
  final _contrasena = TextEditingController();
  final _confirmacion = TextEditingController();
  final _codigo = TextEditingController();
  late _Modo _modo = widget.registrar ? _Modo.registrar : _Modo.entrar;
  bool _cerrando = false;

  @override
  void dispose() {
    for (final c in [_nombre, _correo, _contrasena, _confirmacion, _codigo]) {
      c.dispose();
    }
    super.dispose();
  }

  void _cambiarModo(_Modo m) {
    context.read<CuentaProvider>().limpiarError();
    setState(() {
      _modo = m;
      _form = GlobalKey<FormState>();
    });
  }

  Future<void> _enviar() async {
    final cuenta = context.read<CuentaProvider>();
    if (!(_form.currentState?.validate() ?? false)) return;
    FocusScope.of(context).unfocus();
    if (_modo == _Modo.entrar) {
      await cuenta.iniciarSesion(
          correo: _correo.text, contrasena: _contrasena.text);
    } else {
      await cuenta.registrar(
          nombre: _nombre.text,
          correo: _correo.text,
          contrasena: _contrasena.text);
    }
  }

  Future<void> _confirmar() async {
    if (validarCodigo(_codigo.text) != null) {
      _form.currentState?.validate();
      return;
    }
    await context.read<CuentaProvider>().confirmarRegistro(_codigo.text);
  }

  /// Al conectarse se vuelve a la pantalla anterior con un saludo.
  void _cerrarSiConectado(CuentaProvider cuenta) {
    if (!cuenta.conectado || _cerrando) return;
    _cerrando = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final nombre = cuenta.usuario?.nombre ?? 'viajero';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('¡Bienvenido, $nombre!')),
      );
      Navigator.of(context).pop(true);
    });
  }

  @override
  Widget build(BuildContext context) {
    final cuenta = context.watch<CuentaProvider>();
    _cerrarSiConectado(cuenta);
    final confirmando = cuenta.estado == EstadoCuenta.pendienteConfirmar;

    return Scaffold(
      appBar: AppBar(
        title: Text(confirmando
            ? 'Confirma tu correo'
            : _modo == _Modo.entrar
                ? 'Iniciar sesión'
                : 'Crear cuenta'),
      ),
      body: SafeArea(
        child: Form(
          key: _form,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
            children: [
              const _Encabezado(),
              const SizedBox(height: 24),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                transitionBuilder: (hijo, anim) => FadeTransition(
                  opacity: anim,
                  child: SizeTransition(
                      sizeFactor: anim, alignment: Alignment.topCenter, child: hijo),
                ),
                child: confirmando
                    ? _pasoCodigo(cuenta)
                    : _formulario(cuenta),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _formulario(CuentaProvider cuenta) {
    final registrar = _modo == _Modo.registrar;
    return AutofillGroup(
      key: const ValueKey('formulario'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SegmentedButton<_Modo>(
            segments: const [
              ButtonSegment(
                  value: _Modo.entrar,
                  label: Text('Entrar'),
                  icon: Icon(Icons.login)),
              ButtonSegment(
                  value: _Modo.registrar,
                  label: Text('Crear cuenta'),
                  icon: Icon(Icons.person_add_alt)),
            ],
            selected: {_modo},
            onSelectionChanged:
                cuenta.ocupado ? null : (s) => _cambiarModo(s.first),
          ),
          const SizedBox(height: 20),
          AvisoErrorCuenta(mensaje: cuenta.error),
          AnimatedSize(
            duration: const Duration(milliseconds: 250),
            alignment: Alignment.topCenter,
            child: registrar
                ? Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: TextFormField(
                      controller: _nombre,
                      textCapitalization: TextCapitalization.words,
                      textInputAction: TextInputAction.next,
                      autofillHints: const [AutofillHints.name],
                      maxLength: 40,
                      validator: validarNombre,
                      decoration: const InputDecoration(
                        labelText: 'Tu nombre',
                        helperText: 'Aparecerá en tu pasaporte.',
                        prefixIcon: Icon(Icons.badge_outlined),
                      ),
                    ),
                  )
                : const SizedBox(width: double.infinity),
          ),
          TextFormField(
            controller: _correo,
            keyboardType: TextInputType.emailAddress,
            autocorrect: false,
            textInputAction: TextInputAction.next,
            autofillHints: const [AutofillHints.email],
            validator: validarCorreo,
            decoration: const InputDecoration(
              labelText: 'Correo',
              prefixIcon: Icon(Icons.alternate_email),
            ),
          ),
          const SizedBox(height: 12),
          CampoContrasena(
            controlador: _contrasena,
            etiqueta: 'Contraseña',
            nueva: registrar,
            accion: registrar ? TextInputAction.next : TextInputAction.done,
            alEnviar: registrar ? null : _enviar,
            validador: registrar
                ? validarContrasena
                : (v) => (v ?? '').isEmpty ? 'Escribe tu contraseña.' : null,
          ),
          AnimatedSize(
            duration: const Duration(milliseconds: 250),
            alignment: Alignment.topCenter,
            child: registrar
                ? Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: CampoContrasena(
                      controlador: _confirmacion,
                      etiqueta: 'Repite la contraseña',
                      nueva: true,
                      alEnviar: _enviar,
                      validador: (v) =>
                          validarConfirmacion(v, _contrasena.text),
                    ),
                  )
                : Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: cuenta.ocupado
                          ? null
                          : () => Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => RecuperarScreen(
                                      correoInicial: _correo.text),
                                ),
                              ),
                      child: const Text('¿Olvidaste tu contraseña?'),
                    ),
                  ),
          ),
          const SizedBox(height: 20),
          _BotonPrincipal(
            ocupado: cuenta.ocupado,
            texto: registrar ? 'Crear mi pasaporte' : 'Entrar',
            onPressed: _enviar,
          ),
          const SizedBox(height: 16),
          Text(
            'Puedes seguir usando la app sin cuenta. Con una cuenta, tu '
            'pasaporte queda respaldado aunque cambies de teléfono.',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    );
  }

  Widget _pasoCodigo(CuentaProvider cuenta) {
    final texto = Theme.of(context).textTheme;
    return Column(
      key: const ValueKey('codigo'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Te enviamos un código a', style: texto.bodyLarge),
        Text(cuenta.correoPendiente ?? '', style: texto.titleMedium),
        const SizedBox(height: 16),
        AvisoErrorCuenta(mensaje: cuenta.error),
        TextFormField(
          controller: _codigo,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          maxLength: 10,
          autofillHints: const [AutofillHints.oneTimeCode],
          textAlign: TextAlign.center,
          style: texto.headlineSmall?.copyWith(letterSpacing: 8),
          validator: validarCodigo,
          onFieldSubmitted: (_) => _confirmar(),
          decoration: const InputDecoration(
            labelText: 'Código de 6 dígitos',
            counterText: '',
          ),
        ),
        const SizedBox(height: 16),
        _BotonPrincipal(
          ocupado: cuenta.ocupado,
          texto: 'Confirmar',
          onPressed: _confirmar,
        ),
        const SizedBox(height: 8),
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          children: [
            TextButton(
              onPressed: cuenta.ocupado ? null : cuenta.cancelarConfirmacion,
              child: const Text('Cambiar correo'),
            ),
            TextButton(
              onPressed: cuenta.ocupado
                  ? null
                  : () async {
                      final ok = await cuenta.reenviarCodigoRegistro();
                      if (ok && mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Código reenviado.')),
                        );
                      }
                    },
              child: const Text('Reenviar código'),
            ),
          ],
        ),
      ],
    );
  }
}

class _Encabezado extends StatelessWidget {
  const _Encabezado();

  @override
  Widget build(BuildContext context) {
    final esquema = Theme.of(context).colorScheme;
    return Column(
      children: [
        Container(
          width: 88,
          height: 88,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: LinearGradient(
              colors: [esquema.primary, esquema.secondary],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: Icon(Icons.menu_book, size: 44, color: esquema.onPrimary),
        )
            .animate()
            .scale(
                begin: const Offset(0.6, 0.6),
                duration: 500.ms,
                curve: Curves.easeOutBack)
            .fadeIn(duration: 300.ms),
        const SizedBox(height: 12),
        Text('Tu Pasaporte Esmeraldeño',
                style: Theme.of(context).textTheme.titleLarge)
            .animate()
            .fadeIn(delay: 150.ms, duration: 300.ms)
            .slideY(begin: 0.3, end: 0),
      ],
    );
  }
}

class _BotonPrincipal extends StatelessWidget {
  const _BotonPrincipal({
    required this.ocupado,
    required this.texto,
    required this.onPressed,
  });

  final bool ocupado;
  final String texto;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return FilledButton(
      onPressed: ocupado ? null : onPressed,
      style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 200),
        child: ocupado
            ? const SizedBox(
                key: ValueKey('cargando'),
                width: 22,
                height: 22,
                child: CircularProgressIndicator(strokeWidth: 2.5),
              )
            : Text(texto, key: ValueKey(texto)),
      ),
    );
  }
}
