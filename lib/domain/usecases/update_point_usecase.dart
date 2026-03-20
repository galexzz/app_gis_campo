import 'package:app_gis_campo/domain/entities/point.dart';
import 'package:app_gis_campo/domain/repositories/geometry_repository.dart';

class UpdatePointUseCase {
  final GeometryRepository repository;

  UpdatePointUseCase(this.repository);

  Future<Point> call(Point point) async {
    return await repository.updatePoint(point);
  }
}
