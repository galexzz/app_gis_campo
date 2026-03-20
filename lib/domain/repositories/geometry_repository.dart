import 'package:latlong2/latlong.dart';
import 'package:app_gis_campo/domain/entities/point.dart';
import 'package:app_gis_campo/domain/entities/polygon.dart';

abstract class GeometryRepository {
  Future<Point> savePoint(Point point);
  Future<Polygon> savePolygon(Polygon polygon);

  Future<List<Point>> getAllPoints();
  Future<List<Polygon>> getAllPolygons();

  Future<Point> updatePoint(Point point);
  Future<Polygon> updatePolygon(Polygon polygon);

  // Nuevos métodos para eliminar
  Future<void> deletePoint(int id);
  Future<void> deletePolygon(int id);

  Future<Point?> getNearestPoint(LatLng currentPoint);
}



