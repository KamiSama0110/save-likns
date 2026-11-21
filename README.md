# Save Links

App Android hecha en Flutter para guardar, organizar y volver a encontrar links de redes sociales. Funciona 100% local, sin cuentas ni backend.

## Funciones

- Guardado rápido pegando un link o compartiendo desde otras apps (Android `ACTION_SEND text/plain`).
- Detección de red (Instagram, TikTok, YouTube, X/Twitter, Facebook, Reddit, Pinterest, LinkedIn, Twitch y Otros).
- Metadatos en segundo plano (título, imagen, descripción, autor) con respaldo cuando falla.
- Organización por colecciones y etiquetas, favoritos y archivados.
- Búsqueda con filtros combinables y orden.
- Detalle de link con edición, abrir/copiar/compartir, archivar/eliminar y reintento de metadatos.
- Personalización brutalista persistente (tema, acento, borde, sombra, radio, fuente, vista/orden por defecto).
- Exportar/importar backup JSON sin duplicados por URL normalizada.

## Requisitos

- Flutter SDK estable (Dart ^3.13.3)
- Android SDK / dispositivo o emulador Android

## Ejecutar en desarrollo

```bash
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter run
```

## Pruebas y análisis

```bash
flutter analyze
flutter test
```

## Build release (APK)

1. Crea un keystore (guárdalo fuera del repo):

```bash
keytool -genkey -v -keystore ~/save-links-release.jks -keyalg RSA -keysize 2048 -validity 10000 -alias save-links
```

2. Crea `android/key.properties` (no se versiona):

```properties
storePassword=TU_PASSWORD
keyPassword=TU_PASSWORD
keyAlias=save-links
storeFile=/ruta/absoluta/a/save-links-release.jks
```

3. Compila:

```bash
flutter build apk --release
```

El APK queda en `build/app/outputs/flutter-apk/app-release.apk`.

## Backup JSON

Esquema v1 con `folders`, `tags` y `links`. Al importar se omiten links cuya `normalizedUrl` ya exista y se reporta `X añadidos, Y omitidos`.

## Privacidad

Todos los datos se guardan localmente en SQLite (Drift). Solo se usa internet para obtener metadatos cuando el usuario guarda/reintenta un link.
