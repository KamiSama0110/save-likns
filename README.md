# Save Links

**Save Links** es una app Android hecha con Flutter para guardar, organizar y reencontrar enlaces de redes sociales en un solo lugar. Funciona de forma **100% local**, sin cuentas, sin backend y sin servicios externos obligatorios.

![Flutter](https://img.shields.io/badge/Flutter-3.x-02569B?logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-%5E3.13.3-0175C2?logo=dart&logoColor=white)
![Platform](https://img.shields.io/badge/Plataforma-Android-3DDC84?logo=android&logoColor=white)
![State](https://img.shields.io/badge/Estado-Riverpod-0553B1)
![Database](https://img.shields.io/badge/Base%20de%20datos-Drift%20%2F%20SQLite-4A90A4)
![Version](https://img.shields.io/badge/Versi%C3%B3n-1.0.0%2B1-111111)
![Local First](https://img.shields.io/badge/Local--first-S%C3%AD-FFD93D)

> Interfaz con estilo **neo-brutalista**, personalizable y pensada para guardar enlaces rápido desde el menú Compartir de Android.

---

## Tabla de contenidos

- [Características](#características)
- [Stack técnico](#stack-técnico)
- [Arquitectura](#arquitectura)
- [Estructura del proyecto](#estructura-del-proyecto)
- [Requisitos](#requisitos)
- [Inicio rápido](#inicio-rápido)
- [Pruebas y análisis](#pruebas-y-análisis)
- [Generar APK de release](#generar-apk-de-release)
- [Formato de backup](#formato-de-backup)
- [Privacidad](#privacidad)
- [Documentación](#documentación)
- [Estado del proyecto](#estado-del-proyecto)
- [Licencia](#licencia)

## Características

- **Guardado rápido**
  - Pega un enlace manualmente desde la app.
  - Guarda enlaces compartidos desde otras apps mediante `ACTION_SEND` (`text/plain`) en Android.
  - Detecta automáticamente la URL dentro de texto compartido.
  - Evita duplicados mediante normalización de URL.

- **Detección de red social**
  - Identifica enlaces de Instagram, TikTok, YouTube, X/Twitter, Facebook, Reddit, Threads, LinkedIn, Pinterest, Telegram y otros dominios.
  - Asigna etiqueta visual y color por red.

- **Metadatos automáticos**
  - Obtiene título, descripción, imagen y autor usando Open Graph / metadatos HTML.
  - Se ejecuta en segundo plano para no bloquear el guardado.
  - Incluye estado de metadatos (`pending`, `done`, `failed`) y opción de reintento.

- **Organización**
  - Colecciones/carpetas personalizables.
  - Etiquetas por enlace.
  - Favoritos y archivado.
  - Notas por enlace.

- **Búsqueda y filtrado**
  - Búsqueda por título, descripción, autor, nota, URL y etiquetas.
  - Filtros combinables por red, carpeta, etiquetas, favoritos y archivados.
  - Orden configurable (más recientes, más antiguos, título, red).

- **Personalización visual (neo-brutalista)**
  - Modo claro/oscuro/sistema.
  - Color de acento.
  - Grosor de borde, sombra y radio.
  - Fuente configurable.
  - Vista por defecto (lista/cuadrícula) y orden por defecto.

- **Respaldo local**
  - Exportación e importación en JSON.
  - La importación omite enlaces ya existentes por URL normalizada y reporta cuántos se añadieron/omitieron.

## Stack técnico

| Área | Tecnología |
|---|---|
| Framework | Flutter |
| Lenguaje | Dart (`^3.13.3`) |
| Estado | `flutter_riverpod` |
| Navegación | `go_router` |
| Base de datos local | `drift` + `sqlite3_flutter_libs` |
| Preferencias locales | `shared_preferences` |
| Share intent (Android) | `receive_sharing_intent` |
| Metadatos web | `http` + `html` |
| Utilidades | `url_launcher`, `share_plus`, `file_picker`, `cached_network_image`, `intl` |

## Arquitectura

El proyecto sigue una separación por capas/capacidades para mantener la lógica de negocio fuera de la UI:

- **`core/`**: utilidades, router, tema y widgets reutilizables (sistema visual brutalista).
- **`data/`**: base de datos Drift, repositorios, servicio de metadatos y backup JSON.
- **`features/`**: pantallas y flujos de la app (inicio, guardado rápido, detalle, colecciones, búsqueda, ajustes).
- **`app.dart` / `main.dart`**: composición de la app, inicialización y configuración de tema/rutas.

Principios aplicados:

- UI reactiva basada en `Stream`/providers.
- Persistencia local con SQLite (Drift).
- Operaciones de red no bloqueantes y con manejo defensivo de errores.
- Código en inglés; textos de interfaz en español.

## Estructura del proyecto

```text
lib/
  app.dart
  main.dart
  core/
    router.dart
    share/                  # Recepción de enlaces compartidos desde Android
    theme/                  # Tema y tokens neo-brutalistas
    utils/                  # Normalización/detección de URL y redes
    widgets/                # Componentes UI reutilizables
  data/
    backup/                 # Exportación/importación JSON
    database/               # Tablas y base de datos Drift
    metadata/               # Obtención y parseo de metadatos
    repositories/           # Acceso a datos por dominio
  features/
    folders/                # Colecciones
    home/                   # Pantalla principal
    link_detail/            # Detalle/edición de enlace
    quick_save/             # Hoja de guardado rápido
    search/                 # Búsqueda y filtros
    settings/               # Ajustes y personalización
    shell/                  # Navegación principal
```

## Requisitos

- [Flutter SDK](https://docs.flutter.dev/get-started/install) (canal estable)
- Dart SDK compatible con `^3.13.3` (incluido con Flutter)
- Android SDK / emulador o dispositivo Android

## Inicio rápido

1. **Clonar el repositorio**

   ```bash
   git clone https://github.com/KamiSama0110/save-likns.git
   cd save-likns
   ```

2. **Instalar dependencias**

   ```bash
   flutter pub get
   ```

3. **Generar código de Drift (si haces cambios en la base de datos)**

   ```bash
   dart run build_runner build --delete-conflicting-outputs
   ```

4. **Ejecutar la app**

   ```bash
   flutter run
   ```

## Pruebas y análisis

Ejecuta las comprobaciones locales antes de subir cambios:

```bash
flutter analyze
flutter test
```

## Generar APK de release

1. Crea un keystore (guárdalo **fuera del repositorio**):

   ```bash
   keytool -genkey -v -keystore ~/save-links-release.jks -keyalg RSA -keysize 2048 -validity 10000 -alias save-links
   ```

2. Crea `android/key.properties` (este archivo no debe versionarse):

   ```properties
   storePassword=TU_PASSWORD
   keyPassword=TU_PASSWORD
   keyAlias=save-links
   storeFile=/ruta/absoluta/a/save-links-release.jks
   ```

3. Compila los APK con el script del proyecto:

   ```bash
   ./tool/build_release.sh
   ```

Los APK quedan en la carpeta `dist/` con el nombre de la app, la versión y la arquitectura:

```text
dist/SaveLinks-<versión>-arm64-v8a.apk
dist/SaveLinks-<versión>-armeabi-v7a.apk
dist/SaveLinks-<versión>-x86_64.apk
```

Casi todos los teléfonos actuales usan `arm64-v8a`. Para generar un único APK que sirva en cualquier arquitectura (más pesado) usa `./tool/build_release.sh universal`, que crea `dist/SaveLinks-<versión>-universal.apk`.

La versión sale de `pubspec.yaml`. Si prefieres compilar a mano, `flutter build apk --release --split-per-abi` deja los archivos en `build/app/outputs/flutter-apk/` con el nombre estándar de Flutter (`app-<arquitectura>-release.apk`).

## Formato de backup

El backup se exporta como JSON (versión `1`) con las siguientes secciones:

- `version`
- `exportedAt`
- `folders`
- `tags`
- `links`

Comportamiento de importación:

- Valida la versión del archivo.
- Crea carpetas/etiquetas faltantes.
- Omite enlaces cuya `normalizedUrl` ya exista.
- Devuelve un resumen del tipo: `X añadidos, Y omitidos`.

## Privacidad

- Los datos se guardan localmente en el dispositivo (SQLite/Drift).
- No hay registro de usuarios ni sincronización en la nube.
- La app solo usa internet para intentar obtener metadatos cuando se guarda un enlace o se solicita un reintento.

## Documentación

- [Guía de implementación paso a paso](./Save%20Links%20%E2%80%94%20Gu%C3%ADa%20de%20implementaci%C3%B3n%20paso%20a%20paso.md): especificación funcional y técnica usada como base del proyecto.

## Estado del proyecto

El proyecto implementa un MVP funcional para Android enfocado en guardado local, organización y personalización visual. Las mejoras futuras deben priorizar estabilidad, experiencia de uso y mantenimiento sin romper el enfoque local-first.

## Licencia

Actualmente este repositorio no incluye un archivo de licencia.  
Si planeas publicar o distribuir el proyecto, agrega una licencia (por ejemplo, MIT, Apache-2.0 o GPL-3.0) y actualiza esta sección.
