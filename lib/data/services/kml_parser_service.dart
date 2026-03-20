import 'package:xml/xml.dart' as xml;
import 'package:latlong2/latlong.dart';
import 'package:flutter/foundation.dart'; // Para debugPrint

import 'package:app_gis_campo/domain/entities/kml_geometry.dart';

class KmlParserService {
  /// Parsea una cadena KML y extrae geometrías (Puntos y Polígonos).
  /// Retorna una lista de KmlGeometry (KmlPoint o KmlPolygon).
  List<KmlGeometry> parseKmlString(String kmlString) {
    final List<KmlGeometry> geometries = [];
    try {
      final document = xml.XmlDocument.parse(kmlString);
      final placemarks = document.findAllElements('Placemark');

      for (final placemark in placemarks) {
        final name = placemark.findElements('name').firstOrNull?.innerText;
        final description = placemark.findElements('description').firstOrNull?.innerText;

        // Intentar parsear como Point
        final pointElement = placemark.findElements('Point').firstOrNull;
        if (pointElement != null) {
          final coordinatesString = pointElement.findElements('coordinates').firstOrNull?.innerText.trim();
          if (coordinatesString != null && coordinatesString.isNotEmpty) {
            final latLng = _parseCoordinates(coordinatesString);
            if (latLng != null) {
              geometries.add(KmlPoint(name: name, description: description, coordinates: latLng));
              debugPrint('KmlParserService: Punto KML parseado: $name en $latLng');
            }
          }
          continue; // Si es un punto, pasamos al siguiente Placemark
        }

        // Intentar parsear como Polygon
        final polygonElement = placemark.findElements('Polygon').firstOrNull;
        if (polygonElement != null) {
          final outerBoundaryIs = polygonElement.findElements('outerBoundaryIs').firstOrNull;
          final linearRing = outerBoundaryIs?.findElements('LinearRing').firstOrNull;
          final coordinatesString = linearRing?.findElements('coordinates').firstOrNull?.innerText.trim();

          if (coordinatesString != null && coordinatesString.isNotEmpty) {
            final List<LatLng> polygonCoords = _parsePolygonCoordinates(coordinatesString);
            if (polygonCoords.isNotEmpty) {
              geometries.add(KmlPolygon(name: name, description: description, coordinates: polygonCoords));
              debugPrint('KmlParserService: Polígono KML parseado: $name con ${polygonCoords.length} vértices');
            }
          }
          continue; // Si es un polígono, pasamos al siguiente Placemark
        }

        // Nota: Si necesitas LineString, puedes añadir una lógica similar aquí.
      }
    } catch (e, stackTrace) {
      debugPrint('KmlParserService: Error al parsear KML: $e\n$stackTrace');
      // Puedes lanzar una excepción o retornar una lista vacía en caso de error
    }
    return geometries;
  }

  /// Parsea una cadena de coordenadas (longitude,latitude,altitude) en un LatLng.
  LatLng? _parseCoordinates(String coordinatesString) {
    final parts = coordinatesString.split(',');
    if (parts.length >= 2) {
      final longitude = double.tryParse(parts[0].trim());
      final latitude = double.tryParse(parts[1].trim());
      if (latitude != null && longitude != null) {
        return LatLng(latitude, longitude);
      }
    }
    return null;
  }

  /// Parsea una cadena de múltiples coordenadas de polígono.
  List<LatLng> _parsePolygonCoordinates(String coordinatesString) {
    final List<LatLng> coords = [];
    final rawCoords = coordinatesString.split(RegExp(r'\s+')).where((s) => s.isNotEmpty); // Divide por espacios en blanco

    for (final rawCoord in rawCoords) {
      final latLng = _parseCoordinates(rawCoord);
      if (latLng != null) {
        coords.add(latLng);
      }
    }
    return coords;
  }
}
