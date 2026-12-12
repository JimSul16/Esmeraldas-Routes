# Esmeraldas Explorer: contexto y prompt de desarrollo

## 0. Prompt para el agente de IA

> Eres un desarrollador Flutter senior. Vas a programar la app "Esmeraldas Explorer" descrita en este documento, dentro del proyecto Flutter existente en la carpeta actual.
>
> Reglas:
> 1. Lee este documento completo y el `pubspec.yaml` antes de escribir código. No vuelvas a leer archivos que no cambiaron.
> 2. Respeta la arquitectura de la sección 4: la UI no llama a SQLite ni a geolocator directamente; pasa por providers -> repositorios/servicios. La carpeta `logic/` es Dart puro (sin imports de Flutter) y lleva tests unitarios.
> 3. No inventes versiones de paquetes: agrégalos con `flutter pub add <paquete>` y usa la API que trae la versión instalada (revisa su documentación en pub.dev si dudas).
> 4. Trabaja por fases (sección 9). Al terminar cada fase: `flutter analyze` sin errores, `flutter test` en verde, y propone un commit con mensaje convencional (`feat:`, `fix:`, `test:`, `docs:`, `chore:`). No hagas un único commit gigante. No alteres fechas ni historial.
> 5. Toda la UI y los textos en español (Ecuador). Código (nombres de clases y variables) en español sin tildes, coherente con este documento.
> 6. Maneja siempre los estados: cargando, vacío, error, permiso denegado, servicio de ubicación apagado.
> 7. No subas credenciales ni datos personales. Las fotos y ubicaciones del usuario solo se guardan en el dispositivo.
> 8. Si un dato real (coordenadas, hoteles) está marcado como VERIFICAR, no lo inventes: deja el marcador y avísame.
> 9. Por ahora solo programar. Las pruebas en dispositivo físico y la APK se harán al final.

---

## 1. Contexto académico

- Asignatura: Desarrollo de Aplicaciones Móviles (EPN, ESFOT). Deber "Reto de innovación con Flutter".
- Último commit: lunes 14 dic 2026. Entrega: martes 15 dic. Prueba: miércoles 16 dic.
- Requisitos obligatorios del enunciado:
  - App Flutter/Dart para Android, mínimo 3 pantallas, navegación y gestión de estado.
  - Al menos un sensor/capacidad del dispositivo o API externa (aquí: cámara, GPS, almacenamiento; API de clima opcional).
  - Regla de negocio propia que transforme datos en acción/recomendación.
  - Manejo de carga, errores, permisos denegados, datos inválidos, sensores no disponibles.
  - Separación UI / lógica / servicios; protección de datos personales.
  - APK instalable; README completo; 5 pruebas (3 normales, 2 de error); 3 decisiones técnicas; registro de uso de IA.
- Cambio de idea documentado: se pasó de "GeoReport" a "Esmeraldas Explorer" (va en la sección de decisiones del README).

## 2. Problema y propuesta de valor

- Problema: la información turística de la provincia de Esmeraldas está dispersa; el turista no sabe qué tiene cerca, la historia de cada lugar, ni guarda un registro verificable de su recorrido.
- Usuarios: turistas nacionales y extranjeros, estudiantes en salidas de campo.
- Propuesta: guía offline de playas, naturaleza, historia/cultura, hoteles y gastronomía, con un **Pasaporte Esmeraldeño**: sellos que solo se obtienen con foto + ubicación GPS verificada en el lugar, y recomendaciones de la siguiente parada.

## 3. Funcionalidades

| # | Funcionalidad | Prioridad |
|---|---|---|
| F1 | Onboarding (3 slides) + solicitud de permisos de ubicación y cámara | MVP |
| F2 | Catálogo de lugares por categoría y cantón, búsqueda por nombre | MVP |
| F3 | Detalle de lugar: imagen, descripción, historia, distancia actual, crédito de imagen, favorito | MVP |
| F4 | Check-in verificado: foto + GPS, regla de distancia (sección 6.1) | MVP |
| F5 | Pasaporte: sellos, nivel, progreso por cantón, galería de fotos propias | MVP |
| F6 | Recomendador "Tu siguiente parada" (sección 6.3) | MVP |
| F7 | Modo demo: ubicación simulada elegible desde Ajustes | MVP |
| F8 | Mapa OpenStreetMap con marcadores por categoría y estado de visita | Opcional |
| F9 | Clima con Open-Meteo para sugerir playa vs. actividad bajo techo | Opcional |

## 4. Arquitectura

