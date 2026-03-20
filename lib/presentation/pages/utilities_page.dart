import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:app_gis_campo/presentation/providers/coordinate_provider.dart';
import 'package:app_gis_campo/presentation/providers/map_style_provider.dart';
import 'package:app_gis_campo/presentation/providers/theme_provider.dart';

class UtilitiesPage extends StatelessWidget {
  const UtilitiesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Utilidades y Configuración'),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          Card(
            elevation: 2,
            margin: const EdgeInsets.symmetric(vertical: 8.0),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Tema de la Aplicación',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 10),
                  Consumer<ThemeProvider>(
                    builder: (context, provider, child) {
                      return Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Modo Oscuro',
                            style: TextStyle(fontSize: 16),
                          ),
                          Switch(
                            value: provider.themeData == ThemeData.dark(),
                            onChanged: (bool value) {
                              if (value) {
                                provider.setDarkMode();
                              } else {
                                provider.setLightMode();
                              }
                            },
                            activeTrackColor: Colors.lightGreenAccent,
                            activeThumbColor: Colors.green,
                          ),
                        ],
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            elevation: 2,
            margin: const EdgeInsets.symmetric(vertical: 8.0),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Visualización de Coordenadas',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 10),
                  Consumer<CoordinateProvider>(
                    builder: (context, provider, child) {
                      return Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          // CORRECCIÓN: Envuelve el Text en Expanded para evitar overflow
                          Expanded(
                            child: const Text(
                              'Mostrar Coordenadas en UTM',
                              style: TextStyle(fontSize: 16),
                              // softWrap: true, // Generalmente true por defecto para Text
                              // overflow: TextOverflow.ellipsis, // Opcional si el texto es muy largo
                            ),
                          ),
                          Switch(
                            value: provider.format == CoordinateFormat.utm,
                            onChanged: (bool value) {
                              provider.setFormat(value ? CoordinateFormat.utm : CoordinateFormat.latlon);
                            },
                            activeTrackColor: Colors.lightGreenAccent,
                            activeThumbColor: Colors.green,
                          ),
                        ],
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16), // Espacio entre tarjetas

          Card(
            elevation: 2,
            margin: const EdgeInsets.symmetric(vertical: 8.0),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Tipo de Mapa Base',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 10),
                  Consumer<MapStyleProvider>(
                    builder: (context, provider, child) {
                      return DropdownButtonFormField<MapStyle>(
                        initialValue: provider.currentStyle,
                        decoration: const InputDecoration(
                          labelText: 'Seleccionar Mapa Base',
                          border: OutlineInputBorder(),
                          contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        ),
                        items: MapStyle.values.map((mapType) {
                          return DropdownMenuItem(
                            value: mapType,
                            child: Text(mapType == MapStyle.street ? 'OpenStreetMap (Calles)' : 'Satélite (Imágenes Esri)'),
                          );
                        }).toList(),
                        onChanged: (MapStyle? newValue) {
                          if (newValue != null) {
                            provider.setStyle(newValue);
                          }
                        },
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
