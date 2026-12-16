# Esmeraldas Explorer

Guía turística offline de la provincia de Esmeraldas (Ecuador) con un **Pasaporte Esmeraldeño**: sellos que solo se obtienen con una foto y la ubicación GPS verificada en el lugar, y recomendaciones de la siguiente parada.

Proyecto del deber "Reto de innovación con Flutter", Desarrollo de Aplicaciones Móviles, ESFOT - EPN, 2026-B.

> Pendiente del estudiante: modalidad (individual o pareja) y enlace al video. APK: [Releases](https://github.com/JimSul16/Esmeraldas-Routes/releases).

## Problema y propuesta de valor

La información turística de Esmeraldas está dispersa: el turista no sabe qué tiene cerca ni conoce la historia de cada lugar, y no guarda un registro verificable de su recorrido. Esmeraldas Explorer reúne playas, naturaleza, historia y gastronomía en una guía que funciona sin señal. Además convierte la visita en un sello verificado por GPS y recomienda qué visitar después.

Usuarios: turistas nacionales y extranjeros, estudiantes en salidas de campo.

## Funcionalidades

| # | Funcionalidad | Estado |
|---|---|---|
| F1 | Onboarding (3 slides) y permiso de ubicación | Hecho |
| F2 | Catálogo por categoría y cantón, búsqueda por nombre | Hecho |
| F3 | Detalle: imagen, descripción, historia, distancia, crédito de imagen, favorito | Hecho |
| F4 | Check-in verificado: foto + GPS, radio de 300 m | Hecho |
| F5 | Pasaporte: sellos, nivel, progreso por cantón, galería | Hecho |
| F6 | Recomendador "Tu siguiente parada" | Hecho |
| F7 | Modo demo con ubicación simulada | Hecho |
| F8 | Mapa OpenStreetMap con marcadores por categoría y estado | Hecho |
| F9 | Clima con Open-Meteo para ajustar la recomendación de playa | Hecho |

## Capacidades del dispositivo y APIs

- **GPS** (`geolocator`): distancia a cada lugar y verificación del check-in.
- **Cámara** (`image_picker`): foto del check-in, guardada solo en la carpeta privada de la app.
- **Almacenamiento local** (`sqflite`): lugares, visitas, favoritos y preferencias.
- **API externa opcional**: Open-Meteo (clima, sin API key) y teselas de OpenStreetMap.

## Regla de negocio

1. **Verificador de check-in** (`lib/logic/verificador_checkin.dart`): distancia haversine entre el usuario y el lugar. Si la precisión del GPS es mayor a 100 m, el resultado es "señal débil". Con 300 m o menos se aprueba. Si no, se rechaza mostrando la distancia ("Estás a 2,4 km del lugar").
2. **Sellos y niveles** (`lib/logic/niveles.dart`): un sello por lugar con visita aprobada. Los niveles son 0-2 Visitante, 3-7 Explorador y 8 o más Embajador. También calcula el progreso por cantón.
3. **Recomendador** (`lib/logic/recomendador.dart`): para cada lugar sin sello se calcula `100 / (1 + km)`, más 25 si la categoría es favorita, más 10 si es playa con buen clima y menos 15 si es playa con lluvia probable. Devuelve el top 3 con una explicación. Sin ubicación, ordena por favoritas y nombre.

## Arquitectura

```
Screen -> Provider (ChangeNotifier) -> Repository / Service -> sqflite / geolocator / image_picker / http
                       |
                       +-> logic/ (Dart puro, con tests)
```

- `lib/models`: Categoria, Lugar, Visita.
- `lib/data`: DbHelper (esquema), SeedLoader (carga y valida `assets/data/lugares.json`), repositorios.
- `lib/services`: ubicación (permisos, servicio, modo demo), cámara, clima, rutas externas.
- `lib/logic`: reglas de negocio puras (haversine, verificador, niveles, recomendador, clima).
- `lib/state`: providers de lugares, ubicación, pasaporte, ajustes, clima y navegación.
- `lib/screens` y `lib/widgets`: UI en Material 3.

La UI nunca llama a SQLite ni a geolocator directamente.

## Manejo de estados y errores

Carga (esqueletos), vacío, error de BD o JSON con reintento, permiso de ubicación denegado (con botón a Ajustes), servicio de ubicación apagado (con botón para activarlo), cámara cancelada (vuelve sin error), check-in rechazado (distancia, "Ver en mapa" y "Cómo llegar"), señal GPS débil y clima no disponible (la app sigue sin ese ajuste). El JSON se valida al cargar: se omiten los registros con coordenadas fuera de rango, categoría inexistente o id duplicado.

## Privacidad

Las fotos, visitas y ubicaciones se guardan solo en el dispositivo. Para el clima se envían coordenadas redondeadas a 2 decimales (unos 1 km) a Open-Meteo. No hay cuentas ni credenciales.

## Instalación

Descarga `esmeraldas-explorer-v1.0.0.apk` desde [Releases](https://github.com/JimSul16/Esmeraldas-Routes/releases) e instálala en Android (permite "instalar apps de origen desconocido" si el teléfono lo pide).

## Cómo ejecutar

```powershell
flutter pub get
```

```powershell
flutter test
```

```powershell
flutter run
```

Para presentar la app lejos de Esmeraldas: Ajustes > Modo demo, y elegir un lugar. Las visitas creadas así quedan marcadas como "Demo".

## Pruebas

Tests unitarios (`flutter test`): haversine, verificador (aprobado, muy lejos, precisión insuficiente, límite de 300 m), niveles (límites 2/3 y 7/8), recomendador (excluye sellados, prioriza favoritas, sin ubicación, clima), validación del JSON, repositorios con SQLite en memoria y versionado del seed.

Pruebas funcionales (emulador Android API 37 y teléfono TECNO LH7n con Android 14, 15/12/2026):

| # | Tipo | Entrada | Esperado | Resultado |
|---|---|---|---|---|
| 1 | Normal | Abrir lugar desde Inicio | Detalle con imagen, historia y distancia | OK en emulador |
| 2 | Normal | Check-in a menos de 300 m (modo demo) | Sello guardado, foto en galería, nivel actualizado | OK en emulador (Playa Las Palmas, 50 m) |
| 3 | Normal | Después de sellar un lugar | "Tu siguiente parada" cambia y excluye el sellado | OK en emulador |
| 4 | Error | Check-in a más de 300 m (real, desde Quito) | Rechazo con distancia en km | OK en teléfono con GPS real: "Estás a 186 km del lugar" (Playa Las Palmas), con Reintentar, Ver en mapa y Cómo llegar |
| 5 | Error | Permiso de ubicación denegado | Tarjeta explicativa y botón a ajustes, sin crash | OK en teléfono: al tocar "No permitir" la app sigue sin crash, muestra el aviso en el onboarding y la tarjeta "Necesitamos tu ubicación" en Inicio |

## Decisiones técnicas

1. **Cambio de idea: de GeoReport a Esmeraldas Explorer.** Pendiente del estudiante: motivo y alternativas consideradas.
2. **sqflite en lugar de shared_preferences o Hive**: lugares, visitas y favoritos se relacionan entre sí (claves foráneas, consultas ordenadas), y eso pide una base relacional.
3. **provider en lugar de setState o Riverpod/Bloc**: alcanza para compartir estado entre pantallas y es fácil de explicar en la defensa.
4. **Datos offline en JSON en lugar de una API de lugares**: no existe una API pública confiable de turismo de Esmeraldas, y en las playas suele faltar señal. El JSON tiene un campo `version` para actualizar el contenido sin borrar las visitas.
5. **Radio de 300 m y filtro de precisión de 100 m**: equilibrio entre la imprecisión del GPS y evitar sellos falsos.
6. **google_fonts fijado en 8.2.1**: la versión 9.0 usa el paquete `material_ui`, con tipos incompatibles con `flutter/material.dart` en Flutter 3.47.

## Contenido e imágenes

- Los datos por confirmar (coordenadas, hoteles, textos) están en [docs/DATOS_POR_VERIFICAR.md](docs/DATOS_POR_VERIFICAR.md).
- Las imágenes se generan con el agente de Google Antigravity siguiendo [docs/PROMPTS_IMAGENES_ANTIGRAVITY.md](docs/PROMPTS_IMAGENES_ANTIGRAVITY.md). Son ilustraciones referenciales y se acreditan como generadas con IA.

## Registro de uso de IA

| Consulta | Propuesta recibida y limitaciones | Decisión | Validación |
|---|---|---|---|
| Estructurar la app según el documento de contexto (Claude Code) | Arquitectura por capas, providers y reglas en Dart puro | Aceptada | `flutter analyze` sin problemas y tests en verde |
| Agregar google_fonts | La última versión (9.0) no compilaba con Flutter 3.47 por usar `material_ui` | Modificada: se fijó la 8.2.1 | Análisis estático limpio |
| Datos de lugares (coordenadas, hoteles) | La IA no tiene datos verificados de hoteles ni coordenadas exactas; sus coordenadas aproximadas quedaron desplazadas en el mapa | Descartada para hoteles; coordenadas reemplazadas por datos de OpenStreetMap (Nominatim) | Revisión visual en el mapa de la app; pendiente confirmar en Google Maps |
| Imágenes de lugares (Antigravity) | 14 ilustraciones editoriales 3:2 (1200x800 px, <200 KB); son ilustraciones referenciales, no fotografías reales de los sitios | Aceptada como ilustraciones referenciales con crédito explícito en `lugares.json` (v2) | Rutas, dimensiones, peso (<200 KB) y `flutter test` en verde; revisadas en emulador y teléfono (Inicio, Detalle y Mapa) |

## Créditos

Mapas © colaboradores de OpenStreetMap. Clima: Open-Meteo.com. Fuentes Outfit e Inter (Google Fonts, OFL).