```
lib/
  main.dart                 # init DB, providers, MaterialApp.router o Navigator
  app_router.dart           # rutas con nombre
  theme.dart                # Material 3, colores, tipografía
  models/
    categoria.dart
    lugar.dart
    visita.dart
  data/
    db_helper.dart          # apertura sqflite, onCreate, versiones
    seed_loader.dart        # carga assets/data/lugares.json la primera vez
    lugar_repository.dart
    visita_repository.dart
    preferencias_repository.dart
  services/
    ubicacion_service.dart  # geolocator: permisos, servicio activo, posición, modo demo
    camara_service.dart     # image_picker + copia a carpeta de documentos
    clima_service.dart      # (opcional) http a Open-Meteo
  logic/                    # Dart puro + tests
    geo_utils.dart          # haversine
    verificador_checkin.dart
    recomendador.dart
    niveles.dart
  state/
    lugares_provider.dart
    pasaporte_provider.dart
    ubicacion_provider.dart
    ajustes_provider.dart
  screens/
    onboarding_screen.dart
    home_shell.dart         # NavigationBar: Inicio, Mapa, Pasaporte, Ajustes
    inicio_screen.dart
    lista_categoria_screen.dart
    detalle_lugar_screen.dart
    checkin_screen.dart
    pasaporte_screen.dart
    mapa_screen.dart        # opcional
    ajustes_screen.dart
  widgets/
    tarjeta_lugar.dart
    chip_categoria.dart
    sello_widget.dart
    barra_progreso_canton.dart
    estado_cargando.dart    # esqueletos
    estado_vacio.dart
    estado_error.dart
    tarjeta_permiso.dart
assets/
  data/lugares.json
  images/lugares/*.webp|jpg
test/
  geo_utils_test.dart
  verificador_checkin_test.dart
  recomendador_test.dart
  niveles_test.dart
```

Flujo de datos: `Screen -> Provider (ChangeNotifier) -> Repository/Service -> sqflite / geolocator / image_picker`. La lógica de `logic/` recibe datos ya cargados y devuelve resultados; no accede a la BD.

Paquetes candidatos (agregar con `flutter pub add`, verificar compatibilidad): `provider`, `sqflite`, `path`, `path_provider`, `geolocator`, `image_picker`, `google_fonts`, `flutter_animate`, `flutter_map`, `latlong2`, `http` (solo si se hace clima), `intl`.

Permisos Android a declarar según la documentación de cada paquete instalado (ubicación fina/aproximada, cámara).

## 5. Base de datos (sqflite)

```sql
CREATE TABLE categorias (
  id TEXT PRIMARY KEY,          -- 'playa','naturaleza','historia','hotel','gastronomia'
  nombre TEXT NOT NULL,
  icono TEXT NOT NULL,          -- nombre del Icons.*
  color INTEGER NOT NULL        -- ARGB
);

CREATE TABLE lugares (
  id TEXT PRIMARY KEY,
  nombre TEXT NOT NULL,
  categoria_id TEXT NOT NULL REFERENCES categorias(id),
  canton TEXT NOT NULL,
  descripcion TEXT NOT NULL,
  historia TEXT,
  lat REAL NOT NULL,
  lng REAL NOT NULL,
  imagen_asset TEXT NOT NULL,
  credito_imagen TEXT NOT NULL,
  horario TEXT,
  precio_ref TEXT
);

CREATE TABLE visitas (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  lugar_id TEXT NOT NULL REFERENCES lugares(id),
  foto_path TEXT NOT NULL,
  lat REAL NOT NULL,
  lng REAL NOT NULL,
  precision_m REAL NOT NULL,
  distancia_m REAL NOT NULL,
  modo_demo INTEGER NOT NULL DEFAULT 0,
  nota TEXT,
  fecha TEXT NOT NULL           -- ISO 8601
);

CREATE TABLE favoritos (
  lugar_id TEXT PRIMARY KEY REFERENCES lugares(id),
  fecha TEXT NOT NULL
);

CREATE TABLE preferencias (
  clave TEXT PRIMARY KEY,       -- 'onboarding_visto','categorias_favoritas','modo_demo','demo_lugar_id'
  valor TEXT NOT NULL
);
```

- Seed: si `lugares` está vacía, cargar `assets/data/lugares.json` dentro de una transacción.
- Fotos: copiar el archivo devuelto por image_picker a `<documentos>/visitas/<timestamp>.jpg`; guardar solo la ruta.
- Validar datos del JSON al cargar (lat entre -90 y 90, lng entre -180 y 180, categoría existente); registros inválidos se omiten y se registra el error en consola.

## 6. Reglas de negocio (logic/)

### 6.1 Verificador de check-in
Entradas: posición del usuario (lat, lng, precisión en m), lugar (lat, lng).
- `distancia = haversine(usuario, lugar)` en metros (radio Tierra 6 371 000 m).
- Si `precision > 100` -> resultado `precisionInsuficiente` ("Señal GPS débil, intenta al aire libre").
- Si `distancia <= 300` -> `aprobado`.
- Si no -> `muyLejos` con la distancia formateada ("Estás a 2,4 km del lugar").
- Devuelve un objeto `ResultadoCheckin { estado, distanciaM, mensaje }`.

