# Configurar Supabase (v1.1)

La app funciona sin esto: sin configuración se usa solo en el teléfono, como la v1.0. Estos pasos activan las cuentas, el pasaporte en la nube y las fotos.

## 1. Crear el proyecto

1. Entra a <https://supabase.com>, crea una cuenta y un proyecto (plan Free).
2. Región sugerida: la más cercana disponible (por ejemplo, São Paulo).
3. Guarda la contraseña de la base de datos en tu gestor de contraseñas. La app no la usa.

## 2. Crear las tablas y permisos

1. En el panel: **SQL Editor > New query**.
2. Pega todo el contenido de [`esquema.sql`](esquema.sql) y pulsa **Run**.
3. Revisa en **Table Editor** que existan `perfiles` y `visitas`, y en **Storage** el bucket `fotos-visitas` (privado).

## 3. Correos con código (sin enlaces)

La app confirma el correo y recupera la contraseña con un **código de 6 dígitos**, así no necesita enlaces profundos.

En **Authentication > Emails > Templates**:

- **Confirm signup**: agrega al cuerpo `Tu código es: {{ .Token }}`
- **Reset password**: agrega al cuerpo `Tu código es: {{ .Token }}`

Notas:

- Para la demo en clase puedes desactivar la confirmación en **Authentication > Sign In / Providers > Email > Confirm email**. Así la cuenta queda activa al registrarse.
- El servidor de correo incluido en el plan Free envía pocos correos por hora. Si se agota, la app muestra "Demasiados intentos".

## 4. Pasar la URL y la clave a la app

En **Project Settings > API Keys** copia la **Publishable key** (o la `anon` en proyectos antiguos) y, en **Data API**, la **URL** del proyecto.

> Nunca uses la clave `service_role` / `secret` en la app ni la subas a GitHub.

Ejecuta:

```powershell
flutter run --dart-define=SUPABASE_URL=https://TU-PROYECTO.supabase.co --dart-define=SUPABASE_KEY=TU_CLAVE_PUBLICA
```

Para el APK:

```powershell
flutter build apk --release --dart-define=SUPABASE_URL=https://TU-PROYECTO.supabase.co --dart-define=SUPABASE_KEY=TU_CLAVE_PUBLICA
```

La clave pública puede ir dentro del APK: la seguridad la dan las políticas RLS de `esquema.sql`, que solo dejan a cada usuario ver sus propios datos.

## 5. Mantener el proyecto activo

Los proyectos Free se pausan tras 7 días sin actividad. Antes de una presentación, abre el panel y, si está pausado, pulsa **Restore project**.
