import 'package:equatable/equatable.dart';
import 'package:latlong2/latlong.dart';
import 'dart:convert'; // Necesario para jsonEncode/jsonDecode
import 'package:flutter/foundation.dart'; // Para debugPrint
import 'package:xml/xml.dart' as xml; // Importa el paquete xml
import 'dart:math' as math;

class Polygon extends Equatable {
  final int? id;
  final DateTime date;
  final List<LatLng> coordinates;
  final String? folio;
  final String? name;
  final String? community;
  final String? predioName;
  final double? hectares; // Ahora puede ser calculado
  final String? type; // Tipo de polígono (e.g., "parcela", "areaProtegida")

  const Polygon({
    this.id,
    required this.date,
    required this.coordinates,
    this.folio,
    this.name,
    this.community,
    this.predioName,
    this.hectares,
    this.type,
  });

  @override
  List<Object?> get props => [
        id,
        date,
        coordinates,
        folio,
        name,
        community,
        predioName,
        hectares,
        type,
      ];

  // Método para convertir un objeto Polygon a un Map para la base de datos
  Map<String, dynamic> toMap() {
    debugPrint('Polygon.toMap: Convirtiendo Polygon a Map...');
    return {
      'id': id,
      'date': date.toIso8601String(),
      // Convierte la lista de LatLng a una cadena JSON para almacenarla
      'coordinates': jsonEncode(coordinates.map((latlng) => {
            'latitude': latlng.latitude,
            'longitude': latlng.longitude,
          }).toList()),
      'folio': folio,
      'name': name,
      'community': community,
      'predio_name': predioName,
      'hectares': hectares,
      'type': type,
    };
  }

  // Método para crear un objeto Polygon desde un Map de la base de datos
  factory Polygon.fromMap(Map<String, dynamic> map) {
    debugPrint('Polygon.fromMap: Convirtiendo Map a Polygon...');
    // Decodifica la cadena JSON de coordenadas de nuevo a List<LatLng>
    List<dynamic> coordList = jsonDecode(map['coordinates'] as String);
    List<LatLng> coords = coordList
        .map((coordMap) => LatLng(coordMap['latitude'] as double, coordMap['longitude'] as double))
        .toList();

    return Polygon(
      id: map['id'] as int?,
      date: DateTime.parse(map['date'] as String),
      coordinates: coords,
      folio: map['folio'] as String?,
      name: map['name'] as String?,
      community: map['community'] as String?,
      predioName: map['predio_name'] as String?,
      hectares: map['hectares'] as double?,
      type: map['type'] as String?,
    );
  }

  // Método copyWith para facilitar la creación de nuevas instancias con cambios
  Polygon copyWith({
    int? id,
    DateTime? date,
    List<LatLng>? coordinates,
    String? folio,
    String? name,
    String? community,
    String? predioName,
    double? hectares,
    String? type,
  }) {
    debugPrint('Polygon.copyWith: Creando nueva instancia de Polygon con ID: $id...');
    return Polygon(
      id: id ?? this.id,
      date: date ?? this.date,
      coordinates: coordinates ?? this.coordinates,
      folio: folio ?? this.folio,
      name: name ?? this.name,
      community: community ?? this.community,
      predioName: predioName ?? this.predioName,
      hectares: hectares ?? this.hectares,
      type: type ?? this.type,
    );
  }

  // --- NUEVO MÉTODO: Calcular área en hectáreas (CORREGIDO) ---
  double calculateAreaInHectares() {
    if (coordinates.length < 3) return 0.0; // Un polígono necesita al menos 3 vértices
    
    // Para calcular el área correctamente, muchos algoritmos geodésicos asumen que el 
    // polígono está cerrado (el último vértice es igual al primero).
    List<LatLng> closedCoords = List.from(coordinates);
    if (closedCoords.first.latitude != closedCoords.last.latitude ||
        closedCoords.first.longitude != closedCoords.last.longitude) {
      closedCoords.add(closedCoords.first);
    }

    double area = 0.0;
    const double radius = 6378137.0; // Radio de la Tierra en metros

    for (int i = 0; i < closedCoords.length - 1; i++) {
        var p1 = closedCoords[i];
        var p2 = closedCoords[i + 1];
        
        area += _deg2rad(p2.longitude - p1.longitude) *
          (2 +
              math.sin(_deg2rad(p1.latitude)) +
              math.sin(_deg2rad(p2.latitude)));
    }

    // El resultado final del área en metros cuadrados
    area = (area * radius * radius / 2.0).abs();
    
    return area / 10000.0; // Convertir metros cuadrados a hectáreas
  }

