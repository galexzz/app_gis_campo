import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:app_gis_campo/domain/entities/polygon.dart';
import 'package:app_gis_campo/domain/usecases/add_polygon_usecase.dart';
import 'package:app_gis_campo/domain/usecases/update_polygon_usecase.dart'; // Importa el nuevo caso de uso

// --- Eventos del PolygonFormBloc ---
abstract class PolygonFormEvent extends Equatable {
  const PolygonFormEvent();

  @override
  List<Object> get props => [];
}

class SavePolygon extends PolygonFormEvent {
  final Polygon polygon;
  const SavePolygon(this.polygon);

  @override
  List<Object> get props => [polygon];
}

// Nuevo evento para actualizar un polígono
class UpdatePolygon extends PolygonFormEvent {
  final Polygon polygon;
  const UpdatePolygon(this.polygon);

  @override
  List<Object> get props => [polygon];
}

// --- Estados del PolygonFormBloc ---
abstract class PolygonFormState extends Equatable {
  const PolygonFormState();

  @override
  List<Object> get props => [];
}

class PolygonFormInitial extends PolygonFormState {}
class PolygonFormSaving extends PolygonFormState {}
class PolygonFormSuccess extends PolygonFormState {}
class PolygonFormError extends PolygonFormState {
  final String message;
  const PolygonFormError(this.message);

  @override
  List<Object> get props => [message];
}

// --- PolygonFormBloc ---
class PolygonFormBloc extends Bloc<PolygonFormEvent, PolygonFormState> {
  final AddPolygonUseCase addPolygonUseCase;
  final UpdatePolygonUseCase updatePolygonUseCase; // Inyecta el caso de uso de actualización

  PolygonFormBloc({
    required this.addPolygonUseCase,
    required this.updatePolygonUseCase, // Requiere el caso de uso de actualización
  }) : super(PolygonFormInitial()) {
    on<SavePolygon>(_onSavePolygon);
    on<UpdatePolygon>(_onUpdatePolygon); // Manejador para el nuevo evento
  }

  Future<void> _onSavePolygon(SavePolygon event, Emitter<PolygonFormState> emit) async {
    emit(PolygonFormSaving());
    try {
      await addPolygonUseCase(event.polygon);
      emit(PolygonFormSuccess());
    } catch (e) {
      emit(PolygonFormError(e.toString()));
    }
  }

  // Nuevo manejador para el evento UpdatePolygon
  Future<void> _onUpdatePolygon(UpdatePolygon event, Emitter<PolygonFormState> emit) async {
    emit(PolygonFormSaving()); // Reutilizamos el estado de "guardando"
    try {
      await updatePolygonUseCase(event.polygon);
      emit(PolygonFormSuccess()); // Reutilizamos el estado de "éxito"
    } catch (e) {
      emit(PolygonFormError(e.toString())); // Reutilizamos el estado de "error"
    }
  }
}