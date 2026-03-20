import 'package:app_gis_campo/domain/entities/polygon.dart';
import 'package:app_gis_campo/domain/repositories/geometry_repository.dart';

class AddPolygonUseCase {
  final GeometryRepository repository;

  AddPolygonUseCase(this.repository);

  Future<Polygon> call(Polygon polygon) async {
    return await repository.savePolygon(polygon);
  }
}