### 6.2 Sellos y niveles
- Un lugar da **un sello** la primera vez que tiene una visita aprobada; visitas posteriores se guardan en la galería pero no suman sellos.
- Niveles por número de sellos: 0-2 `Visitante`, 3-7 `Explorador`, 8 o más `Embajador`.
- Progreso por cantón = sellos del cantón / lugares del cantón.

### 6.3 Recomendador "Tu siguiente parada"
Para cada lugar **sin sello**:
```
puntaje = 100 / (1 + distancia_km)
        + 25 si su categoría está en las favoritas del usuario
        + 10 si categoría == 'playa' y clima es bueno (solo si F9 existe)
        - 15 si categoría == 'playa' y hay lluvia probable (solo si F9 existe)
```
- Ordenar descendente; devolver top 3 con una explicación legible: "A 6 km · en tu categoría favorita".
- Sin ubicación disponible: ordenar solo por favoritas y nombre, y mostrar aviso.

### 6.4 Modo demo
- En Ajustes, interruptor "Modo demo" y selector de lugar. Si está activo, `UbicacionService` devuelve las coordenadas del lugar elegido desplazadas unos 50 m y precisión 10 m.
- Las visitas creadas en modo demo se guardan con `modo_demo = 1` y se muestran con una etiqueta "Demo".

## 7. Interfaz

### 7.1 Identidad visual
- Material 3, `ColorScheme.fromSeed` con turquesa Pacífico como semilla (p. ej. `0xFF0E9AA7`), secundario verde manglar (`0xFF2E7D5B`), fondo arena claro (`0xFFFAF5EC`), acción coral (`0xFFFF7A59`). Modo oscuro soportado.
- Tipografía con `google_fonts`: títulos Outfit (o Poppins), texto Inter.
- Bordes redondeados 16-20, tarjetas con imagen a sangre, chips con icono + color por categoría (nunca solo color).

### 7.2 Pantallas
| Pantalla | Contenido | Movimiento |
|---|---|---|
| Onboarding | 3 slides (Descubre, Sella tu visita, Tu pasaporte), botón permisos | PageView, indicador de puntos animado |
| Home shell | NavigationBar: Inicio, Mapa, Pasaporte, Ajustes | Transición fade entre pestañas |
| Inicio | Saludo, carrusel destacados, chips de categoría, "Tu siguiente parada", "Cerca de ti", buscador | Carrusel con PageView y escala, lista con entrada escalonada (flutter_animate) |
| Lista por categoría | Tarjetas filtradas, filtro por cantón | Entrada escalonada, pull-to-refresh |
| Detalle | SliverAppBar con imagen Hero, nombre, cantón, distancia, descripción, historia, crédito de imagen, favorito, botón "Sellar visita" | Hero desde la tarjeta, cabecera colapsable, corazón animado |
| Check-in | Tomar foto, vista previa, verificación GPS, nota opcional, guardar | Estado "Verificando ubicación...", sello que cae con rebote + HapticFeedback |
| Pasaporte | Nivel, barra global, barras por cantón, cuadrícula de sellos (bloqueados en gris), galería | Barras que se llenan animadas, sellos con fade-in |
| Mapa (opcional) | flutter_map con tiles OSM (configurar userAgentPackageName), marcadores por categoría, gris si no visitado | Hoja inferior con mini tarjeta al tocar marcador |
| Ajustes | Categorías favoritas, modo demo, créditos, acerca de | Switches animados |

### 7.3 Estados obligatorios (usar AnimatedSwitcher entre ellos)
- Cargando: esqueletos de tarjetas.
- Vacío: icono grande + texto + acción ("Aún no tienes sellos. Empieza por la playa más cercana").
- Permiso denegado: tarjeta explicativa + botón "Abrir ajustes".
- Servicio de ubicación apagado: tarjeta + botón "Activar ubicación".
- Cámara cancelada: volver sin error.
- Check-in rechazado: mostrar distancia y botón "Ver en mapa" / "Cómo llegar".
- Error de BD o JSON: mensaje y botón reintentar.

## 8. Datos iniciales (assets/data/lugares.json)

Formato:
```json
{
  "categorias": [
    {"id": "playa", "nombre": "Playas", "icono": "beach_access", "color": 4278230695}
  ],
  "lugares": [
    {
      "id": "playa-atacames",
      "nombre": "Playa de Atacames",
      "categoria_id": "playa",
      "canton": "Atacames",
      "descripcion": "VERIFICAR/REDACTAR",
      "historia": "VERIFICAR/REDACTAR",
      "lat": 0.0, "lng": 0.0,
      "imagen_asset": "assets/images/lugares/playa-atacames.jpg",
      "credito_imagen": "Autor, licencia, fuente",
      "horario": null,
      "precio_ref": null
    }
  ]
}
```

