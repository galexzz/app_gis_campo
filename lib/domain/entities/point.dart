import 'package:equatable/equatable.dart';
import 'package:latlong2/latlong.dart';
// Necesario para jsonEncode/jsonDecode si se usa en algún campo complejo
import 'package:flutter/foundation.dart'; // Para debugPrint
import 'package:xml/xml.dart' as xml; // Importa el paquete xml

// --- Enum y Extensiones (Actualizados) ---
enum PointType {
  casaHabitacion, // Cambiado de 'casa'
  pilaDeAgua,     // Nuevo
  pozoDeAgua,     // Nuevo
  represa,        // Nuevo
  corral,
  otro          // Mantenido
}

extension PointTypeExtension on PointType {
  String get displayName {
    switch (this) {
      case PointType.casaHabitacion:
        return 'Casa Habitación';
      case PointType.pilaDeAgua:
        return 'Pila de Agua';
      case PointType.pozoDeAgua:
        return 'Pozo de Agua';
      case PointType.represa:
        return 'Represa';
      case PointType.corral:
        return 'Corral';
      case PointType.otro:
        return 'Otro';
    }
  }

  // Método para obtener el enum desde un String (útil para prellenar)
  static PointType fromDisplayName(String displayName) {
    return PointType.values.firstWhere(
      (type) => type.displayName == displayName,
      orElse: () => PointType.otro, // Valor por defecto si no se encuentra
    );
  }
}

class Point extends Equatable {
  final int? id;
  final DateTime date;
  final LatLng coordinates;
  final String pointType;
  final String? observations;
  final String? refPointName;
  final double? refCoordX;
  final double? refCoordY;
  final double? refDistance;
  final int? yearsOfConstruction; // Nuevo campo
  final String? otherTypeDescription; // Nuevo campo para "Otros"
  final double? utmX; // Nuevo campo para coordenadas UTM del punto
  final double? utmY; // Nuevo campo para coordenadas UTM del punto
  final String? folioReferencia; // NUEVO CAMPO
  final String? supervisaNombre; // NUEVO CAMPO

  const Point({
    this.id,
    required this.date,
    required this.coordinates,
    required this.pointType,
    this.observations,
    this.refPointName,
    this.refCoordX,
    this.refCoordY,
    this.refDistance,
    this.yearsOfConstruction,
    this.otherTypeDescription,
    this.utmX,
    this.utmY,
    this.folioReferencia,
    this.supervisaNombre,
  });

  @override
  List<Object?> get props => [
        id,
        date,
        coordinates,
        pointType,
        observations,
        refPointName,
        refCoordX,
        refCoordY,
        refDistance,
        yearsOfConstruction,
        otherTypeDescription,
        utmX,
        utmY,
        folioReferencia,
        supervisaNombre,
      ];

  // Método para convertir un objeto Point a un Map para la base de datos
  Map<String, dynamic> toMap() {
    debugPrint('Point.toMap: Convirtiendo Point a Map...');
    return {
      'id': id,
      'date': date.toIso8601String(),
      'latitude': coordinates.latitude,
      'longitude': coordinates.longitude,
      'type': pointType,
      'observations': observations,
      'ref_point_name': refPointName,
      'ref_coord_x': refCoordX,
      'ref_coord_y': refCoordY,
      'ref_distance': refDistance,
      'years_of_construction': yearsOfConstruction, // Nuevo
      'other_type_description': otherTypeDescription, // Nuevo
      'utm_x': utmX, // Nuevo
      'utm_y': utmY, // Nuevo
      'folio_referencia': folioReferencia,
      'supervisa_nombre': supervisaNombre,
    };
  }

  // Método para crear un objeto Point desde un Map de la base de datos
  factory Point.fromMap(Map<String, dynamic> map) {
    debugPrint('Point.fromMap: Convirtiendo Map a Point...');
    return Point(
      id: map['id'] as int?,
      date: DateTime.parse(map['date'] as String),
      coordinates: LatLng(map['latitude'] as double, map['longitude'] as double),
      pointType: map['type'] as String,
      observations: map['observations'] as String?,
      refPointName: map['ref_point_name'] as String?,
      refCoordX: map['ref_coord_x'] as double?,
      refCoordY: map['ref_coord_y'] as double?,
      refDistance: map['ref_distance'] as double?,
      yearsOfConstruction: map['years_of_construction'] as int?, // Nuevo
      otherTypeDescription: map['other_type_description'] as String?, // Nuevo
      utmX: map['utm_x'] as double?, // Nuevo
      utmY: map['utm_y'] as double?, // Nuevo
      folioReferencia: map['folio_referencia'] as String?,
      supervisaNombre: map['supervisa_nombre'] as String?,
    );
  }

