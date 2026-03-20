import 'package:app_gis_campo/data/datasources/local_database_helper.dart';
import 'package:app_gis_campo/domain/entities/point.dart';
import 'package:app_gis_campo/domain/entities/polygon.dart';
import 'package:app_gis_campo/domain/repositories/geometry_repository.dart';
import 'package:flutter/material.dart'; // Para debugPrint
import 'package:latlong2/latlong.dart'; // Importa LatLng
import 'package:geodesy/geodesy.dart' as geo_lib; // Importa la librería geodesy con un alias


class GeometryRepositoryImpl implements GeometryRepository {
  final LocalDatabaseHelper localDatabaseHelper;

  GeometryRepositoryImpl(this.localDatabaseHelper);

  @override
  Future<Point> savePoint(Point point) async {
    debugPrint('GeometryRepositoryImpl: Llamando a createPoint en DB...');
    return await localDatabaseHelper.createPoint(point);
  }

  @override
  Future<Polygon> savePolygon(Polygon polygon) async {
    debugPrint('GeometryRepositoryImpl: Llamando a createPolygon en DB...');
    return await localDatabaseHelper.createPolygon(polygon);
  }

  @override
  Future<List<Point>> getAllPoints() async {
    debugPrint('GeometryRepositoryImpl: Intentando obtener todos los puntos de la DB...');
    try {
      final points = await localDatabaseHelper.getPoints();
      debugPrint('GeometryRepositoryImpl: Puntos obtenidos de la DB: ${points.length}');
      return points;
    } catch (e, stackTrace) {
      debugPrint('GeometryRepositoryImpl: Error al obtener puntos: $e\n$stackTrace');
      rethrow;
    }
  }

  @override
  Future<List<Polygon>> getAllPolygons() async {
    debugPrint('GeometryRepositoryImpl: Intentando obtener todos los polígonos de la DB...');
    try {
      final polygons = await localDatabaseHelper.getPolygons();
      debugPrint('GeometryRepositoryImpl: Polígonos obtenidos de la DB: ${polygons.length}');
      return polygons;
    } catch (e, stackTrace) {
      debugPrint('GeometryRepositoryImpl: Error al obtener polígonos: $e\n$stackTrace');
      rethrow;
    }
  }

  @override
  Future<Point> updatePoint(Point point) async {
    debugPrint('GeometryRepositoryImpl: Llamando a updatePoint en DB...');
    try {
      return await localDatabaseHelper.updatePoint(point);
    } catch (e, stackTrace) {
      debugPrint('GeometryRepositoryImpl: Error al actualizar punto: $e\n$stackTrace');
      rethrow;
    }
  }

  @override
  Future<Polygon> updatePolygon(Polygon polygon) async {
    debugPrint('GeometryRepositoryImpl: Llamando a updatePolygon en DB...');
    try {
      return await localDatabaseHelper.updatePolygon(polygon);
    } catch (e, stackTrace) {
      debugPrint('GeometryRepositoryImpl: Error al actualizar polígono: $e\n$stackTrace');
      rethrow;
    }
  }

  @override
  Future<Point?> getNearestPoint(LatLng currentPoint) async {
    debugPrint('GeometryRepositoryImpl: Calculando punto más cercano a $currentPoint...');
    final allPoints = await localDatabaseHelper.getPoints();
    if (allPoints.isEmpty) {
      debugPrint('GeometryRepositoryImpl: No hay puntos en la DB para calcular proximidad.');
      return null;
    }

    final geo_lib.Geodesy geodesy = geo_lib.Geodesy();
    Point? nearestPoint;
    double minDistance = double.infinity;

    for (final point in allPoints) {
      // Asegurarse de no comparar el punto consigo mismo si ya existe en la DB
      // Esto es relevante si esta función se llama al editar un punto existente.
      // Por ahora, asumimos que currentPoint no tiene ID y es un nuevo punto.
      // Si currentPoint tuviera un ID, habría que añadir una condición:
      // if (point.id == currentPoint.id) continue;

      final distance = geodesy.distanceBetweenTwoGeoPoints(
        geo_lib.LatLng(currentPoint.latitude, currentPoint.longitude),
        geo_lib.LatLng(point.coordinates.latitude, point.coordinates.longitude),
      );

      if (distance < minDistance) {
        minDistance = distance.toDouble();
        nearestPoint = point.copyWith(refDistance: distance.toDouble()); // Añade la distancia al objeto Point
      }
    }
    debugPrint('GeometryRepositoryImpl: Punto más cercano encontrado: ${nearestPoint?.pointType} a ${minDistance.toStringAsFixed(2)} metros.');
    return nearestPoint;
  }

  @override
  Future<void> deletePoint(int id) async {
    debugPrint('GeometryRepositoryImpl: Llamando a deletePoint en DB...');
    try {
      await localDatabaseHelper.deletePoint(id);
    } catch (e, stackTrace) {
      debugPrint('GeometryRepositoryImpl: Error al eliminar punto: $e\n$stackTrace');
      rethrow;
    }
  }

  @override
  Future<void> deletePolygon(int id) async {
    debugPrint('GeometryRepositoryImpl: Llamando a deletePolygon en DB...');
    try {
      await localDatabaseHelper.deletePolygon(id);
    } catch (e, stackTrace) {
      debugPrint('GeometryRepositoryImpl: Error al eliminar polígono: $e\n$stackTrace');
      rethrow;
    }
  }
}