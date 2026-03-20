import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart'; // Para debugPrint

import 'package:app_gis_campo/domain/entities/point.dart';
import 'package:app_gis_campo/domain/entities/polygon.dart';
import 'package:app_gis_campo/domain/usecases/get_all_geometries_usecase.dart';
import 'package:app_gis_campo/domain/usecases/delete_point_usecase.dart';
import 'package:app_gis_campo/domain/usecases/delete_polygon_usecase.dart';

// --- Eventos del GeometryListBloc ---
abstract class GeometryListEvent extends Equatable {
  const GeometryListEvent();

  @override
  List<Object> get props => [];
}

class LoadGeometryList extends GeometryListEvent {}

class DeletePointFromList extends GeometryListEvent {
  final int id;
  const DeletePointFromList(this.id);

  @override
  List<Object> get props => [id];
}

class DeletePolygonFromList extends GeometryListEvent {
  final int id;
  const DeletePolygonFromList(this.id);

  @override
  List<Object> get props => [id];
}

// Evento para alternar la visibilidad de un punto
class TogglePointVisibility extends GeometryListEvent {
  final int id;
  const TogglePointVisibility(this.id);

  @override
  List<Object> get props => [id];
}

// Evento para alternar la visibilidad de un polígono
class TogglePolygonVisibility extends GeometryListEvent {
  final int id;
  const TogglePolygonVisibility(this.id);

  @override
  List<Object> get props => [id];
}

// --- Estados del GeometryListBloc ---
abstract class GeometryListState extends Equatable {
  const GeometryListState();

  @override
  List<Object> get props => [];
}

class GeometryListLoading extends GeometryListState {}

class GeometryListLoaded extends GeometryListState {
  final List<Point> points;
  final List<Polygon> polygons;
  // Mapa para almacenar la visibilidad de cada geometría por su ID
  final Map<int, bool> visiblePoints;
  final Map<int, bool> visiblePolygons;

  const GeometryListLoaded({
    required this.points,
    required this.polygons,
    required this.visiblePoints,
    required this.visiblePolygons,
  });

  // Método copyWith para facilitar la creación de nuevos estados
  GeometryListLoaded copyWith({
    List<Point>? points,
    List<Polygon>? polygons,
    Map<int, bool>? visiblePoints,
    Map<int, bool>? visiblePolygons,
  }) {
    return GeometryListLoaded(
      points: points ?? this.points,
      polygons: polygons ?? this.polygons,
      visiblePoints: visiblePoints ?? this.visiblePoints,
      visiblePolygons: visiblePolygons ?? this.visiblePolygons,
    );
  }

  @override
  List<Object> get props => [points, polygons, visiblePoints, visiblePolygons];
}

class GeometryListError extends GeometryListState {
  final String message;
  const GeometryListError(this.message);

  @override
  List<Object> get props => [message];
}

// --- GeometryListBloc ---
class GeometryListBloc extends Bloc<GeometryListEvent, GeometryListState> {
  final GetAllGeometriesUseCase getAllGeometriesUseCase;
  final DeletePointUseCase deletePointUseCase;
  final DeletePolygonUseCase deletePolygonUseCase;

  GeometryListBloc({
    required this.getAllGeometriesUseCase,
    required this.deletePointUseCase,
    required this.deletePolygonUseCase,
  }) : super(GeometryListLoading()) {
    on<LoadGeometryList>(_onLoadGeometryList);
    on<DeletePointFromList>(_onDeletePointFromList);
    on<DeletePolygonFromList>(_onDeletePolygonFromList);
    on<TogglePointVisibility>(_onTogglePointVisibility);
    on<TogglePolygonVisibility>(_onTogglePolygonVisibility);
  }

