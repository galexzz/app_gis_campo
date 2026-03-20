import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:latlong2/latlong.dart'; // Importa LatLng para el evento
import 'package:app_gis_campo/domain/entities/point.dart';
import 'package:app_gis_campo/domain/usecases/add_point_usecase.dart';
import 'package:app_gis_campo/domain/usecases/update_point_usecase.dart';
import 'package:app_gis_campo/domain/usecases/get_nearest_point_usecase.dart'; // NUEVO: Importa el caso de uso


// --- Eventos del PointFormBloc ---
abstract class PointFormEvent extends Equatable {
  const PointFormEvent();

  @override
  List<Object> get props => [];
}

class SavePoint extends PointFormEvent {
  final Point point;
  const SavePoint(this.point);

  @override
  List<Object> get props => [point];
}

class UpdatePoint extends PointFormEvent {
  final Point point;
  const UpdatePoint(this.point);

  @override
  List<Object> get props => [point];
}

// NUEVO: Evento para calcular el punto más cercano
class CalculateNearestPoint extends PointFormEvent {
  final LatLng currentPointCoordinates;
  const CalculateNearestPoint(this.currentPointCoordinates);

  @override
  List<Object> get props => [currentPointCoordinates];
}


// --- Estados del PointFormBloc ---
abstract class PointFormState extends Equatable {
  const PointFormState();

  @override
  List<Object> get props => [];
}

class PointFormInitial extends PointFormState {}
class PointFormSaving extends PointFormState {}
class PointFormSuccess extends PointFormState {}
class PointFormError extends PointFormState {
  final String message;
  const PointFormError(this.message);

  @override
  List<Object> get props => [message];
}

// NUEVO: Estado para cuando se está calculando la proximidad
class PointFormCalculatingProximity extends PointFormState {
  const PointFormCalculatingProximity();
}

// NUEVO: Estado para cuando se ha calculado la proximidad
class PointFormNearestPointCalculated extends PointFormState {
  final Point? nearestPoint; // El punto más cercano (puede ser null si no hay)
  final String? errorMessage; // Mensaje de error si algo sale mal en el cálculo
  const PointFormNearestPointCalculated({this.nearestPoint, this.errorMessage});

  @override
  List<Object> get props => [nearestPoint ?? Object(), errorMessage ?? ''];
}


// --- PointFormBloc ---
class PointFormBloc extends Bloc<PointFormEvent, PointFormState> {
  final AddPointUseCase addPointUseCase;
  final UpdatePointUseCase updatePointUseCase;
  final GetNearestPointUseCase getNearestPointUseCase; // NUEVO: Inyecta el caso de uso

  PointFormBloc({
    required this.addPointUseCase,
    required this.updatePointUseCase,
    required this.getNearestPointUseCase, // Requiere el caso de uso de proximidad
  }) : super(PointFormInitial()) {
    on<SavePoint>(_onSavePoint);
    on<UpdatePoint>(_onUpdatePoint);
    on<CalculateNearestPoint>(_onCalculateNearestPoint); // NUEVO: Manejador para el evento
  }

  Future<void> _onSavePoint(SavePoint event, Emitter<PointFormState> emit) async {
    emit(PointFormSaving());
    try {
      await addPointUseCase(event.point);
      emit(PointFormSuccess());
    } catch (e) {
      emit(PointFormError(e.toString()));
    }
  }

  Future<void> _onUpdatePoint(UpdatePoint event, Emitter<PointFormState> emit) async {
    emit(PointFormSaving());
    try {
      await updatePointUseCase(event.point);
      emit(PointFormSuccess());
    } catch (e) {
      emit(PointFormError(e.toString()));
    }
  }

  // NUEVO: Lógica para calcular el punto más cercano
  Future<void> _onCalculateNearestPoint(CalculateNearestPoint event, Emitter<PointFormState> emit) async {
    emit(const PointFormCalculatingProximity()); // Emite estado de carga
    try {
      final nearestPoint = await getNearestPointUseCase(event.currentPointCoordinates);
      emit(PointFormNearestPointCalculated(nearestPoint: nearestPoint)); // Emite éxito con el punto
    } catch (e, stackTrace) {
      final errorMessage = 'Error al calcular proximidad: $e';
      emit(PointFormNearestPointCalculated(errorMessage: errorMessage)); // Emite error
      debugPrint('PointFormBloc: $errorMessage\n$stackTrace');
    }
  }
}