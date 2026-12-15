# Datos por verificar

Regla 8 del documento de contexto: no se inventan datos reales. Todo lo de esta lista necesita
revisión en Google Maps o en fuentes oficiales antes de la entrega. Cada lugar del JSON tiene
además un campo `_verificar` (la app lo ignora); bórralo cuando confirmes el lugar.

Cuando corrijas algo en `assets/data/lugares.json`, sube en 1 el campo `version` de la raíz.

## Coordenadas (tomadas de OpenStreetMap)

Las coordenadas se obtuvieron de OpenStreetMap (Nominatim) el 15/12/2026, después de ver en el
mapa de la app que las aproximadas anteriores quedaban desplazadas (por ejemplo, Playa Las Palmas
caía en el puerto). El check-in exige estar a 300 m o menos, así que conviene confirmar en Google
Maps los puntos marcados como "centro" o "poblado", que pueden quedar lejos de la arena.

| id | Lugar | lat | lng | Fuente / qué revisar |
|---|---|---|---|---|
| playa-las-palmas | Playa Las Palmas | 0.98901 | -79.66391 | OSM: Balneario Las Palmas (playa) |
| playa-atacames | Playa de Atacames | 0.87359 | -79.84798 | OSM: Avenida Malecón 21 de Noviembre, Atacames |
| playa-sua | Playa de Súa | 0.86508 | -79.87632 | OSM: Playa de Súa (playa) |
| playa-same | Playa de Same | 0.84834 | -79.92289 | OSM: poblado de Same (centro, no la playa exacta) |
| playa-tonsupa | Playa de Tonsupa | 0.89138 | -79.81126 | OSM: Tonsupa (centro administrativo, no la playa exacta) |
| playa-mompiche | Playa de Mompiche | 0.50722 | -80.0215 | OSM: poblado de Mompiche |
| playa-muisne | Playa de Muisne | 0.61042 | -80.01859 | OSM: Muisne (centro de la isla, no la playa exacta) |
| reserva-cayapas-mataje | Reserva Ecológica Manglares Cayapas-Mataje | 1.29043 | -78.83341 | OSM: el muelle, San Lorenzo (punto de acceso) |
| museo-esmeraldas | Museo y Centro Cultural de Esmeraldas | 0.96542 | -79.65189 | OSM: Museo Regional de Arqueología, Av. Bolívar; confirmar si es el mismo museo |
| sitio-la-tolita | Sitio arqueológico La Tolita | 1.19553 | -79.00316 | OSM: caserío La Tolita, Valdez, Eloy Alfaro |
| marimba-esmeraldena | Marimba esmeraldeña | 0.96679 | -79.6524 | OSM: Parque Central 20 de Marzo (punto elegido para el sello) |
| encocado-las-palmas | Encocado de pescado | 0.99025 | -79.65876 | OSM: Malecón Las Palmas (zona comercial) |
| tapao-atacames | Tapao | 0.87359 | -79.84798 | OSM: Malecón de Atacames |
| cocada-esmeraldas | Cocada esmeraldeña | 0.96679 | -79.6524 | OSM: Parque Central 20 de Marzo (centro de la ciudad) |

## Textos

- Descripciones e historias redactadas con información general; revisar con fuentes oficiales
  (Ministerio de Turismo, GAD provincial, Ministerio de Cultura).
- Fechas citadas: cultura La Tolita (aprox. 600 a. C. - 400 d. C.), reconocimiento UNESCO de la
  marimba (2015), Alonso de Illescas (siglo XVI). Confirmar con la fuente que cites en el README.
- Horarios y precios: varios dicen "Consultar" o tienen "(VERIFICAR)".

## No incluidos (faltan datos confiables)

- Hoteles: 5-8 hoteles reales de Atacames, Same y Mompiche que estén operando. La categoría
  existe y muestra "Aún no hay lugares aquí" hasta que se agreguen.
- Naturaleza: Isla de los Pájaros (Muisne), Cascada de Taseche (Eloy Alfaro), Reserva Mache Chindul.
- Alonso de Illescas: hoy se menciona en la historia del Museo; agregar como lugar si hay un
  monumento o sitio concreto.

## Plantilla de un lugar

```json
{
  "id": "hotel-ejemplo",
  "nombre": "Nombre real",
  "categoria_id": "hotel",
  "canton": "Atacames",
  "descripcion": "...",
  "historia": null,
  "lat": 0.0,
  "lng": 0.0,
  "imagen_asset": "assets/images/lugares/hotel-ejemplo.jpg",
  "credito_imagen": "Autor, licencia, fuente",
  "horario": null,
  "precio_ref": "Desde USD ..."
}
```
