import 'package:app_gis_campo/domain/entities/point.dart';
import 'package:app_gis_campo/domain/repositories/geometry_repository.dart';
import 'package:latlong2/latlong.dart';
import 'package:flutter/foundation.dart'; // Para debugPrint

class GetNearestPointUseCase {
  final GeometryRepository repository;

  GetNearestPointUseCase(this.repository);

  /// Busca el punto más cercano a las coordenadas dadas en el repositorio.
  /// Retorna el punto más cercano o null si no hay puntos o si ocurre un error.
  Future<Point?> call(LatLng currentCoordinates) async {
    debugPrint('GetNearestPointUseCase: Buscando el punto más cercano a $currentCoordinates...');
    try {
      final allPoints = await repository.getAllPoints();

      if (allPoints.isEmpty) {
        debugPrint('GetNearestPointUseCase: No se encontraron puntos en el repositorio.');
        return null;
      }

      Point? nearestPoint;
      double minDistance = double.infinity;
      final Distance distanceCalculator = const Distance(); // Instancia para calcular distancias

      for (var point in allPoints) {
        final double distance = distanceCalculator.as(
          LengthUnit.Meter,
          currentCoordinates,
          point.coordinates,
        );

        if (distance < minDistance) {
          minDistance = distance;
          nearestPoint = point;
        }
            }
      debugPrint('GetNearestPointUseCase: Punto más cercano encontrado: ${nearestPoint?.pointType} (ID: ${nearestPoint?.id}) a ${minDistance.toStringAsFixed(2)} metros.');
      return nearestPoint;
    } catch (e, stackTrace) {
      debugPrint('GetNearestPointUseCase: Error al buscar el punto más cercano: $e\n$stackTrace');
      return null; // Retorna null en caso de error
    }
  }
}