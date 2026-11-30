# Doulapp

App móvil Flutter de acompañamiento posparto. Proyecto académico, Universidad Icesi.

> «Tu bienestar también importa.»

La app acompaña a la persona que cuida, no al bebé. El tono del producto es parte
del requisito: lenguaje sin culpa, sin metas ni rachas, una sola decisión por
pantalla y acciones principales en el tercio inferior, para usarla con una mano.

## Entrega final del MVP (Sprint 3)

- **Versión evaluada:** tag [`v2.0.2`](https://github.com/s3ph1code/ProyectoApps_Mobiles/releases/tag/v2.0.2)
  sobre `main` (el enlace al commit está en la página del tag).
- **Cómo correrla:** [Demo en local](#demo-en-local-sin-despliegue) (no hay
  despliegue público: la app usa un Supabase local).
- **Video demo:** https://youtu.be/zfD73utfcHo
- **Cómo navegar los flujos:** [Recorrido para probar el flujo](#recorrido-para-probar-el-flujo),
  [Cuentas de demostración](#cuentas-de-demostración) y
  [Recorrido por rol](#recorrido-por-rol-para-el-video).
- **Seguridad:** [Seguridad y permisos por rol](#seguridad-y-permisos-por-rol-s3-t2).
- **Cierre:** [Retrospectiva del proyecto](#retrospectiva-del-proyecto).

## Entrega del Sprint 2

- **Versión evaluada:** tag [`v1.1.2`](https://github.com/s3ph1code/ProyectoApps_Mobiles/releases/tag/v1.1.2)
  (commit [`4927e59`](https://github.com/s3ph1code/ProyectoApps_Mobiles/commit/4927e590f9637e92c0428e9a88e125e26a19f193))
- **Video demo:** https://youtu.be/0TY4fv81n6Q
- **Cómo navegar los flujos:** [Recorrido para probar el flujo](#recorrido-para-probar-el-flujo)
  y [Cuentas de demostración](#cuentas-de-demostración).

## Requisitos

- Flutter 3.44 o superior (Dart 3.12)
- Una cuenta de [Supabase](https://supabase.com)

## Puesta en marcha

```bash
flutter pub get
cp .env.example .env    # en Windows: copy .env.example .env
```

Completa `.env` con los datos del proyecto de Supabase:

```
SUPABASE_URL=https://<ref>.supabase.co
SUPABASE_ANON_KEY=<clave pública del proyecto>
```

Ambos valores están en el panel de Supabase, en **Project Settings → API**.
`SUPABASE_ANON_KEY` es la clave pública (Supabase la llama *anon key* o
*publishable key*): es segura en el cliente, al contrario que la *service role
key*, que nunca debe salir del servidor.

`.env` está en `.gitignore`. Cada integrante crea el suyo a partir de
`.env.example`.

```bash
flutter run
```

## Demo en local (sin despliegue)

La entrega no tiene un servidor público: la app se conecta a un Supabase que
corre en la misma máquina con Docker. Con Docker Desktop abierto:

```bash
supabase start             # levanta Supabase en http://127.0.0.1:54321
supabase migration up      # aplica las migraciones 0001–0011 que falten
```

En `.env`, `SUPABASE_URL=http://127.0.0.1:54321` y `SUPABASE_ANON_KEY` con el
`ANON_KEY` que muestra `supabase status`. Si la base es nueva, crear las tres
[cuentas de demostración](#cuentas-de-demostración) desde la app y ejecutar los
*seeds* (ver [Configuración de Supabase](#configuración-de-supabase)); Supabase
Studio queda en http://127.0.0.1:54323.

Para verla en el navegador (como en el video), compilar y servir la versión
web:

```bash
flutter build web --release
python3 -m http.server 3000 --directory build/web
```

y abrir http://localhost:3000 con la ventana en tamaño de teléfono. También
se puede usar `flutter run` en un emulador Android o un simulador iOS (en
Android, `127.0.0.1` es el propio emulador: usar `http://10.0.2.2:54321`). El
inicio de sesión con Google no funciona en local; las cuentas de correo sí.

## Configuración de Supabase

1. Crear un proyecto en Supabase.
2. Abrir **SQL Editor** y ejecutar
   [`supabase/migrations/0001_identity.sql`](supabase/migrations/0001_identity.sql).
   Crea `roles`, `profiles`, `user_preferences`, `user_roles`, los triggers y las
   políticas de RLS.
3. Para el Sprint 2, ejecutar después
   [`supabase/migrations/0002_wellbeing_activities_rls.sql`](supabase/migrations/0002_wellbeing_activities_rls.sql)
   (microdescansos y bienestar, con sus políticas de RLS) y, si se quieren datos
   de prueba, [`supabase/seed_demo_content.sql`](supabase/seed_demo_content.sql).
4. Ejecutar [`supabase/migrations/0003_avatars.sql`](supabase/migrations/0003_avatars.sql)
   (bucket de fotos de perfil).
5. Para el Sprint 3, ejecutar
   [`supabase/migrations/0004_community_moderation.sql`](supabase/migrations/0004_community_moderation.sql):
   tablas de comunidad, moderación y notificaciones, sus políticas de RLS, la
   vista `post_feed`, la función `create_post` y las categorías de la
   comunidad. Se puede ejecutar más de una vez.
6. Ejecutar
   [`supabase/migrations/0005_comment_length.sql`](supabase/migrations/0005_comment_length.sql)
   (límite de 1000 caracteres en los comentarios) y
   [`supabase/migrations/0006_post_feed_my_reaction.sql`](supabase/migrations/0006_post_feed_my_reaction.sql)
   (agrega `my_reaction` a la vista `post_feed`). Las dos se pueden ejecutar
   más de una vez.
7. Ejecutar
   [`supabase/migrations/0007_function_hardening.sql`](supabase/migrations/0007_function_hardening.sql)
   (quita a `anon` el permiso de ejecutar las funciones auxiliares y fija el
   `search_path`) y
   [`supabase/migrations/0008_admin_role_guard.sql`](supabase/migrations/0008_admin_role_guard.sql)
   (impide que una administradora se quite a sí misma el rol). Las dos se
   pueden ejecutar más de una vez.
8. Ejecutar
   [`supabase/migrations/0009_post_media_storage.sql`](supabase/migrations/0009_post_media_storage.sql)
   (bucket `post-media` e imágenes en `post_feed`),
   [`supabase/migrations/0010_notifications_triggers.sql`](supabase/migrations/0010_notifications_triggers.sql)
   (avisos por comentarios y reacciones, respetando `allow_notifications`) y
   [`supabase/migrations/0011_security_review.sql`](supabase/migrations/0011_security_review.sql)
   (revisión de seguridad del Sprint 3: nada para `anon` y edición por columnas;
   ver [Seguridad y permisos por rol](#seguridad-y-permisos-por-rol-s3-t2)).
   Las tres se pueden ejecutar más de una vez.
9. Crear las cuentas de demostración desde la app y ejecutar
   [`supabase/seed_demo_roles.sql`](supabase/seed_demo_roles.sql) (ver
   [Roles](#roles)). Después, si se quieren publicaciones de ejemplo,
   [`supabase/seed_demo_community.sql`](supabase/seed_demo_community.sql), que
   reparte seis publicaciones con comentarios entre las tres cuentas más
   antiguas.
10. En **Authentication → Providers**, dejar *Email* habilitado (y *Google*
   si se quiere el inicio de sesión con Google).
11. Opcional: ejecutar [`supabase/tests/rls_matrix.sql`](supabase/tests/rls_matrix.sql)
   para comprobar los permisos de cada rol (no deja cambios).
12. Para probar el registro sin revisar el correo, desactivar **Confirm email**
   en **Authentication → Sign In / Providers → Email**. Si se deja activo, el
   inicio de sesión responderá «Falta confirmar tu correo» hasta que la usuaria
   abra el enlace.

[`supabase/schema.sql`](supabase/schema.sql) contiene el esquema completo de la
app (26 tablas en 5 módulos). Las migraciones de `supabase/migrations` se aplican
en orden: identidad (0001), microdescansos y bienestar (0002), fotos de perfil
(0003), comunidad, moderación y notificaciones (0004), largo de los
comentarios (0005), mi reacción en el feed (0006), endurecimiento de funciones
(0007), la guarda del rol de administradora (0008), imágenes de las
publicaciones (0009), avisos dentro de la app (0010) y la revisión de
seguridad (0011). Los *seeds* van después: `seed_demo_content.sql`
(microdescansos y necesidades), `seed_demo_roles.sql` (roles de las cuentas de
demostración) y `seed_demo_community.sql` (publicaciones de ejemplo).

La identidad la gestiona **Supabase Auth**: no hay tablas de contraseñas ni de
identidades de proveedor. `public.profiles` cuelga de `auth.users` y comparte su
`id`. El trigger `handle_new_user` crea la fila de `profiles`,
`user_preferences` y `user_roles` en cuanto Supabase registra al usuario, para
que no exista una cuenta autenticada sin perfil.

## Arquitectura

Clean Architecture por feature, BLoC en presentación y Supabase como backend.

```
lib/
├── main.dart
├── injection_container.dart          # registro de get_it
│
├── core/
│   ├── config/supabase_config.dart   # init del cliente, lee .env
│   ├── error/                        # exceptions.dart y failures.dart
│   ├── router/app_router.dart        # rutas con GoRouter y provisión de BLoC
│   ├── usecase/usecase.dart          # UseCase<T, Params>
│   └── theme/                        # colores, tipografía, radios, tema
│
└── features/
    ├── auth/                         # registro, login, logout, recuperar acceso, sesión
    ├── profile/                      # resumen del perfil, edición de nombre/bio y foto de perfil
    ├── preferences/                  # preferencias de notificaciones, recordatorios y privacidad
    ├── wellbeing/                    # check-in de ánimo, historial, necesidades y recomendaciones
    ├── activities/                   # catálogo de microdescansos, detalle, sesión y guardadas
    ├── community/                    # feed, publicar con imágenes, comentar, reaccionar, guardar, temas, compartir
    ├── moderation/                   # reportar contenido, panel de reportes y ocultar/eliminar
    ├── administration/               # asignar y quitar el rol de moderadora
    ├── blocking/                     # bloquear y desbloquear usuarias
    ├── notifications/                # avisos dentro de la app y contador de no leídos
    ├── for_me/                       # pestaña «Para mí» con accesos a autocuidado y bienestar
    ├── support/                      # pestaña «Red de apoyo» y acceso a la comunidad
    ├── onboarding/                   # carrusel de bienvenida
    ├── home/                         # pantalla de inicio con saludo y accesos rápidos
    └── splash/                       # pantalla de bienvenida
```

### Rutas y navegación

Configuradas en `lib/core/router/app_router.dart` con `GoRouter`. Un
`SessionNotifier` escucha los cambios de sesión de Supabase y el router
redirige: sin sesión solo se ven las rutas públicas; con sesión, entrar a
`/login` lleva al inicio. Las rutas de moderación, gestión de microdescansos y
administración tienen además una guardia por rol: quien no tiene el rol vuelve
al perfil (y aunque llegara, la RLS de Supabase rechazaría la operación).

| Ruta | Acceso | Propósito |
|---|---|---|
| `/splash` | público | Pantalla de bienvenida de la marca |
| `/login` | público | Inicio de sesión (correo o Google) → `/home` |
| `/register` | público | Cuenta nueva (nombre, correo, contraseña, términos) → `/onboarding` |
| `/forgot-password` | público | Envía el enlace para recuperar el acceso |
| `/onboarding` | privado | Carrusel informativo de tres pasos → `/home` |
| `/home` | privado | Inicio con accesos a bienestar, pausas y secciones principales |
| `/for-me` | privado | Pestaña «Para mí»: pausas, microdescansos, actividades guardadas y bienestar |
| `/support` | privado | Pestaña «Red de apoyo»: líneas de atención emocional y red cercana |
| `/wellbeing/checkin` | privado | Check-in de estado de ánimo (1-5 con notas) |
| `/wellbeing/history` | privado | Historial de check-ins previos |
| `/wellbeing/needs` | privado | «No sé qué necesito»: selección de necesidades |
| `/wellbeing/recommendations` | privado | Recomendaciones personalizadas |
| `/activities` | privado | Exploración de microdescansos por categoría |
| `/activities/:id` | privado | Detalle de una actividad |
| `/activities/:id/session` | privado | Realizar actividad con temporizador |
| `/activities/saved` | privado | Actividades favoritas guardadas |
| `/community` | privado | Comunidad de madres: publicaciones filtrables por categoría |
| `/community/new` | privado | Crear una nueva publicación en la comunidad |
| `/community/posts/:id` | privado | Detalle de una publicación, sus comentarios y respuestas |
| `/community/saved` | privado | Publicaciones guardadas |
| `/community/topics` | privado | «Mis temas»: seguir o dejar de seguir categorías |
| `/profile` | privado | Resumen del perfil: nombre, rol, correo, privacidad y cierre de sesión |
| `/profile/edit` | privado | Editar nombre, bio y foto de perfil |
| `/profile/notifications` | privado | Preferencias de recordatorios y notificaciones |
| `/profile/privacy` | privado | Ajustes de privacidad y visibilidad |
| `/profile/privacy/blocked` | privado | Usuarias bloqueadas y desbloquear |
| `/notifications` | privado | Avisos dentro de la app (comentarios, respuestas y reacciones) |
| `/profile/moderation` | moderadora, administradora | Reportes de la comunidad por estado |
| `/profile/moderation/report` | moderadora, administradora | Detalle de un reporte: ocultar, eliminar o cambiar su estado |
| `/profile/manage-activities` | moderadora, administradora | Gestionar microdescansos: publicadas y borradores |
| `/profile/manage-activities/edit` | moderadora, administradora | Crear o editar un microdescanso |
| `/profile/administration` | administradora | Buscar usuarias y asignar o quitar el rol de moderadora |

La barra inferior tiene cuatro pestañas: Inicio, Para mí, Apoyo y Perfil.

### Recorrido para probar el flujo

#### 1. Identidad y acceso (Sprint 1)
1. Abrir la app y pulsar **Crear cuenta**. Escribir nombre, correo, contraseña
   (dos veces) y aceptar los términos.
2. Pasar el carrusel de bienvenida (o **Omitir**). Se llega al **Inicio**; en
   la pestaña **Perfil** está el resumen con el nombre escrito y el rol
   «Usuaria».
3. En **Perfil**, pulsar **Cerrar sesión**; se vuelve al inicio de sesión.
4. Iniciar sesión con la misma cuenta (o con **Google**): se llega de nuevo al
   Inicio.
5. En el inicio de sesión, **¿Olvidaste tu contraseña?** abre la pantalla de
   recuperación.

#### 2. Bienestar, microdescansos y perfil (Sprint 2)
1. **Check-in de ánimo e historial:** Desde **Inicio** o **Para mí**, entrar al
   check-in de estado de ánimo (`/wellbeing/checkin`), elegir un puntaje de 1 a
   5 con una nota opcional (o pulsar **Ahora no** para omitir) y consultar los
   registros anteriores en **Mis registros** (`/wellbeing/history`).
2. **Necesidades y recomendaciones:** Entrar a **«No sé qué necesito»**
   (`/wellbeing/needs`), seleccionar una o más opciones y recibir sugerencias
   personalizadas (`/wellbeing/recommendations`) que enlazan al microdescanso o
   a la sección sugerida.
3. **Catálogo, detalle y sesión de microdescansos:** En **Microdescansos**
   (`/activities`), filtrar por categoría, abrir el detalle de una actividad
   (`/activities/:id`) para leer sus pasos y enlace externo, y pulsar
   **Comenzar** para iniciar la sesión con temporizador
   (`/activities/:id/session`), finalizándola o saliendo sin mensajes de culpa.
4. **Actividades guardadas:** Marcar o desmarcar actividades desde la tarjeta o
   el detalle y consultar la lista personal en **Actividades guardadas**
   (`/activities/saved`).
5. **Edición de perfil y preferencias:** En **Perfil** (`/profile`), abrir
   **Editar perfil** (`/profile/edit`) para actualizar nombre, biografía y foto
   de perfil, y configurar **Notificaciones** (`/profile/notifications`) y
   **Privacidad** (`/profile/privacy`).
6. **Comunidad: consultar publicaciones:** Desde **Inicio** (tarjeta
   **Comunidad**) o desde **Apoyo**, entrar a `/community`. Se ven las
   publicaciones más recientes; los chips de arriba filtran por categoría
   («Todas», Lactancia, Emociones…), al deslizar hacia abajo se actualiza y al
   llegar al final se cargan más. Tocar una publicación abre su detalle con los
   comentarios (`/community/posts/:id`).
7. **Comunidad: crear una publicación:** En la comunidad, pulsar **Escribir**
   (`/community/new`), elegir el tipo (Experiencia, Pregunta o Mensaje), una o
   más categorías, la visibilidad y escribir el texto (máximo 2000
   caracteres). Al pulsar **Publicar** se vuelve a la comunidad y la
   publicación aparece de primera. Sin texto o sin categoría, la app explica qué
   falta y no publica.

#### 3. Comunidad: participar (Sprint 3)
1. **Comentar y responder:** En el detalle de una publicación
   (`/community/posts/:id`), escribir en el cuadro de abajo y enviar. El
   comentario aparece al instante. **Responder** en un comentario deja la
   respuesta agrupada bajo él (un solo nivel: responder a una respuesta cuelga
   del comentario original). Si el envío falla, el texto se queda escrito para
   reintentar. Máximo 1000 caracteres.
2. **Reaccionar:** En el feed y en el detalle, las tres reacciones son **Te
   apoyo**, **Gracias** y **Me pasa igual**. Tocar una la deja puesta; tocarla
   de nuevo la quita; elegir otra reemplaza la anterior sin mover el total. Si
   el servidor la rechaza, el contador vuelve atrás con un aviso.
3. **Guardar publicaciones:** El marcador de cada publicación la guarda o la
   quita de guardadas. El icono de guardadas de la barra de **Comunidad** abre
   `/community/saved`, con solo las propias; quitar una la saca de la lista al
   instante.
4. **Seguir temas:** El icono de ajustes de la barra de **Comunidad** abre
   `/community/topics`, donde se siguen o se dejan de seguir las categorías.
   Después, el chip **Mis temas** del feed muestra solo las publicaciones de
   esos temas; sin ningún tema seguido, el chip lleva a elegirlos.
5. **Compartir:** El icono de compartir de una publicación ofrece **Copiar
   enlace** o **Compartir por WhatsApp**, y queda registrado en `post_shares`
   con su canal. Se comparte el enlace, no el texto: quien lo reciba necesita
   Doulapp y una sesión para leerlo.

6. **Imágenes en una publicación:** En **Escribir**, **Agregar imagen** adjunta
   hasta varias fotos con vista previa; si una subida falla se puede
   reintentar. El feed y el detalle muestran la galería.
7. **Notificaciones:** La campana de **Inicio** y de **Comunidad** muestra el
   número de avisos sin leer y abre `/notifications`. Llega un aviso cuando
   alguien comenta, responde o reacciona a lo tuyo (nunca por lo propio, y
   nada si en **Notificaciones** se desactivaron los avisos). **Marcar todas**
   las deja leídas.

#### 4. Moderación, administración y gestión de contenido (Sprint 3)
1. **Reportar:** En el menú **⋮** de una publicación o un comentario ajeno,
   **Reportar** abre una hoja para elegir el motivo y, si se quiere, agregar
   detalles. Al enviar aparece «Gracias por avisarnos».
2. **Bloquear:** En el mismo menú, **Bloquear** deja de mostrar sus
   publicaciones y comentarios. La lista y el **Desbloquear** están en
   **Perfil → Privacidad → Usuarias bloqueadas**.
3. **Panel de moderación** (moderadora o administradora): **Perfil →
   Moderación** lista los reportes por estado (pendientes, en revisión,
   resueltos, descartados). Al abrir uno se ve el contenido y el motivo; desde
   ahí se puede **Ocultar** o **Eliminar** el contenido (pide confirmación) o
   **Marcar en revisión / como resuelto / Descartar reporte**. Lo oculto deja
   de verse para las usuarias al instante.
4. **Gestionar microdescansos** (moderadora o administradora): **Perfil →
   Gestionar microdescansos** lista todas las actividades con su estado
   (**Publicada** o **Borrador**). **Nueva actividad** abre el formulario
   (título, descripción, categoría, modalidad, duración, pasos y enlace
   opcional) y el interruptor **Publicada** decide si las usuarias la ven. Cada
   tarjeta tiene **Editar** y **Publicar/Despublicar**: al despublicar, la
   actividad sale del catálogo de las usuarias. Si falta el título, la
   descripción, la categoría o la duración no es mayor a 0, la app dice qué
   falta y no guarda.
5. **Administración** (solo administradora): **Perfil → Administración**
   muestra el equipo de moderación y permite **Buscar usuaria por nombre**,
   **Hacer moderadora** o **Quitar rol** (con confirmación). Una
   administradora no puede quitarse a sí misma el rol.

Para que la comunidad tenga contenido desde el primer momento, ejecutar
`0004_community_moderation.sql` y luego `seed_demo_community.sql` (ver
[Configuración de Supabase](#configuración-de-supabase)).

### Cuentas de demostración

Las cuentas se crean desde la app con **Crear cuenta** (no hay cuentas
precargadas en el código). Para la demo se usan estas, todas con la misma
contraseña de prueba:

| Rol | Correo | Contraseña |
|---|---|---|
| Usuaria | `usuaria@doulapp.test` | `Doulapp2026*` |
| Moderadora | `moderadora@doulapp.test` | `Doulapp2026*` |
| Administradora | `admin@doulapp.test` | `Doulapp2026*` |

La contraseña debe tener al menos 8 caracteres. Son cuentas de prueba del
proyecto académico: no reutilizar esa contraseña en ninguna cuenta real.
Después de crearlas, ejecutar `seed_demo_roles.sql` para darles su rol.

### Roles

Hay tres roles: **usuaria**, **moderadora** y **administradora**. Toda cuenta
nueva nace como usuaria (lo asigna el trigger `handle_new_user`). Para probar
los otros dos:

1. Crear desde la app las cuentas `moderadora@doulapp.test` y
   `admin@doulapp.test`.
2. Ejecutar [`supabase/seed_demo_roles.sql`](supabase/seed_demo_roles.sql) en el
   **SQL Editor**; asigna el rol correspondiente y termina con una consulta de
   verificación.

El rol aparece como una etiqueta en el resumen del perfil.

### Recorrido por rol (para el video)

| Cuenta | Cómo se obtiene | Qué tiene además de lo de una usuaria |
|---|---|---|
| `usuaria@doulapp.test` (o cualquier correo) | Registro normal desde la app | — (bienestar, microdescansos, comunidad, reportar, bloquear, notificaciones) |
| `moderadora@doulapp.test` | Registro + `seed_demo_roles.sql` | **Perfil → Moderación** y **Perfil → Gestionar microdescansos** |
| `admin@doulapp.test` | Registro + `seed_demo_roles.sql` | Todo lo de moderadora y **Perfil → Administración** |

Recorrido de punta a punta usado en la demo: registro → onboarding → perfil →
check-in → «No sé qué necesito» → microdescanso completo → publicar →
comentar → reaccionar → reportar (usuaria) → ocultar el contenido reportado y
publicar un microdescanso nuevo (moderadora) → hacer moderadora a otra cuenta
(administradora). Para probar sin revisar el correo, desactivar «Confirm
email» en Supabase.

## Seguridad y permisos por rol (S3-T2)

Los permisos se aplican en dos capas: la app oculta lo que un rol no puede
usar (guardias de ruta y entradas del perfil) y **Supabase lo hace cumplir con
RLS**, que es la capa que cuenta: aunque alguien llamara a la API directamente
con su sesión, la base rechazaría la operación.

**Matriz probada** con las tres cuentas reales en
[`supabase/tests/rls_matrix.sql`](supabase/tests/rls_matrix.sql) (54
comprobaciones, todas en verde después de 0011):

| Rol | Puede | No puede |
|---|---|---|
| Sin sesión | — | Leer ninguna tabla ni vista (`permission denied`) |
| Usuaria | Leer y editar lo suyo; publicar, comentar, reaccionar, reportar, bloquear | Ver Moderación ni Administración; ver contenido oculto o borradores; editar o borrar lo ajeno; leer check-ins, sesiones, guardados, preferencias, bloqueos o notificaciones de otra cuenta; cambiar su `account_status`; asignarse roles; crear microdescansos |
| Moderadora | Todo lo de usuaria; ver reportes; ocultar o eliminar contenido; crear, editar y publicar microdescansos | Reescribir el texto ajeno; ver o asignar roles (Administración) |
| Administradora | Todo lo de moderadora; ver y asignar roles | Quitarse a sí misma el rol de administradora |

**Hallazgos y correcciones** (migración 0011): sin sesión se podía leer el
catálogo `roles`, y una usuaria podía cambiar columnas de su propio perfil que
no le corresponden (`account_status`, `deleted_at`). Ahora `anon` no tiene
privilegios sobre `public`, todas las políticas son `to authenticated`, y
`profiles`, `user_preferences` y `notifications` solo dejan editar sus columnas
de usuaria. La matriz se ejecutó contra un Postgres 17 local con las 11
migraciones: con 0001–0010 fallaban exactamente esas 2 filas; con 0011 pasan
las 54.

**Otras revisiones:** todas las tablas de `public` tienen RLS activado; las
funciones `security definer` fijan `search_path` y no son ejecutables por
`anon` (0007, 0010); ninguna clave secreta (*service role*) está en el
repositorio ni en su historial, y `.env.example` solo lleva los nombres de las
variables; los mensajes de error que ve la usuaria salen siempre de un
`Failure` con texto fijo en español, nunca del mensaje técnico del servidor.
Conviene revisar también **Advisors → Security** en el panel de Supabase tras
aplicar 0011.

## Decisiones de arquitectura

- **Clean Architecture por feature + BLoC.** Cada feature tiene `data`,
  `domain` y `presentation`; el dominio no conoce Supabase ni Flutter, y los
  BLoC solo hablan con casos de uso. Esto permitió que cuatro personas
  trabajaran en paralelo con contratos fijos y probar todo con mocks.
- **Supabase como backend y RLS como fuente de verdad de los permisos.** La
  app no confía en sí misma: los casos de uso de moderación, administración y
  gestión de microdescansos comprueban el rol (`ResolveModerator`,
  `ResolveAdministrator`) para dar un mensaje claro, pero la protección real es
  la política de la tabla.
- **Triggers para lo que no debe depender del cliente:** crear el perfil al
  registrarse, impedir que una autora cambie el estado de lo moderado, impedir
  que una administradora se quite el rol y generar las notificaciones.
- **Moderación sin borrar datos:** ocultar y eliminar cambian `status`
  (`hidden`, `removed`), así un reporte resuelto conserva su contexto.
- **Microdescansos con borrador:** `is_published` separa lo que ven las
  usuarias de lo que prepara el equipo; las consultas de la usuaria filtran
  por publicado además de la RLS.
- **GoRouter con guardias por sesión y por rol**, `get_it` para la inyección y
  `Either<Failure, T>` (dartz) para que ningún error llegue crudo a la UI.

Cada feature se divide en `data/` (datasources, models, repositories),
`domain/` (entities, repositories, usecases) y `presentation/` (bloc, pages,
widgets).

**Regla de dependencias:** `presentation → domain ← data`.
`domain` no importa `supabase_flutter` ni `flutter`: solo entidades, interfaces
de repositorio y casos de uso. `data` es el único lugar donde aparece Supabase.
`presentation` llega al dominio a través de los casos de uso, nunca a un
DataSource.

**Errores:**

```
DataSource lanza Exception → Repository devuelve Left(Failure) → BLoC emite
estado de error → la UI muestra el mensaje
```

El mensaje en español vive en el `Failure`: explica qué pasó y qué hacer, sin
tecnicismos y sin disculpas. La presentación nunca ve una excepción cruda.

### Convenciones

Código, identificadores y nombres de archivo en inglés; textos de interfaz en
español. Tablas y columnas en `snake_case`, clases Dart en `PascalCase`.

| Elemento | Convención | Ejemplo |
|---|---|---|
| Archivo | `snake_case.dart` | `auth_remote_datasource.dart` |
| Entidad | `PascalCase`, singular | `Profile` |
| Modelo | entidad + `Model` | `ProfileModel` |
| Interfaz de repositorio | entidad + `Repository` | `AuthRepository` |
| Implementación | interfaz + `Impl` | `AuthRepositoryImpl` |
| DataSource | entidad + `RemoteDataSource` | `AuthRemoteDataSource` |
| Caso de uso | verbo en infinitivo | `SignInWithEmail` |
| BLoC | contexto + `Bloc` | `LoginBloc` |

### Contratos compartidos

Estas interfaces se definen primero y no se cambian sin avisar al equipo, para
que los cuatro puedan trabajar en paralelo:

- `features/auth/domain/entities/auth_user.dart` — `AuthUser`
- `features/profile/domain/entities/profile.dart` — `Profile`
- `features/auth/domain/repositories/auth_repository.dart` — `AuthRepository`
- `features/profile/domain/repositories/profile_repository.dart` — `ProfileRepository`

## Pruebas

```bash
flutter analyze
flutter test
```

`flutter analyze` queda sin avisos y `flutter test` corre 1035 pruebas: casos
de uso, repositorios, datasources, BLoC, páginas y guardias de ruta.
[`test/layout/phone_layout_test.dart`](test/layout/phone_layout_test.dart)
pinta cada pantalla (incluidas Comunidad, Moderación, Administración y
Gestionar microdescansos) en un teléfono de 390 × 844 y falla si algo se
desborda.

Los permisos de la base se prueban aparte con
[`supabase/tests/rls_matrix.sql`](supabase/tests/rls_matrix.sql) en el SQL
Editor (ver [Seguridad y permisos por rol](#seguridad-y-permisos-por-rol-s3-t2)).

## Retrospectiva del proyecto

**Qué se logró.** El MVP cubre los tres sprints: identidad y roles (Sprint 1);
bienestar, necesidades, microdescansos y perfil (Sprint 2); y comunidad
completa, moderación, bloqueo, administración de roles, notificaciones,
imágenes, inicio con Google, renovación visual y gestión de microdescansos
desde la app (Sprint 3). Todas las historias Must y Should están terminadas, y
también las Could del Sprint 3 (temas y compartir, imágenes, notificaciones y
gestión de microdescansos).

**Qué quedó fuera (Could / fuera del alcance del MVP).** En la app siguen
marcadas como «Próximamente» cuatro entradas que no eran parte del alcance:
«Aprende sobre ti» y «Recursos cerca de ti» en Inicio, y «Mi red de apoyo» y
«Ayuda» en Perfil. Tampoco hay notificaciones *push* (solo dentro de la app)
ni suspensión de cuentas desde la app (`account_status` existe pero solo se
cambia desde el panel).

**Deuda técnica.**
- La matriz de RLS es un script que se corre a mano; lo ideal es llevarla a
  CI con la CLI de Supabase (`supabase db reset` + `supabase test db`).
- No hay pruebas de integración de punta a punta automatizadas contra un
  Supabase real; el recorrido completo se valida a mano con las tres cuentas.
- Las migraciones se aplican en el SQL Editor en orden; falta enlazarlas con
  `supabase db push` para no depender de pasos manuales.
- `schema.sql` documenta el esquema, pero las migraciones son la fuente de
  verdad y hay que mantener ambos alineados.
- `dependency_overrides` de `path_provider_foundation` sigue fijado por las
  rutas del SDK con espacios (ver Notas para el equipo).

## Notas para el equipo

**El perfil ya existe cuando termina el registro.** El nombre que escribe la
usuaria viaja como metadato en el registro y el trigger `handle_new_user` lo
usa al insertar la fila de `profiles` (si falta, usa la parte local del
correo). `profiles` solo tiene políticas de RLS de `select` y `update`, así que
cualquier escritura desde el cliente debe ser un `update` sobre la fila
existente, no un `insert`. El caso de uso `CreateProfile` se conserva en el
dominio, pero el flujo actual ya no lo invoca.

**`user_preferences` se crea sola.** El mismo trigger la inserta con los valores
por defecto (`community`, notificaciones activas, `es`).

**Ruta del SDK con espacios.** `pubspec.yaml` fija
`path_provider_foundation: 2.4.1` mediante `dependency_overrides`. Las versiones
más nuevas arrastran `objective_c`, cuyo hook de *native assets* falla si la
ruta del SDK de Flutter contiene espacios (por ejemplo
`C:\Users\Nombre Apellido\flutter`). Si tu SDK está en una ruta sin espacios,
puedes quitar ese bloque.
