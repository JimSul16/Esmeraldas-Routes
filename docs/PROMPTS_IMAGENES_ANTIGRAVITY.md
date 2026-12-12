# Imágenes con el agente de Google Antigravity

Este documento tiene un prompt listo para pegar en el agente de Antigravity. Genera las
14 imágenes que usa la app y actualiza los créditos.

Importante: son ilustraciones de referencia, no fotos reales de los lugares. Por eso el crédito
debe decir que fueron generadas con IA. Para la entrega final se recomienda reemplazar las que
puedas por fotos propias o de Wikimedia Commons con licencia libre (registrar autor y licencia).

Mientras falte una imagen la app muestra un degradado con el icono de la categoría, así que
puedes generarlas en cualquier orden.

## Prompt para el agente

```text
Trabaja en el proyecto Flutter de esta carpeta. Genera imágenes para la app Esmeraldas Explorer.

Reglas:
1. Una imagen por cada entrada de la lista de abajo, guardada EXACTAMENTE en la ruta indicada
   (assets/images/lugares/<id>.jpg). No cambies los nombres.
2. Formato JPG, horizontal 3:2, redimensionada a 1200x800 px y comprimida a menos de 200 KB
   (calidad JPEG ~75; si pasa de 200 KB baja la calidad).
3. Estilo común para todas: ilustración digital editorial tipo póster de viaje, colores cálidos
   del Pacífico (turquesa, verde manglar, arena, coral), luz natural, sin texto, sin logotipos,
   sin marcas de agua, sin personas reconocibles.
4. Al terminar, en assets/data/lugares.json cambia el campo credito_imagen de cada lugar
   generado por: "Ilustración referencial generada con IA (Google Antigravity)"
   y aumenta en 1 el campo "version" de la raíz del JSON (así los teléfonos ya instalados
   reciben el cambio). No modifiques ningún otro campo.
5. Ejecuta `flutter test` y confirma que pasa.

Imágenes:
- assets/images/lugares/playa-las-palmas.jpg (Playa Las Palmas): urban beach of Esmeraldas city at golden hour, wide grey-sand beach, seaside promenade with small food kiosks and palm trees, families walking, Pacific waves, Esmeraldas province, Ecuador.
- assets/images/lugares/playa-atacames.jpg (Playa de Atacames): lively tropical beach town on the Ecuadorian Pacific coast, wide sand, colorful beach umbrellas and thatched kiosks along a promenade, gentle waves, afternoon light, Esmeraldas province, Ecuador.
- assets/images/lugares/playa-sua.jpg (Playa de Súa): small calm bay surrounded by green hills, wooden fishing boats anchored in turquoise water, tiny fishing village, morning light, Esmeraldas province, Ecuador.
- assets/images/lugares/playa-same.jpg (Playa de Same): long quiet beach lined with coconut palms, soft light grey sand, almost empty, gentle surf, late afternoon, Esmeraldas province, Ecuador.
- assets/images/lugares/playa-tonsupa.jpg (Playa de Tonsupa): wide beach with modern apartment towers in the background, soft waves, a few people swimming, sunny tropical sky, Esmeraldas province, Ecuador.
- assets/images/lugares/playa-mompiche.jpg (Playa de Mompiche): surfer riding a left-hand wave at a small Pacific beach village, palm trees, warm sunset colors, Esmeraldas province, Ecuador.
- assets/images/lugares/playa-muisne.jpg (Playa de Muisne): wooden canoe crossing a mangrove estuary toward a long empty island beach, humid tropical atmosphere, Esmeraldas province, Ecuador.
- assets/images/lugares/reserva-cayapas-mataje.jpg (Reserva Ecológica Manglares Cayapas-Mataje): very tall mangrove forest seen from a small motorboat on a dark green channel, aerial roots, herons, misty morning, Esmeraldas province, Ecuador.
- assets/images/lugares/museo-esmeraldas.jpg (Museo y Centro Cultural de Esmeraldas): interior of a small archaeology museum, glass cases with pre-Columbian ceramic figurines and gold ornaments, warm spotlights, Esmeraldas province, Ecuador.
- assets/images/lugares/sitio-la-tolita.jpg (Sitio arqueológico La Tolita): pre-Columbian gold sun mask with radiating rays displayed on dark background, inspired by La Tolita goldsmithing, museum lighting, Esmeraldas province, Ecuador.
- assets/images/lugares/marimba-esmeraldena.jpg (Marimba esmeraldeña): Afro-Ecuadorian musicians playing a wooden marimba and hand drums, dancers in white clothes, festive evening atmosphere, Esmeraldas province, Ecuador.
- assets/images/lugares/encocado-las-palmas.jpg (Encocado de pescado): plate of fish in creamy coconut sauce with herbs, white rice and fried green plantain slices, rustic wooden table by the sea, Esmeraldas province, Ecuador.
- assets/images/lugares/tapao-atacames.jpg (Tapao): steamed fish with green plantain served on banana leaves, rustic coastal kitchen, natural light, Esmeraldas province, Ecuador.
- assets/images/lugares/cocada-esmeraldas.jpg (Cocada esmeraldeña): traditional coconut and panela sweets (cocadas) piled on a market stall tray, warm brown tones, Esmeraldas province, Ecuador.
```

## Verificación manual

- [ ] Todas las rutas existen y pesan menos de 200 KB.
- [ ] `credito_imagen` actualizado y `version` incrementada en `assets/data/lugares.json`.
- [ ] La app muestra las imágenes en Inicio, Detalle y el Mapa.
- [ ] Registrar el uso de Antigravity en la tabla de uso de IA del README.