  // Función ayudante para convertir grados a radianes
  double _deg2rad(double deg) => deg * (math.pi / 180.0);

  // --- MÉTODOS PARA GEOJSON Y KML ---

  // Convierte el polígono a una Feature de GeoJSON
  Map<String, dynamic> toGeoJsonFeature() {
    return {
      "type": "Feature",
      "geometry": {
        "type": "Polygon",
        "coordinates": [
          // GeoJSON requiere un anillo exterior y opcionalmente anillos interiores
          // Para un polígono simple, es un solo anillo de coordenadas
          coordinates.map((latlng) => [latlng.longitude, latlng.latitude]).toList()
        ]
      },
      "properties": {
        "id": id,
        "date": date.toIso8601String(),
        "folio": folio,
        "name": name,
        "community": community,
        "predioName": predioName,
        "hectares": hectares, // Incluye las hectáreas
        "type": type,
      }
    };
  }

  // Convierte el polígono a un Placemark de KML
  xml.XmlElement toKmlPlacemark() {
    final builder = xml.XmlBuilder();
    builder.element('Placemark', nest: () {
      builder.element('name', nest: name ?? 'Polígono sin nombre');
      builder.element('description', nest: '''
        <![CDATA[
          <p><b>Tipo de Polígono:</b> ${type ?? 'N/A'}</p>
          <p><b>Fecha:</b> ${date.toLocal().toString().split(' ')[0]}</p>
          ${folio != null && folio!.isNotEmpty ? '<p><b>Folio:</b> $folio</p>' : ''}
          ${community != null && community!.isNotEmpty ? '<p><b>Comunidad:</b> $community</p>' : ''}
          ${predioName != null && predioName!.isNotEmpty ? '<p><b>Nombre del Predio:</b> $predioName</p>' : ''}
          ${hectares != null ? '<p><b>Hectáreas:</b> ${hectares!.toStringAsFixed(3)}</p>' : ''}
        ]]>
      ''');
      builder.element('Polygon', nest: () {
        builder.element('outerBoundaryIs', nest: () {
          builder.element('LinearRing', nest: () {
            // KML espera coordenadas en formato longitud,latitud,altitud (altitud opcional, 0 para 2D)
            final coordString = coordinates.map((latlng) => '${latlng.longitude},${latlng.latitude},0').join(' ');
            builder.element('coordinates', nest: coordString);
          });
        });
      });
    });
    return builder.buildDocument().rootElement;
  }

  // --- MÉTODOS PARA CSV ---

  static List<String> csvHeader() {
    return [
      'ID',
      'Fecha',
      'Nombre',
      'Tipo',
      'Folio',
      'Comunidad',
      'Nombre Predio',
      'Hectáreas (ha)',
      'Número de Vértices',
      'Coordenadas (JSON)',
    ];
  }

  List<dynamic> toCsvRow() {
    return [
      id ?? '',
      date.toIso8601String().split('T')[0],
      name ?? 'Sin nombre',
      type ?? 'N/A',
      folio ?? '',
      community ?? '',
      predioName ?? '',
      hectares?.toStringAsFixed(3) ?? calculateAreaInHectares().toStringAsFixed(3),
      coordinates.length,
      jsonEncode(coordinates.map((latlng) => {'lat': latlng.latitude, 'lon': latlng.longitude}).toList()),
    ];
  }
}