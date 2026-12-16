import 'package:flutter/material.dart';

/// Campo de contrasena con boton para mostrarla u ocultarla.
class CampoContrasena extends StatefulWidget {
  const CampoContrasena({
    super.key,
    required this.controlador,
    required this.etiqueta,
    this.validador,
    this.accion = TextInputAction.done,
    this.alEnviar,
    this.nueva = false,
  });

  final TextEditingController controlador;
  final String etiqueta;
  final FormFieldValidator<String>? validador;
  final TextInputAction accion;
  final VoidCallback? alEnviar;

  /// true para contrasenas nuevas (ayuda al gestor de contrasenas).
  final bool nueva;

  @override
  State<CampoContrasena> createState() => _CampoContrasenaState();
}

class _CampoContrasenaState extends State<CampoContrasena> {
  bool _oculta = true;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: widget.controlador,
      obscureText: _oculta,
      autocorrect: false,
      enableSuggestions: false,
      textInputAction: widget.accion,
      autofillHints: [
        widget.nueva ? AutofillHints.newPassword : AutofillHints.password
      ],
      validator: widget.validador,
      onFieldSubmitted: (_) => widget.alEnviar?.call(),
      decoration: InputDecoration(
        labelText: widget.etiqueta,
        prefixIcon: const Icon(Icons.lock_outline),
        // Fuera del recorrido del foco: "Siguiente" del teclado debe ir al
        // campo siguiente, no a este boton.
        suffixIcon: ExcludeFocus(
          child: IconButton(
            tooltip: _oculta ? 'Mostrar contraseña' : 'Ocultar contraseña',
            icon: Icon(_oculta ? Icons.visibility : Icons.visibility_off),
            onPressed: () => setState(() => _oculta = !_oculta),
          ),
        ),
      ),
    );
  }
}

/// Mensaje de error de la cuenta, con aparicion animada.
class AvisoErrorCuenta extends StatelessWidget {
  const AvisoErrorCuenta({super.key, required this.mensaje});
  final String? mensaje;

  @override
  Widget build(BuildContext context) {
    final esquema = Theme.of(context).colorScheme;
    return AnimatedSize(
      duration: const Duration(milliseconds: 200),
      child: mensaje == null
          ? const SizedBox(width: double.infinity)
          : Container(
              width: double.infinity,
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: esquema.errorContainer,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Icon(Icons.error_outline, color: esquema.onErrorContainer),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(mensaje!,
                        style: TextStyle(color: esquema.onErrorContainer)),
                  ),
                ],
              ),
            ),
    );
  }
}
