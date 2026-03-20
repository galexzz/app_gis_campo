
import 'package:equatable/equatable.dart';
import 'package:app_gis_campo/domain/entities/kml_geometry.dart';

/// Representa una capa KML cargada desde un archivo KMZ.
/// Contiene el nombre del archivo KMZ y la lista de geometrías KML que contiene.
class KmlLayer extends Equatable {
  final String id; // Usaremos el nombre del archivo como ID simple por ahora
  final String fileName;
  final List<KmlGeometry> geometries;

  const KmlLayer({
    required this.id,
    required this.fileName,
    required this.geometries,
  });

  @override
  List<Object> get props => [id, fileName, geometries];

  KmlLayer copyWith({
    String? id,
    String? fileName,
    List<KmlGeometry>? geometries,
  }) {
    return KmlLayer(
      id: id ?? this.id,
      fileName: fileName ?? this.fileName,
      geometries: geometries ?? this.geometries,
    );
  }
}
