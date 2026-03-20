// lib/domain/entities/kml_geometry.dart

import 'package:latlong2/latlong.dart';
import 'package:equatable/equatable.dart';

// Clase base para las geometrías KML
abstract class KmlGeometry extends Equatable {
  final String? name;
  final String? description;

  const KmlGeometry({this.name, this.description});

  @override
  List<Object?> get props => [name, description];
}

// Entidad para un punto KML
class KmlPoint extends KmlGeometry {
  final LatLng coordinates;

  const KmlPoint({
    super.name,
    super.description,
    required this.coordinates,
  });

  @override
  List<Object?> get props => [...super.props, coordinates];
}

// Entidad para un polígono KML
class KmlPolygon extends KmlGeometry {
  final List<LatLng> coordinates; // Lista de vértices del polígono

  const KmlPolygon({
    super.name,
    super.description,
    required this.coordinates,
  });

  @override
  List<Object?> get props => [...super.props, coordinates];
}