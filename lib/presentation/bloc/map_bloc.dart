import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';

import 'package:app_gis_campo/domain/entities/point.dart';
import 'package:app_gis_campo/domain/entities/polygon.dart';
import 'package:app_gis_campo/domain/usecases/get_all_geometries_usecase.dart';

// --- Eventos del MapBloc ---
abstract class MapEvent extends Equatable {
  const MapEvent();

  @override
  List<Object> get props => [];
}

// Modificado para aceptar mapas de visibilidad
class LoadGeometries extends MapEvent {
  final Map<int, bool>? visiblePoints;
  final Map<int, bool>? visiblePolygons;

  const LoadGeometries({this.visiblePoints, this.visiblePolygons});

  @override
  List<Object> get props => [visiblePoints ?? {}, visiblePolygons ?? {}];
}

// --- Estados del MapBloc ---
abstract class MapState extends Equatable {
  const MapState();

  @override
  List<Object> get props => [];
}

class MapLoading extends MapState {}

// Modificado para contener directamente las geometrías ya filtradas
class MapLoaded extends MapState {
  final List<Point> points;
  final List<Polygon> polygons;

  const MapLoaded({required this.points, required this.polygons});

  @override
  List<Object> get props => [points, polygons];
}

class MapError extends MapState {
  final String message;
  const MapError(this.message);

  @override
  List<Object> get props => [message];
}

// --- MapBloc ---
class MapBloc extends Bloc<MapEvent, MapState> {
  final GetAllGeometriesUseCase getAllGeometriesUseCase;

  MapBloc({required this.getAllGeometriesUseCase}) : super(MapLoading()) {
    on<LoadGeometries>(_onLoadGeometries);
  }

  Future<void> _onLoadGeometries(
      LoadGeometries event, Emitter<MapState> emit) async {
    emit(MapLoading());
    try {
      final result = await getAllGeometriesUseCase();
      final allPoints = result['points'] as List<Point>;
      final allPolygons = result['polygons'] as List<Polygon>;

      // Aplicar el filtrado basado en los mapas de visibilidad pasados en el evento
      final filteredPoints = allPoints.where((p) => event.visiblePoints?[p.id!] ?? true).toList();
      final filteredPolygons = allPolygons.where((p) => event.visiblePolygons?[p.id!] ?? true).toList();

      emit(MapLoaded(points: filteredPoints, polygons: filteredPolygons));
      debugPrint('MapBloc: Geometrías cargadas y filtradas exitosamente. Puntos visibles: ${filteredPoints.length}, Polígonos visibles: ${filteredPolygons.length}');
    } catch (e, stackTrace) {
      emit(MapError('Error al cargar geometrías: $e'));
      debugPrint('MapBloc: Error al cargar geometrías: $e\n$stackTrace');
    }
  }
}