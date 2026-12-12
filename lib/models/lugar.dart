/// Lugar turistico de la provincia de Esmeraldas.
class Lugar {
  const Lugar({
    required this.id,
    required this.nombre,
    required this.categoriaId,
    required this.canton,
    required this.descripcion,
    required this.lat,
    required this.lng,
    required this.imagenAsset,
    required this.creditoImagen,
    this.historia,
    this.horario,
    this.precioRef,
  });

  final String id;
  final String nombre;
  final String categoriaId;
  final String canton;
  final String descripcion;
  final String? historia;
  final double lat;
  final double lng;
  final String imagenAsset;
  final String creditoImagen;
  final String? horario;
  final String? precioRef;

  factory Lugar.desdeMapa(Map<String, Object?> m) => Lugar(
        id: m['id'] as String,
        nombre: m['nombre'] as String,
        categoriaId: m['categoria_id'] as String,
        canton: m['canton'] as String,
        descripcion: m['descripcion'] as String,
        historia: m['historia'] as String?,
        lat: (m['lat'] as num).toDouble(),
        lng: (m['lng'] as num).toDouble(),
        imagenAsset: m['imagen_asset'] as String,
        creditoImagen: m['credito_imagen'] as String,
        horario: m['horario'] as String?,
        precioRef: m['precio_ref'] as String?,
      );

  Map<String, Object?> aMapa() => {
        'id': id,
        'nombre': nombre,
        'categoria_id': categoriaId,
        'canton': canton,
        'descripcion': descripcion,
        'historia': historia,
        'lat': lat,
        'lng': lng,
        'imagen_asset': imagenAsset,
        'credito_imagen': creditoImagen,
        'horario': horario,
        'precio_ref': precioRef,
      };
}
