//import 'package:mi_app_gis_campo/domain/entities/point.dart';
//import 'package:mi_app_gis_campo/domain/entities/polygon.dart';
import 'package:app_gis_campo/domain/entities/point.dart';
import 'package:app_gis_campo/domain/entities/polygon.dart';
import 'package:app_gis_campo/domain/repositories/geometry_repository.dart';
import 'package:flutter/material.dart'; // Para debugPrint


class GetAllGeometriesUseCase {
  final GeometryRepository repository;

  GetAllGeometriesUseCase(this.repository);

    Future<List<Point>> getPoints() async {
    return await repository.getAllPoints();
  }

  Future<List<Polygon>> getPolygons() async {
    return await repository.getAllPolygons();
  }

  Future<Map<String, dynamic>> call() async {
    debugPrint('GetAllGeometriesUseCase: Llamando a getAllPoints...');
    final points = await repository.getAllPoints();
    debugPrint('GetAllGeometriesUseCase: Puntos obtenidos: ${points.length}');

    debugPrint('GetAllGeometriesUseCase: Llamando a getAllPolygons...');
    final polygons = await repository.getAllPolygons();
    debugPrint('GetAllGeometriesUseCase: Polígonos obtenidos: ${polygons.length}');

    debugPrint('GetAllGeometriesUseCase: Construyendo el mapa de resultados...');
    return {
      'points': points,
      'polygons': polygons,
    };
  }
}

