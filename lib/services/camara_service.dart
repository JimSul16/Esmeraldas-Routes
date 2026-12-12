import 'dart:io';

import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

enum EstadoFoto { ok, cancelada, permisoDenegado, error }

class ResultadoFoto {
  const ResultadoFoto(this.estado, {this.ruta, this.mensaje});
  final EstadoFoto estado;

  /// Ruta de la copia guardada en la carpeta privada de la app.
  final String? ruta;
  final String? mensaje;
}

/// Toma fotos con image_picker y las guarda solo en el dispositivo.
class CamaraService {
  CamaraService({ImagePicker? picker}) : _picker = picker ?? ImagePicker();
  final ImagePicker _picker;

  Future<ResultadoFoto> tomarFoto() async {
    try {
      final archivo = await _picker.pickImage(
        source: ImageSource.camera,
        maxWidth: 1600,
        imageQuality: 80,
        requestFullMetadata: false,
      );
      if (archivo == null) {
        return const ResultadoFoto(EstadoFoto.cancelada);
      }
      return ResultadoFoto(EstadoFoto.ok, ruta: await _guardar(archivo));
    } on PlatformException catch (e) {
      if (e.code.contains('access_denied') || e.code.contains('permission')) {
        return const ResultadoFoto(
          EstadoFoto.permisoDenegado,
          mensaje: 'La app no tiene permiso para usar la cámara.',
        );
      }
      return ResultadoFoto(EstadoFoto.error,
          mensaje: 'Cámara no disponible: ${e.message ?? e.code}');
    } catch (e) {
      return ResultadoFoto(EstadoFoto.error,
          mensaje: 'No se pudo guardar la foto ($e)');
    }
  }

  /// Recupera una foto si Android cerro la app mientras la camara estaba abierta.
  Future<ResultadoFoto?> recuperarPerdida() async {
    try {
      final respuesta = await _picker.retrieveLostData();
      if (respuesta.isEmpty || respuesta.file == null) return null;
      return ResultadoFoto(EstadoFoto.ok,
          ruta: await _guardar(respuesta.file!));
    } catch (_) {
      return null;
    }
  }

  Future<String> _guardar(XFile archivo) async {
    final docs = await getApplicationDocumentsDirectory();
    final carpeta = Directory(p.join(docs.path, 'visitas'));
    await carpeta.create(recursive: true);
    final destino = p.join(
        carpeta.path, '${DateTime.now().millisecondsSinceEpoch}.jpg');
    await File(archivo.path).copy(destino);
    return destino;
  }

  Future<void> borrar(String ruta) async {
    final archivo = File(ruta);
    if (await archivo.exists()) await archivo.delete();
  }
}
