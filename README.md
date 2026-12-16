# Esmeraldas Explorer

Guía turística offline de la provincia de Esmeraldas (Ecuador) con un **Pasaporte Esmeraldeño**: sellos que solo se obtienen con una foto y la ubicación GPS verificada en el lugar, y recomendaciones de la siguiente parada.

Proyecto del deber "Reto de innovación con Flutter", Desarrollo de Aplicaciones Móviles, ESFOT - EPN, 2026-B.

**Modalidad:** individual. APK: [Releases](https://github.com/JimSul16/Esmeraldas-Routes/releases). Video: [carpeta en Google Drive](https://drive.google.com/drive/folders/1agjfKh0i6VL7pBq20ZLuagJlDmf87Pdz?usp=drive_link).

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

## Capturas

Tomadas en un teléfono TECNO LH7n (Android 14, tema oscuro) con la v1.0.2 el 15/12/2026. Las fotos tomadas con la cámara se difuminaron para no publicar el entorno de quien probó la app.

### Primer uso

| Captura | Qué muestra | Código |
|---|---|---|
| <img src="docs/capturas/onboarding_1.jpg" width="200" alt="onboarding_1"> | Introducción en tres pasos con indicador de página. | [onboarding_screen.dart](lib/screens/onboarding_screen.dart) (`OnboardingScreen`) |
| <img src="docs/capturas/onboarding_3.jpg" width="200" alt="onboarding_3"> | Último paso: pide el permiso de ubicación con una explicación previa; la cámara se pide recién al sellar. | [onboarding_screen.dart](lib/screens/onboarding_screen.dart), [ubicacion_service.dart](lib/services/ubicacion_service.dart) (`solicitarPermiso`) |

### Inicio y descubrimiento

| Captura | Qué muestra | Código |
|---|---|---|
| <img src="docs/capturas/inicio_sin_ubicacion.jpg" width="200" alt="inicio_sin_ubicacion"> | Inicio sin permiso de ubicación: la app funciona, sin distancias, y el clima usa el centro de Esmeraldas. | [inicio_screen.dart](lib/screens/inicio_screen.dart) (`InicioScreen`, `_TarjetaClima`), [clima_service.dart](lib/services/clima_service.dart) |
| <img src="docs/capturas/permiso_ubicacion.jpg" width="200" alt="permiso_ubicacion"> | Estado de permiso denegado: tarjeta explicativa con botón para permitir (prueba 5). | [tarjeta_permiso.dart](lib/widgets/tarjeta_permiso.dart) (`TarjetaPermiso`) |
| <img src="docs/capturas/inicio.jpg" width="200" alt="inicio"> | Modo demo activo, clima de Open-Meteo con su consejo y carrusel de destacados con distancia. | [inicio_screen.dart](lib/screens/inicio_screen.dart) (`_AvisoDemo`, `_Carrusel`), [clima_reglas.dart](lib/logic/clima_reglas.dart) (`climaPlayaDesde`) |
| <img src="docs/capturas/recomendaciones.jpg" width="200" alt="recomendaciones"> | "Tu siguiente parada": puntaje por distancia, categoría favorita y clima, con la razón de cada sugerencia. | [recomendador.dart](lib/logic/recomendador.dart) (`recomendar`), [geo_utils.dart](lib/logic/geo_utils.dart) (`distanciaMetros`) |
| <img src="docs/capturas/busqueda.jpg" width="200" alt="busqueda"> | Búsqueda por nombre, categoría o cantón. | [inicio_screen.dart](lib/screens/inicio_screen.dart) (`BuscadorLugares`) |
| <img src="docs/capturas/detalle.jpg" width="200" alt="detalle"> | Detalle con imagen (transición Hero), categoría, cantón y distancia. | [detalle_lugar_screen.dart](lib/screens/detalle_lugar_screen.dart) (`DetalleLugarScreen`) |
| <img src="docs/capturas/detalle_info.jpg" width="200" alt="detalle_info"> | Historia, información práctica, favorito, "Ver en mapa" y "Cómo llegar" (Google Maps). | [detalle_lugar_screen.dart](lib/screens/detalle_lugar_screen.dart) (`comoLlegar`, `_BotonFavorito`), [rutas_externas_service.dart](lib/services/rutas_externas_service.dart) |

### Check-in con foto y GPS

| Captura | Qué muestra | Código |
|---|---|---|
| <img src="docs/capturas/checkin_foto.jpg" width="200" alt="checkin_foto"> | Paso 1: tomar la foto en el lugar. | [checkin_screen.dart](lib/screens/checkin_screen.dart) (`_tomarFoto`), [camara_service.dart](lib/services/camara_service.dart) (`tomarFoto`) |
| <img src="docs/capturas/checkin_aprobado.jpg" width="200" alt="checkin_aprobado"> | Ubicación verificada a menos de 300 m; en modo demo la visita queda marcada como "Demo". La foto aparece difuminada en esta captura. | [verificador_checkin.dart](lib/logic/verificador_checkin.dart) (`verificarCheckin`), [ubicacion_service.dart](lib/services/ubicacion_service.dart) (`obtener`) |
| <img src="docs/capturas/sello_nuevo.jpg" width="200" alt="sello_nuevo"> | Sello nuevo con animación de caída y rebote, total de sellos y nivel (prueba 2). | [checkin_screen.dart](lib/screens/checkin_screen.dart) (`_Celebracion`), [pasaporte_provider.dart](lib/state/pasaporte_provider.dart) (`registrarVisita`) |
| <img src="docs/capturas/checkin_rechazo.jpg" width="200" alt="checkin_rechazo"> | Rechazo por distancia con Reintentar, Ver en mapa y Cómo llegar (prueba 4). | [checkin_screen.dart](lib/screens/checkin_screen.dart) (`_verificar`), [verificador_checkin.dart](lib/logic/verificador_checkin.dart) |

### Mapa

| Captura | Qué muestra | Código |
|---|---|---|
| <img src="docs/capturas/mapa.jpg" width="200" alt="mapa"> | Mapa de OpenStreetMap con marcadores por categoría, filtros, leyenda y posición del usuario. | [mapa_screen.dart](lib/screens/mapa_screen.dart) (`MapaScreen`, `_Marcador`, `_Leyenda`) |
| <img src="docs/capturas/mapa_ficha.jpg" width="200" alt="mapa_ficha"> | Ficha del lugar al tocar un marcador. | [mapa_screen.dart](lib/screens/mapa_screen.dart) (`_mostrarLugar`) |
| <img src="docs/capturas/mapa_enfocado.jpg" width="200" alt="mapa_enfocado"> | Abierto desde "Ver en mapa": el mapa nace centrado en el lugar. | [mapa_screen.dart](lib/screens/mapa_screen.dart) (`initState`, `_enfocarPendiente`), [navegacion_provider.dart](lib/state/navegacion_provider.dart) |

### Pasaporte

| Captura | Qué muestra | Código |
|---|---|---|
| <img src="docs/capturas/pasaporte.jpg" width="200" alt="pasaporte"> | Nivel, sellos obtenidos y progreso por cantón con barras animadas. | [pasaporte_screen.dart](lib/screens/pasaporte_screen.dart) (`_TarjetaNivel`), [niveles.dart](lib/logic/niveles.dart) (`nivelPorSellos`, `progresoPorCanton`) |
| <img src="docs/capturas/pasaporte_sellos.jpg" width="200" alt="pasaporte_sellos"> | Colección de sellos: obtenidos en color, pendientes con candado. | [sello_widget.dart](lib/widgets/sello_widget.dart) (`SelloWidget`) |
| <img src="docs/capturas/pasaporte_galeria.jpg" width="200" alt="pasaporte_galeria"> | Galería de fotos de las visitas con la etiqueta "Demo" (fotos difuminadas en la captura). | [pasaporte_screen.dart](lib/screens/pasaporte_screen.dart) (`_MiniaturaVisita`), [visita_repository.dart](lib/data/visita_repository.dart) |

### Ajustes

| Captura | Qué muestra | Código |
|---|---|---|
| <img src="docs/capturas/ajustes.jpg" width="200" alt="ajustes"> | Categorías favoritas para el recomendador y modo demo para presentar lejos de Esmeraldas. | [ajustes_screen.dart](lib/screens/ajustes_screen.dart), [ajustes_provider.dart](lib/state/ajustes_provider.dart), [ubicacion_provider.dart](lib/state/ubicacion_provider.dart) (`configurarDemo`) |

### Novedades de la v1.1 (en desarrollo)

Capturas de la rama `feat/v1.1-supabase` (v1.1.0) en el mismo teléfono. La configuración de Supabase está en [docs/supabase/CONFIGURAR.md](docs/supabase/CONFIGURAR.md).

| Captura | Qué muestra | Código |
|---|---|---|
| <img src="docs/capturas/v11_pasaporte.jpg" width="200" alt="v11_pasaporte"> | Carné del pasaporte digital: titular, número `ESM-XXXXXX`, nivel y sellos. El contador de sellos sube animado. | [carne_pasaporte.dart](lib/widgets/carne_pasaporte.dart) (`CarnePasaporte`), [carne.dart](lib/logic/carne.dart) (`generarNumeroPasaporte`), [preferencias_repository.dart](lib/data/preferencias_repository.dart) (`numeroPasaporte`) |
| <img src="docs/capturas/v11_carne_qr.jpg" width="200" alt="v11_carne_qr"> | Al tocarlo, el carné gira en 3D y muestra un QR solo con datos públicos (sin correo, fotos ni ubicaciones). | [carne_pasaporte.dart](lib/widgets/carne_pasaporte.dart) (`_Reverso`), [carne.dart](lib/logic/carne.dart) (`textoQrCarne`) |
| <img src="docs/capturas/v11_confeti.jpg" width="200" alt="v11_confeti"> | Confeti al ganar un sello nuevo; no aparece si el teléfono pide reducir animaciones (foto difuminada). | [confeti.dart](lib/widgets/confeti.dart) (`Confeti`), [checkin_screen.dart](lib/screens/checkin_screen.dart) |
| <img src="docs/capturas/v11_ajustes_cuenta.jpg" width="200" alt="v11_ajustes_cuenta"> | Sección Cuenta en Ajustes. La cuenta es opcional: sin Supabase configurado la app funciona solo en el teléfono. | [seccion_cuenta.dart](lib/widgets/seccion_cuenta.dart) (`SeccionCuenta`), [cuenta_provider.dart](lib/state/cuenta_provider.dart) |
| <img src="docs/capturas/v11_crear_cuenta.jpg" width="200" alt="v11_crear_cuenta"> | Registro con nombre, correo y contraseña; el nombre aparece en el carné. | [acceso_screen.dart](lib/screens/cuenta/acceso_screen.dart) (`AccesoScreen`), [cuenta_service.dart](lib/services/cuenta_service.dart) (`registrar`) |
| <img src="docs/capturas/v11_validacion.jpg" width="200" alt="v11_validacion"> | Validación de campos en español antes de llamar al servidor. | [validaciones_cuenta.dart](lib/logic/validaciones_cuenta.dart) (`validarCorreo`, `validarContrasena`) |
| <img src="docs/capturas/v11_entrar.jpg" width="200" alt="v11_entrar"> | Inicio de sesión con enlace para recuperar la contraseña. | [acceso_screen.dart](lib/screens/cuenta/acceso_screen.dart), [cuenta_service.dart](lib/services/cuenta_service.dart) (`iniciarSesion`) |
| <img src="docs/capturas/v11_recuperar.jpg" width="200" alt="v11_recuperar"> | Recuperar la contraseña con un código enviado al correo (sin enlaces profundos). | [recuperar_screen.dart](lib/screens/cuenta/recuperar_screen.dart) (`RecuperarScreen`), [cuenta_service.dart](lib/services/cuenta_service.dart) (`restablecerContrasena`) |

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

Descarga el APK de la versión más reciente desde [Releases](https://github.com/JimSul16/Esmeraldas-Routes/releases) e instálala en Android (permite "instalar apps de origen desconocido" si el teléfono lo pide).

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

1. **Cambio de idea: de GeoReport a Esmeraldas Explorer.** Se cambió por los tiempos de programación disponibles y por la elección del stack para implementarla.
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
