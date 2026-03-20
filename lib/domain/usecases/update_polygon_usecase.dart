import 'package:app_gis_campo/domain/entities/polygon.dart';
import 'package:app_gis_campo/domain/repositories/geometry_repository.dart';

class UpdatePolygonUseCase {
  final GeometryRepository repository;

  UpdatePolygonUseCase(this.repository);

  Future<Polygon> call(Polygon polygon) async {
    return await repository.updatePolygon(polygon);
  }
}
