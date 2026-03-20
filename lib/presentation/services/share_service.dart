import 'dart:io'; // Para File
import 'dart:convert'; // Para jsonEncode
import 'package:path_provider/path_provider.dart'; // Para getTemporaryDirectory
import 'package:share_plus/share_plus.dart'; // Para Share.shareXFiles
import 'package:xml/xml.dart' as xml; // Para construir KML
import 'package:archive/archive_io.dart'; // Para crear KMZ (ZIP)
import 'package:flutter/foundation.dart'; // Para debugPrint
import 'package:csv/csv.dart'; // Para generar CSV

import 'package:app_gis_campo/domain/entities/point.dart';
import 'package:app_gis_campo/domain/entities/polygon.dart';

class ShareService {
  // Método para compartir un solo punto en un formato específico
  Future<void> sharePoint(Point point, {required String format}) async {
    debugPrint('ShareService: Intentando compartir punto con ID: ${point.id} en formato $format');
    try {
      final geoJsonFeature = point.toGeoJsonFeature();
      final kmlPlacemark = point.toKmlPlacemark();

      await _shareGeometry(
        'point_${point.id ?? DateTime.now().millisecondsSinceEpoch}',
        geoJsonFeature,
        kmlPlacemark,
        format: format,
        csvRow: point.toCsvRow(),
        csvHeader: Point.csvHeader(),
      );
      debugPrint('ShareService: Punto compartido exitosamente.');
    } catch (e, stackTrace) {
      debugPrint('ShareService: Error al compartir punto: $e\n$stackTrace');
    }
  }

  // Método para compartir un solo polígono en un formato específico
  Future<void> sharePolygon(Polygon polygon, {required String format}) async {
    debugPrint('ShareService: Intentando compartir polígono con ID: ${polygon.id} en formato $format');
    try {
      final geoJsonFeature = polygon.toGeoJsonFeature();
      final kmlPlacemark = polygon.toKmlPlacemark();

      await _shareGeometry(
        'polygon_${polygon.id ?? DateTime.now().millisecondsSinceEpoch}',
        geoJsonFeature,
        kmlPlacemark,
        format: format,
        csvRow: polygon.toCsvRow(),
        csvHeader: Polygon.csvHeader(),
      );
      debugPrint('ShareService: Polígono compartido exitosamente.');
    } catch (e, stackTrace) {
      debugPrint('ShareService: Error al compartir polígono: $e\n$stackTrace');
    }
  }

  // Método privado para manejar la creación de archivos y el proceso de compartir
  Future<void> _shareGeometry(
    String baseFileName,
    Map<String, dynamic> geoJsonFeature,
    xml.XmlElement kmlPlacemark, {
    required String format,
    List<dynamic>? csvRow,
    List<String>? csvHeader,
  }) async {
    final tempDir = await getTemporaryDirectory();
    final List<XFile> filesToShare = [];

    if (format == 'geojson') {
      // Crear archivo GeoJSON
      final geoJsonFile = File('${tempDir.path}/$baseFileName.geojson');
      await geoJsonFile.writeAsString(jsonEncode(geoJsonFeature));
      filesToShare.add(XFile(geoJsonFile.path));
      debugPrint('ShareService: Archivo GeoJSON creado: ${geoJsonFile.path}');
    } else if (format == 'kmz') {
      // Crear archivo KML
      final kmlBuilder = xml.XmlBuilder();
      kmlBuilder.processing('xml', 'version="1.0" encoding="UTF-8"');
      kmlBuilder.element('kml', attributes: {'xmlns': 'http://www.opengis.net/kml/2.2'}, nest: () {
        kmlBuilder.element('Document', nest: () {
          kmlBuilder.xml(kmlPlacemark.toString());
        });
      });
      final kmlDocument = kmlBuilder.buildDocument();
      final kmlFile = File('${tempDir.path}/$baseFileName.kml');
      await kmlFile.writeAsString(kmlDocument.toXmlString(pretty: true));
      debugPrint('ShareService: Archivo KML creado: ${kmlFile.path}');

      // Crear archivo KMZ (comprimir KML en un ZIP)
      final kmzFile = File('${tempDir.path}/$baseFileName.kmz');
      final encoder = ZipFileEncoder();
      encoder.create(kmzFile.path);
      encoder.addFile(File(kmlFile.path), 'doc.kml'); // KML debe estar como 'doc.kml' dentro del KMZ
      encoder.close();
      filesToShare.add(XFile(kmzFile.path));
      debugPrint('ShareService: Archivo KMZ creado: ${kmzFile.path}');
    } else if (format == 'csv' && csvRow != null && csvHeader != null) {
      // Crear archivo CSV
      final List<List<dynamic>> csvData = [csvHeader, csvRow];
      String csvString = const ListToCsvConverter().convert(csvData);

      final csvFile = File('${tempDir.path}/$baseFileName.csv');
      await csvFile.writeAsString(csvString);
      filesToShare.add(XFile(csvFile.path));
      debugPrint('ShareService: Archivo CSV creado: ${csvFile.path}');
    }

    // Compartir los archivos
    if (filesToShare.isNotEmpty) {
      await Share.shareXFiles(
        filesToShare,
        text: 'Geometría GIS de Campo',
      );
    } else {
      debugPrint('ShareService: No hay archivos para compartir.');
    }
  }
}