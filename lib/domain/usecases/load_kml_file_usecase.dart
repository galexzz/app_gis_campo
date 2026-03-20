// lib/domain/usecases/load_kml_file_usecase.dart

import 'dart:io'; // Para File
import 'dart:convert'; // Para utf8.decode
import 'package:file_picker/file_picker.dart';
import 'package:archive/archive_io.dart'; // Para ZipDecoder
import 'package:path/path.dart' as p; // Para manipulación de rutas
import 'package:flutter/foundation.dart'; // Para debugPrint

import 'package:app_gis_campo/data/services/kml_parser_service.dart';
import 'package:app_gis_campo/domain/entities/kml_layer.dart';

class LoadKmlFileUseCase {
  final KmlParserService kmlParserService;

  LoadKmlFileUseCase(this.kmlParserService);

  /// Madre del proceso: Abre el selector de archivos y carga el KMZ o KML seleccionado.
  /// Retorna null si el usuario cancela sin seleccionar.
  Future<KmlLayer?> call() async {
    FilePickerResult? result;
    try {
      result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['kmz', 'kml'],
      );
    } catch (e, stackTrace) {
      debugPrint('LoadKmlFileUseCase: Error al seleccionar archivo: $e\n$stackTrace');
      throw Exception('No se pudo abrir el selector de archivos: $e');
    }

    if (result == null || result.files.single.path == null) {
      debugPrint('LoadKmlFileUseCase: Selección de archivo cancelada por el usuario.');
      return null;
    }

    final filePath = result.files.single.path!;
    return processFileFromPath(filePath, kmlParserService);
  }

  /// Procesa un archivo KMZ o KML dado su ruta en disco.
  static Future<KmlLayer> processFileFromPath(
    String filePath,
    KmlParserService kmlParserService,
  ) async {
    final fileName = p.basename(filePath);
    final extension = p.extension(filePath).toLowerCase();
    debugPrint('LoadKmlFileUseCase: Procesando archivo ($extension): $filePath');

    String? kmlContent;

    if (extension == '.kmz') {
      final fileBytes = await File(filePath).readAsBytes();
      final archive = ZipDecoder().decodeBytes(fileBytes);

      for (final file in archive) {
        if (file.isFile && file.name.toLowerCase().endsWith('.kml')) {
          kmlContent = utf8.decode(file.content as List<int>, allowMalformed: true);
          debugPrint('LoadKmlFileUseCase: Archivo KML encontrado dentro del KMZ: ${file.name}');
          break;
        }
      }
      if (kmlContent == null) {
        throw Exception('No se encontró un archivo KML válido dentro del KMZ.');
      }
    } else if (extension == '.kml') {
      kmlContent = await File(filePath).readAsString(encoding: utf8);
    } else {
      throw Exception('Formato de archivo no soportado: $extension. Usa .kml o .kmz');
    }

    final kmlGeometries = kmlParserService.parseKmlString(kmlContent);
    if (kmlGeometries.isEmpty) {
      throw Exception('No se encontraron geometrías válidas (Puntos o Polígonos) en el archivo.');
    }
    
    debugPrint('LoadKmlFileUseCase: Geometrías parseadas: ${kmlGeometries.length}');
    return KmlLayer(id: fileName, fileName: fileName, geometries: kmlGeometries);
  }
}
