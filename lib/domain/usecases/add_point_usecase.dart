import 'package:app_gis_campo/domain/entities/point.dart';
import 'package:app_gis_campo/domain/repositories/geometry_repository.dart';

// Este caso de uso define la acción de "añadir un punto".
// No le importa cómo se guarda el punto, solo que se guarde a través del repositorio.
class AddPointUseCase {
  final GeometryRepository repository;

  AddPointUseCase(this.repository);

  Future<Point> call(Point point) async {
    // Aquí podrías añadir lógica de negocio adicional antes de guardar,
    // por ejemplo, validaciones más complejas o transformaciones.
    return await repository.savePoint(point);
  }
}