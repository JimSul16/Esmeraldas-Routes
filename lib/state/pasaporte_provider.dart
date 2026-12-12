import 'package:flutter/foundation.dart';

import '../data/visita_repository.dart';
import '../logic/geo_utils.dart';
import '../logic/niveles.dart';
import '../logic/verificador_checkin.dart';
import '../models/lugar.dart';
import '../models/visita.dart';
import 'estado_carga.dart';

/// Visitas, sellos y nivel del Pasaporte Esmeraldeno.
class PasaporteProvider extends ChangeNotifier {
  PasaporteProvider(this._repo);
  final VisitaRepository _repo;

  EstadoCarga estado = EstadoCarga.inicial;
  String? error;
  List<Visita> visitas = const [];
  Set<String> sellos = {};

  int get totalSellos => sellos.length;
  Nivel get nivel => nivelPorSellos(totalSellos);
  int? get faltanParaSiguiente => sellosParaSiguienteNivel(totalSellos);
  bool tieneSello(String lugarId) => sellos.contains(lugarId);
  List<Visita> visitasDe(String lugarId) =>
      visitas.where((v) => v.lugarId == lugarId).toList();

  Future<void> cargar() async {
    estado = EstadoCarga.cargando;
    error = null;
    notifyListeners();
    try {
      visitas = await _repo.obtenerTodas();
      sellos = sellosDesdeVisitas(visitas);
      estado = EstadoCarga.listo;
    } catch (e) {
      debugPrint('Error cargando visitas: $e');
      error = 'No se pudo abrir tu pasaporte.';
      estado = EstadoCarga.error;
    }
    notifyListeners();
  }

  /// Guarda una visita aprobada. Devuelve true si gano un sello nuevo.
  Future<bool> registrarVisita({
    required Lugar lugar,
    required String fotoPath,
    required Coordenada posicion,
    required double precisionM,
    required ResultadoCheckin resultado,
    required bool modoDemo,
    String? nota,
  }) async {
    if (!resultado.aprobado) {
      throw StateError('Solo se guardan visitas aprobadas');
    }
    final selloNuevo = !tieneSello(lugar.id);
    final guardada = await _repo.insertar(Visita(
      lugarId: lugar.id,
      fotoPath: fotoPath,
      lat: posicion.lat,
      lng: posicion.lng,
      precisionM: precisionM,
      distanciaM: resultado.distanciaM,
      modoDemo: modoDemo,
      nota: (nota == null || nota.trim().isEmpty) ? null : nota.trim(),
      fecha: DateTime.now(),
    ));
    visitas = [guardada, ...visitas];
    sellos = sellosDesdeVisitas(visitas);
    notifyListeners();
    return selloNuevo;
  }

  Future<void> eliminarVisita(Visita visita) async {
    if (visita.id == null) return;
    await _repo.eliminar(visita.id!);
    visitas = visitas.where((v) => v.id != visita.id).toList();
    sellos = sellosDesdeVisitas(visitas);
    notifyListeners();
  }
}