  Future<void> _onLoadGeometryList(
      LoadGeometryList event, Emitter<GeometryListState> emit) async {
    emit(GeometryListLoading());
    try {
      final result = await getAllGeometriesUseCase();
      final currentPoints = result['points'] as List<Point>;
      final currentPolygons = result['polygons'] as List<Polygon>;

      // Inicializar mapas de visibilidad. Si el estado anterior era cargado,
      // mantener la visibilidad existente, de lo contrario, todo visible por defecto.
      Map<int, bool> newVisiblePoints = {};
      Map<int, bool> newVisiblePolygons = {};

      if (state is GeometryListLoaded) {
        final loadedState = state as GeometryListLoaded;
        for (var p in currentPoints) {
          newVisiblePoints[p.id!] = loadedState.visiblePoints[p.id!] ?? true;
        }
        for (var p in currentPolygons) {
          newVisiblePolygons[p.id!] = loadedState.visiblePolygons[p.id!] ?? true;
        }
      } else {
        for (var p in currentPoints) {
          newVisiblePoints[p.id!] = true;
        }
        for (var p in currentPolygons) {
          newVisiblePolygons[p.id!] = true;
        }
      }

      emit(GeometryListLoaded(
        points: currentPoints,
        polygons: currentPolygons,
        visiblePoints: newVisiblePoints,
        visiblePolygons: newVisiblePolygons,
      ));
      debugPrint('GeometryListBloc: Lista de geometrías cargada. Puntos: ${currentPoints.length}, Polígonos: ${currentPolygons.length}');
    } catch (e, stackTrace) {
      emit(GeometryListError('Error al cargar la lista de geometrías: $e'));
      debugPrint('GeometryListBloc: Error al cargar la lista de geometrías: $e\n$stackTrace');
    }
  }

  Future<void> _onDeletePointFromList(
      DeletePointFromList event, Emitter<GeometryListState> emit) async {
    if (state is GeometryListLoaded) {
      final loadedState = state as GeometryListLoaded;
      try {
        await deletePointUseCase(event.id);
        // Recargar la lista después de la eliminación
        add(LoadGeometryList());
        debugPrint('GeometryListBloc: Punto con ID ${event.id} eliminado.');
      } catch (e, stackTrace) {
        emit(GeometryListError('Error al eliminar punto: $e'));
        debugPrint('GeometryListBloc: Error al eliminar punto: $e\n$stackTrace');
        // Si hay un error, volvemos al estado cargado anterior si es posible
        emit(loadedState);
      }
    }
  }

  Future<void> _onDeletePolygonFromList(
      DeletePolygonFromList event, Emitter<GeometryListState> emit) async {
    if (state is GeometryListLoaded) {
      final loadedState = state as GeometryListLoaded;
      try {
        await deletePolygonUseCase(event.id);
        // Recargar la lista después de la eliminación
        add(LoadGeometryList());
        debugPrint('GeometryListBloc: Polígono con ID ${event.id} eliminado.');
      } catch (e, stackTrace) {
        emit(GeometryListError('Error al eliminar polígono: $e'));
        debugPrint('GeometryListBloc: Error al eliminar polígono: $e\n$stackTrace');
        // Si hay un error, volvemos al estado cargado anterior si es posible
        emit(loadedState);
      }
    }
  }

  void _onTogglePointVisibility(
      TogglePointVisibility event, Emitter<GeometryListState> emit) {
    if (state is GeometryListLoaded) {
      final loadedState = state as GeometryListLoaded;
      final updatedVisiblePoints = Map<int, bool>.from(loadedState.visiblePoints);
      updatedVisiblePoints[event.id] = !(updatedVisiblePoints[event.id] ?? true); // Invierte la visibilidad

      emit(loadedState.copyWith(visiblePoints: updatedVisiblePoints));
      debugPrint('GeometryListBloc: Visibilidad del punto ${event.id} cambiada a ${updatedVisiblePoints[event.id]}');
    }
  }

  void _onTogglePolygonVisibility(
      TogglePolygonVisibility event, Emitter<GeometryListState> emit) {
    if (state is GeometryListLoaded) {
      final loadedState = state as GeometryListLoaded;
      final updatedVisiblePolygons = Map<int, bool>.from(loadedState.visiblePolygons);
      updatedVisiblePolygons[event.id] = !(updatedVisiblePolygons[event.id] ?? true); // Invierte la visibilidad

      emit(loadedState.copyWith(visiblePolygons: updatedVisiblePolygons));
      debugPrint('GeometryListBloc: Visibilidad del polígono ${event.id} cambiada a ${updatedVisiblePolygons[event.id]}');
    }
  }
}
