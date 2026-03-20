# Requisitos Técnicos - App GIS Campo ⚙️

Este documento detalla los requisitos necesarios para el desarrollo, compilación y ejecución del proyecto.

## 🛠️ Entorno de Desarrollo

- **Flutter SDK**: `^3.6.1` (según `pubspec.yaml`).
- **Dart SDK**: Compatible con la versión de Flutter mencionada.
- **Sistema Operativo**: Windows, macOS o Linux (soporte multiplataforma de Flutter).

## 📦 Dependencias Clave

El proyecto utiliza las siguientes librerías principales:

| Librería | Propósito |
| :--- | :--- |
| `flutter_map` | Motor de renderizado de mapas. |
| `sqflite` | Base de datos local SQLite. |
| `geolocator` | Obtención de ubicación GPS. |
| `flutter_bloc` | Gestión de estado de la aplicación. |
| `geojson_vi` | Manipulación de datos GeoJSON. |
| `share_plus` | Funcionalidad para compartir archivos/datos. |
| `csv` | Generación y lectura de archivos CSV. |

## 📱 Requisitos del Dispositivo (Android/iOS)

- **Android**:
  - SDK Mínimo: 21 (Android 5.0 Lollipop).
  - Permisos: GPS (Ubicación precisa), Almacenamiento (Lectura/Escritura si se requiere fuera del sandbox).
- **iOS**:
  - Versión mínima soportada por Flutter.
  - Permisos: `NSLocationWhenInUseUsageDescription` en `Info.plist`.

## 🌐 Requisitos Web

- Navegador moderno con soporte para WebGL (para el renderizado de mapas).
- `sqflite_common_ffi_web` configurado (incluido en las dependencias).

---
*Nota: Asegúrate de ejecutar `flutter pub get` después de clonar el repositorio para instalar todas las dependencias listadas en `pubspec.yaml`.*
