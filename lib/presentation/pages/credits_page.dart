import 'package:flutter/material.dart';

class CreditsPage extends StatelessWidget {
  const CreditsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Créditos'),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Acerca de la Aplicación',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            Text(
              'Esta aplicación de Sistema de Información Geográfica (GIS) de Campo ha sido desarrollada para facilitar la captura, visualización y gestión de datos geoespaciales en dispositivos móviles.',
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            const SizedBox(height: 20),
            Text(
              'Desarrollo',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            Text(
              'Desarrollado por: ALEJANDRO GARCÍA ZARAGOZA- @galexzz',
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            Text(
              'Versión: 0.1.01',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            Text(
              'Fecha de Relanzamiento: Marzo 2026',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 20),
            Text(
              'Tecnologías Utilizadas',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            Text(
              '- Flutter (Framework de UI)',
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            Text(
              '- Dart (Lenguaje de Programación)',
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            Text(
              '- flutter_map (Para la visualización de mapas)',
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            Text(
              '- OpenStreetMap (Datos de mapa base)', // Añadido
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            Text(
              '- Esri World Imagery (Imágenes satelitales)', // Añadido
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            Text(
              '- sqflite (Para la base de datos local SQLite)',
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            Text(
              '- bloc / flutter_bloc (Para la gestión de estado)',
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            Text(
              '- geodesy (Para cálculos geodésicos como el área de polígonos)',
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            Text(
              '- proj4dart (Para transformaciones de coordenadas UTM)',
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            Text(
              '- geolocator (Para obtener la ubicación GPS)',
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            Text(
              '- share_plus (Para compartir archivos GeoJSON/KMZ)',
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            Text(
              '- xml (Para la generación de archivos KML)',
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            Text(
              '- archive (Para la creación de archivos KMZ)',
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            Text(
              '- path_provider (Para acceder a directorios temporales)',
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            Text(
              '- provider (Para la gestión de estado de visualización de coordenadas)',
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            Text(
              '- flutter_map_dragmarker (Para arrastrar marcadores en el mapa)',
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            const SizedBox(height: 20),
            Text(
              'Inteligencia Artificial', // Nueva sección
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            Text(
              'Partes de codigo de esta aplicación fue asistida por, Gemini, desarrollado por Google., supervisado y planificado por, ALEJANDRO GARCÍA ZARAGOZA- @galexzz',
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            const SizedBox(height: 20),
            Text(
              'Agradecimientos',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            Text(
              'Agradecemos a la comunidad de código abierto y a los desarrolladores de las librerías mencionadas por sus valiosas contribuciones.',
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            const SizedBox(height: 20),
            Center(
              child: Text(
                '© 2025 ALEJANDRO GARCIA ZARAGOZA @galex_zz. Todos los derechos reservados.',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
          ],
        ),
      ),
    );
  }
}