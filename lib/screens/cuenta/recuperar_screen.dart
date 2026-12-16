import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../logic/validaciones_cuenta.dart';
import '../../state/cuenta_provider.dart';
import '../../widgets/campo_contrasena.dart';

/// Recuperar la contrasena con un codigo enviado al correo.
class RecuperarScreen extends StatefulWidget {
  const RecuperarScreen({super.key, this.correoInicial = ''});
  final String correoInicial;

  @override
  State<RecuperarScreen> createState() => _RecuperarScreenState();
}

class _RecuperarScreenState extends State<RecuperarScreen> {
  final _form = GlobalKey<FormState>();
  late final _correo = TextEditingController(text: widget.correoInicial);
  final _codigo = TextEditingController();
  final _nueva = TextEditingController();
  final _confirmacion = TextEditingController();
  bool _codigoEnviado = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(
        (_) => context.read<CuentaProvider>().limpiarError());
  }

  @override
  void dispose() {
    for (final c in [_correo, _codigo, _nueva, _confirmacion]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _enviarCodigo() async {
    if (validarCorreo(_correo.text) != null) {
      _form.currentState?.validate();
      return;
    }
    FocusScope.of(context).unfocus();
    final ok = await context
        .read<CuentaProvider>()
        .enviarCodigoRecuperacion(_correo.text);
    if (ok && mounted) setState(() => _codigoEnviado = true);
  }

  Future<void> _restablecer() async {
    if (!(_form.currentState?.validate() ?? false)) return;
    FocusScope.of(context).unfocus();
    final cuenta = context.read<CuentaProvider>();
    final ok = await cuenta.restablecerContrasena(
        correo: _correo.text, codigo: _codigo.text, nueva: _nueva.text);
    if (ok && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Contraseña actualizada.')),
      );
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final cuenta = context.watch<CuentaProvider>();
    final texto = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Recuperar contraseña')),
      body: SafeArea(
        child: Form(
          key: _form,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
            children: [
              Text(
                _codigoEnviado
                    ? 'Revisa tu correo y escribe el código junto con tu '
                        'nueva contraseña.'
                    : 'Te enviaremos un código para crear una nueva '
                        'contraseña.',
                style: texto.bodyLarge,
              ),
              const SizedBox(height: 20),
              AvisoErrorCuenta(mensaje: cuenta.error),
              TextFormField(
                controller: _correo,
                enabled: !_codigoEnviado,
                keyboardType: TextInputType.emailAddress,
                autocorrect: false,
                autofillHints: const [AutofillHints.email],
                validator: validarCorreo,
                onFieldSubmitted: (_) => _enviarCodigo(),
                decoration: const InputDecoration(
                  labelText: 'Correo',
                  prefixIcon: Icon(Icons.alternate_email),
                ),
              ),
              AnimatedSize(
                duration: const Duration(milliseconds: 300),
                alignment: Alignment.topCenter,
                child: !_codigoEnviado
                    ? const SizedBox(width: double.infinity)
                    : Column(
                        children: [
                          const SizedBox(height: 12),
                          TextFormField(
                            controller: _codigo,
                            keyboardType: TextInputType.number,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly
                            ],
                            maxLength: 10,
                            autofillHints: const [AutofillHints.oneTimeCode],
                            validator: validarCodigo,
                            decoration: const InputDecoration(
                              labelText: 'Código del correo',
                              prefixIcon: Icon(Icons.pin_outlined),
                              counterText: '',
                            ),
                          ),
                          const SizedBox(height: 12),
                          CampoContrasena(
                            controlador: _nueva,
                            etiqueta: 'Nueva contraseña',
                            nueva: true,
                            accion: TextInputAction.next,
                            validador: validarContrasena,
                          ),
                          const SizedBox(height: 12),
                          CampoContrasena(
                            controlador: _confirmacion,
                            etiqueta: 'Repite la contraseña',
                            nueva: true,
                            alEnviar: _restablecer,
                            validador: (v) =>
                                validarConfirmacion(v, _nueva.text),
                          ),
                        ],
                      ),
              ),
              const SizedBox(height: 20),
              FilledButton(
                onPressed: cuenta.ocupado
                    ? null
                    : (_codigoEnviado ? _restablecer : _enviarCodigo),
                style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(52)),
                child: cuenta.ocupado
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(strokeWidth: 2.5))
                    : Text(_codigoEnviado
                        ? 'Guardar contraseña'
                        : 'Enviar código'),
              ),
              if (_codigoEnviado)
                TextButton(
                  onPressed: cuenta.ocupado
                      ? null
                      : () => setState(() => _codigoEnviado = false),
                  child: const Text('Usar otro correo'),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