Lugares a incluir (coordenadas y textos: VERIFICAR en Google Maps / fuentes oficiales antes de cargar):
- Playas: Las Palmas (Esmeraldas), Atacames, Súa, Same, Tonsupa, Mompiche, Muisne.
- Naturaleza: Reserva Ecológica Manglares Cayapas-Mataje, Isla de los Pájaros (Muisne), Cascada de Taseche (Eloy Alfaro), Reserva Mache Chindul.
- Historia y cultura: sitio/cultura La Tolita, Museo y Centro Cultural de Esmeraldas, marimba esmeraldeña (patrimonio inmaterial), Alonso de Illescas.
- Hoteles: 5-8 hoteles reales de Atacames, Same y Mompiche (VERIFICAR que estén operando).
- Gastronomía: encocado, tapao, cocada (pueden ir como lugares tipo "gastronomia" con un sitio representativo, o como sección informativa sin check-in).

Imágenes: fotos propias o de Wikimedia Commons con licencia libre; registrar autor y licencia en `credito_imagen`. Comprimir (máx. ~200 KB cada una), 15-20 en total.

## 9. Fases de programación y commits

| Fase | Contenido | Commit sugerido |
|---|---|---|
| 1 | Paquetes, theme.dart, rutas, home shell con 4 pestañas vacías | `chore: dependencias y tema Material 3`, `feat: navegación principal` |
| 2 | Modelos, db_helper, seed_loader, repositorios, JSON con 3 lugares de prueba | `feat: base de datos SQLite y carga inicial` |
| 3 | logic/ completo + tests (haversine, verificador, niveles, recomendador) | `feat: reglas de check-in y recomendación`, `test: lógica de negocio` |
| 4 | Providers, Inicio, Lista por categoría, Detalle con Hero | `feat: pantallas de inicio y detalle` |
| 5 | UbicacionService (permisos, servicio, modo demo), CamaraService, pantalla Check-in | `feat: check-in con cámara y GPS` |
| 6 | Pasaporte (sellos, niveles, progreso, galería), favoritos | `feat: pasaporte esmeraldeño` |
| 7 | Estados de error/vacío/carga, onboarding, ajustes, animaciones | `feat: estados de error y onboarding` |
| 8 (opc.) | Mapa OSM, clima Open-Meteo | `feat: mapa de lugares`, `feat: recomendación por clima` |
| 9 | Completar JSON con datos verificados e imágenes | `feat: contenido turístico de Esmeraldas` |
| 10 (al final) | Pruebas en dispositivo, APK release, README, video | `docs: README final` |

## 10. Pruebas planificadas (para el README)

| # | Tipo | Entrada | Esperado |
|---|---|---|---|
| 1 | Normal | Abrir lugar desde Inicio | Detalle con imagen, historia y distancia |
| 2 | Normal | Check-in a < 300 m (modo demo) | Sello guardado, foto en galería, nivel actualizado |
| 3 | Normal | Tras sellar un lugar | "Tu siguiente parada" cambia y excluye el sellado |
| 4 | Error | Check-in a > 300 m (real, desde Quito) | Rechazo con distancia en km |
| 5 | Error | Permiso de ubicación/cámara denegado | Tarjeta explicativa y botón a ajustes, sin crash |

Tests unitarios mínimos: haversine con distancia conocida, verificador (aprobado / muy lejos / precisión insuficiente), niveles en los límites 2/3 y 7/8, recomendador excluye sellados y prioriza favoritas.

## 11. Decisiones técnicas a documentar

1. Cambio de idea: GeoReport -> Esmeraldas Explorer (motivo, alternativas).
2. sqflite vs shared_preferences vs Hive: relaciones entre lugares, visitas y favoritos -> sqflite.
3. provider vs setState vs Riverpod/Bloc: suficiente y explicable en la prueba -> provider.
4. Datos offline en JSON vs API externa de lugares: no hay API pública fiable de turismo de Esmeraldas; offline funciona sin señal en playas.
5. Radio de 300 m y filtro de precisión: equilibrio entre GPS impreciso y evitar sellos falsos.

## 12. Registro de uso de IA (plantilla)

| Consulta | Propuesta recibida y limitaciones | Decisión (aceptada/modificada/descartada) | Validación |
|---|---|---|---|
| | | | |

Incluir al menos 3 filas y una propuesta modificada o descartada.

## 13. Pendientes del estudiante

- [ ] Enlace al repositorio y modalidad (individual o pareja).
- [ ] Confirmar Flutter instalado (`flutter doctor`) y Android físico para el final.
- [ ] Coordenadas, textos e imágenes verificados.
- [ ] Video de 3-5 minutos y APK en GitHub Releases.
