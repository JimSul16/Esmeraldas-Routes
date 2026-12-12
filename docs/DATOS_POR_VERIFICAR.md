# Datos por verificar

Regla 8 del documento de contexto: no se inventan datos reales. Todo lo de esta lista necesita
revisión en Google Maps o en fuentes oficiales antes de la entrega. Cada lugar del JSON tiene
además un campo `_verificar` (la app lo ignora); bórralo cuando confirmes el lugar.

Cuando corrijas algo en `assets/data/lugares.json`, sube en 1 el campo `version` de la raíz.

## Coordenadas (aproximadas a nivel de poblado)

El check-in exige estar a 300 m o menos, así que un error de coordenadas impide sellar.
Ubica el punto de acceso real (malecón, muelle, entrada del museo) y copia lat/lng con 4 decimales.

| id | Lugar | lat | lng | Qué revisar |
|---|---|---|---|---|
| playa-las-palmas | Playa Las Palmas | 0.987 | -79.656 | Punto central de la playa |
| playa-atacames | Playa de Atacames | 0.87 | -79.846 | Punto central de la playa |
| playa-sua | Playa de Súa | 0.864 | -79.882 | Punto central de la playa |
| playa-same | Playa de Same | 0.856 | -79.934 | Punto central de la playa |
| playa-tonsupa | Playa de Tonsupa | 0.89 | -79.805 | Punto central de la playa |
| playa-mompiche | Playa de Mompiche | 0.506 | -80.023 | Punto central de la playa |
| playa-muisne | Playa de Muisne | 0.607 | -80.03 | Lado de la playa (no el muelle del estero). |
| reserva-cayapas-mataje | Reserva Ecológica Manglares Cayapas-Mataje | 1.287 | -78.835 | Punto = muelle de San Lorenzo (acceso en lancha). Confirmar. |
| museo-esmeraldas | Museo y Centro Cultural de Esmeraldas | 0.959 | -79.654 | Dirección exacta y horario del museo. |
| sitio-la-tolita | Sitio arqueológico La Tolita | 1.217 | -79.03 | Ubicación del sitio en la isla; confianza baja. |
| marimba-esmeraldena | Marimba esmeraldeña | 0.96 | -79.653 | Elegir un punto real (casa de la cultura, escuela de marimba o plaza) o dejarla solo informativa. |
| encocado-las-palmas | Encocado de pescado | 0.988 | -79.655 | Punto en el malecón de Las Palmas. |
| tapao-atacames | Tapao | 0.871 | -79.845 | Punto en el malecón de Atacames. |
| cocada-esmeraldas | Cocada esmeraldeña | 0.957 | -79.656 | Mercado o calle donde se vende; confianza baja. |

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
