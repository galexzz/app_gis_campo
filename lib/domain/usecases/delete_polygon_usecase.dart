import 'package:app_gis_campo/domain/repositories/geometry_repository.dart';

class DeletePolygonUseCase {
  final GeometryRepository repository;

  DeletePolygonUseCase(this.repository);

  Future<void> call(int id) async {
    return await repository.deletePolygon(id);
  }
}
