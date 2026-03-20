import 'package:app_gis_campo/domain/repositories/geometry_repository.dart';

class DeletePointUseCase {
  final GeometryRepository repository;

  DeletePointUseCase(this.repository);

  Future<void> call(int id) async {
    return await repository.deletePoint(id);
  }
}