# App GIS Campo 🗺️

**App GIS Campo** es una herramienta móvil diseñada para la recolección de datos geográficos en campo de manera eficiente y sencilla. Permite capturar geometrías (puntos y polígonos) con coordenadas GPS precisas, almacenar los datos localmente y exportarlos en formatos compatibles con sistemas de información geográfica (SIG) profesionales.

## ✨ Características Principales

- **📍 Captura de Geometrías**: Registro de puntos y polígonos con alta precisión GPS.
- **🗺️ Mapas Interactivos**: Visualización cartográfica utilizando `flutter_map` (basado en Leaflet).
- **💾 Almacenamiento Local**: Base de datos SQLite integrada para trabajar sin conexión a internet.
- **🔄 Importación/Exportación**:
  - Soporte para archivos **GeoJSON**.
  - Exportación a formato **CSV** para análisis en Excel o QGIS/ArcMap.
- **🔧 Herramientas SIG**: Conversión de coordenadas y utilidades geodésicas.
- **📤 Compartir**: Envío rápido de datos recolectados a través de las aplicaciones del sistema.

## 🚀 Tecnologías Utilizadas

- **Flutter**: Framework de desarrollo multiplataforma.
- **BLoC (Business Logic Component)**: Gestión de estado robusta y predecible.
- **SQLite (`sqflite`)**: Persistencia de datos local confiable.
- **Leaflet / FlutterMap**: Renderizado de mapas y capas cartográficas.
- **Geolocator**: Acceso a servicios de ubicación de alta precisión.

## 🛠️ Requisitos de Configuración

Para comenzar a desarrollar o compilar este proyecto, asegúrate de tener:

- [Flutter SDK](https://docs.flutter.dev/get-started/install) (versión >= 3.6.1).
- Un editor de código como **VS Code** o **Android Studio**.
- Plugins de Dart y Flutter instalados en tu IDE.

## 📦 Instalación

1. Clona el repositorio:
   ```bash
   git clone https://github.com/tu-usuario/app_gis_campo.git
   ```
2. Navega al directorio del proyecto:
   ```bash
   cd app_gis_campo
   ```
3. Instala las dependencias:
   ```bash
   flutter pub get
   ```
4. Ejecuta la aplicación:
   ```bash
   flutter run
   ```

## 📄 Documentación Adicional

- [Requisitos Detallados](REQUIREMENTS.md)
- [Guía de Contribución](CONTRIBUTING.md)

## ⚖️ Licencia

Este proyecto está bajo la licencia [insertar licencia, ej. MIT]. Consulta el archivo `LICENSE` para más detalles.

---
Realizado por Alex.