  // Método copyWith para facilitar la creación de nuevas instancias con cambios
  Point copyWith({
    int? id,
    DateTime? date,
    LatLng? coordinates,
    String? pointType,
    String? observations,
    String? refPointName,
    double? refCoordX,
    double? refCoordY,
    double? refDistance,
    int? yearsOfConstruction,
    String? otherTypeDescription,
    double? utmX,
    double? utmY,
    String? folioReferencia,
    String? supervisaNombre,
  }) {
    debugPrint('Point.copyWith: Creando nueva instancia de Point con ID: $id...');
    return Point(
      id: id ?? this.id,
      date: date ?? this.date,
      coordinates: coordinates ?? this.coordinates,
      pointType: pointType ?? this.pointType,
      observations: observations ?? this.observations,
      refPointName: refPointName ?? this.refPointName,
      refCoordX: refCoordX ?? this.refCoordX,
      refCoordY: refCoordY ?? this.refCoordY,
      refDistance: refDistance ?? this.refDistance,
      yearsOfConstruction: yearsOfConstruction ?? this.yearsOfConstruction,
      otherTypeDescription: otherTypeDescription ?? this.otherTypeDescription,
      utmX: utmX ?? this.utmX,
      utmY: utmY ?? this.utmY,
      folioReferencia: folioReferencia ?? this.folioReferencia,
      supervisaNombre: supervisaNombre ?? this.supervisaNombre,
    );
  }

  // --- MÉTODOS PARA GEOJSON Y KML ---

  // Convierte el punto a una Feature de GeoJSON
  Map<String, dynamic> toGeoJsonFeature() {
    return {
      "type": "Feature",
      "geometry": {
        "type": "Point",
        "coordinates": [coordinates.longitude, coordinates.latitude]
      },
      "properties": {
        "id": id,
        "date": date.toIso8601String(),
        "pointType": pointType,
        "observations": observations,
        "refPointName": refPointName,
        "refCoordX": refCoordX,
        "refCoordY": refCoordY,
        "refDistance": refDistance,
        "yearsOfConstruction": yearsOfConstruction, // Nuevo
        "otherTypeDescription": otherTypeDescription, // Nuevo
        "utmX": utmX, // Nuevo
        "utmY": utmY, // Nuevo
        "folioReferencia": folioReferencia,
        "supervisaNombre": supervisaNombre,
      }
    };
  }

  // Convierte el punto a un Placemark de KML
  xml.XmlElement toKmlPlacemark() {
    final builder = xml.XmlBuilder();
    builder.element('Placemark', nest: () {
      builder.element('name', nest: pointType);
      builder.element('description', nest: '''
        <![CDATA[
          <p><b>Tipo de Punto:</b> $pointType</p>
          <p><b>Fecha:</b> ${date.toLocal().toString().split(' ')[0]}</p>
          ${observations != null && observations!.isNotEmpty ? '<p><b>Observaciones:</b> $observations</p>' : ''}
          ${yearsOfConstruction != null ? '<p><b>Años de Construcción:</b> $yearsOfConstruction</p>' : ''}
          ${otherTypeDescription != null && otherTypeDescription!.isNotEmpty ? '<p><b>Descripción (Otro):</b> $otherTypeDescription</p>' : ''}
          <p><b>Coordenadas (Lat/Lon):</b> ${coordinates.latitude}, ${coordinates.longitude}</p>
          ${utmX != null && utmY != null ? '<p><b>Coordenadas (UTM):</b> E ${utmX!.toStringAsFixed(2)} N ${utmY!.toStringAsFixed(2)}</p>' : ''}
          ${refPointName != null && refPointName!.isNotEmpty ? '<p><b>Punto de Referencia Cercano:</b> $refPointName</p>' : ''}
          ${refCoordX != null ? '<p><b>Coord X Ref. Cercana:</b> ${refCoordX!.toStringAsFixed(2)}</p>' : ''}
          ${refCoordY != null ? '<p><b>Coord Y Ref. Cercana:</b> ${refCoordY!.toStringAsFixed(2)}</p>' : ''}
          ${refDistance != null ? '<p><b>Distancia Ref. Cercana:</b> ${refDistance!.toStringAsFixed(2)} m</p>' : ''}
          ${folioReferencia != null && folioReferencia!.isNotEmpty ? '<p><b>Folio Referencia:</b> $folioReferencia</p>' : ''}
          ${supervisaNombre != null && supervisaNombre!.isNotEmpty ? '<p><b>Supervisa Nombre:</b> $supervisaNombre</p>' : ''}
        ]]>
      ''');
      builder.element('Point', nest: () {
      builder.element('coordinates', nest: '${coordinates.longitude},${coordinates.latitude},0'); // Longitud, Latitud, Altitud (0 para 2D)
      });
    });
    return builder.buildDocument().rootElement;
  }

  // --- MÉTODOS PARA CSV ---

  static List<String> csvHeader() {
    return [
      'ID',
      'Fecha',
      'Tipo de Punto',
      'Latitud',
      'Longitud',
      'UTM X (E)',
      'UTM Y (N)',
      'Folio Referencia',
      'Nombre Supervisa',
      'Años Construcción',
      'Observaciones',
      'Descripción Otros',
      'Punto Ref. Cercano',
      'Coord X Ref',
      'Coord Y Ref',
      'Distancia Ref (m)',
    ];
  }

  List<dynamic> toCsvRow() {
    return [
      id ?? '',
      date.toIso8601String().split('T')[0],
      pointType,
      coordinates.latitude,
      coordinates.longitude,
      utmX ?? '',
      utmY ?? '',
      folioReferencia ?? '',
      supervisaNombre ?? '',
      yearsOfConstruction ?? '',
      observations ?? '',
      otherTypeDescription ?? '',
      refPointName ?? '',
      refCoordX ?? '',
      refCoordY ?? '',
      refDistance ?? '',
    ];
  }
}