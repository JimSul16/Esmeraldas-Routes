import '../models/lugar.dart';
import '../models/visita.dart';

enum Nivel {
  visitante('Visitante', 0),
  explorador('Explorador', 3),
  embajador('Embajador', 8);

  const Nivel(this.nombre, this.minimoSellos);
  final String nombre;
  final int minimoSellos;
}

/// Regla 6.2: 0-2 Visitante, 3-7 Explorador, 8 o mas Embajador.
Nivel nivelPorSellos(int sellos) {
  if (sellos >= Nivel.embajador.minimoSellos) return Nivel.embajador;
  if (sellos >= Nivel.explorador.minimoSellos) return Nivel.explorador;
  return Nivel.visitante;
}

/// Sellos que faltan para el siguiente nivel (null si ya es el maximo).
int? sellosParaSiguienteNivel(int sellos) {
  final actual = nivelPorSellos(sellos);
  if (actual == Nivel.embajador) return null;
  return Nivel.values[actual.index + 1].minimoSellos - sellos;
}

/// Un lugar da un sello la primera vez que tiene una visita aprobada.
/// Solo se guardan visitas aprobadas, asi que cada lugar visitado = 1 sello.
Set<String> sellosDesdeVisitas(Iterable<Visita> visitas) =>
    visitas.map((v) => v.lugarId).toSet();

class ProgresoCanton {
  const ProgresoCanton(this.canton, this.sellos, this.total);
  final String canton;
  final int sellos;
  final int total;
  double get fraccion => total == 0 ? 0 : sellos / total;
}

/// Progreso por canton = sellos del canton / lugares del canton.
List<ProgresoCanton> progresoPorCanton(
  Iterable<Lugar> lugares,
  Set<String> sellos,
) {
  final totales = <String, int>{};
  final conSello = <String, int>{};
  for (final l in lugares) {
    totales[l.canton] = (totales[l.canton] ?? 0) + 1;
    if (sellos.contains(l.id)) {
      conSello[l.canton] = (conSello[l.canton] ?? 0) + 1;
    }
  }
  final lista = totales.entries
      .map((e) => ProgresoCanton(e.key, conSello[e.key] ?? 0, e.value))
      .toList()
    ..sort((a, b) => a.canton.compareTo(b.canton));
  return lista;
}
