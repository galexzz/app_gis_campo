// lib/presentation/bloc/kml_loader_bloc.dart

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';

import 'package:app_gis_campo/domain/usecases/load_kml_file_usecase.dart';
import 'package:app_gis_campo/domain/entities/kml_layer.dart';

// --- Eventos del KmlLoaderBloc ---
abstract class KmlLoaderEvent extends Equatable {
  const KmlLoaderEvent();

  @override
  List<Object> get props => [];
}

class LoadKmlFile extends KmlLoaderEvent {
  const LoadKmlFile();
}

// NUEVO: Evento para cargar un KML directamente desde una ruta (usado para share intents)
class LoadKmlFromPath extends KmlLoaderEvent {
  final String filePath;
  const LoadKmlFromPath(this.filePath);

  @override
  List<Object> get props => [filePath];
}

class RemoveKmlLayer extends KmlLoaderEvent {
  final String layerId;
  const RemoveKmlLayer(this.layerId);

  @override
  List<Object> get props => [layerId];
}


// --- Estados del KmlLoaderBloc ---
abstract class KmlLoaderState extends Equatable {
  const KmlLoaderState();

  @override
  List<Object> get props => [];
}

class KmlLoaderInitial extends KmlLoaderState {
  final List<KmlLayer> loadedLayers;
  const KmlLoaderInitial({this.loadedLayers = const []});

  @override
  List<Object> get props => [loadedLayers];
}

class KmlLoaderLoading extends KmlLoaderState {
  final String message;
  final List<KmlLayer> loadedLayers;
  const KmlLoaderLoading(this.message, {this.loadedLayers = const []});

  @override
  List<Object> get props => [message, loadedLayers];
}

class KmlLoaderSuccess extends KmlLoaderState {
  final KmlLayer newLayer;
  final List<KmlLayer> loadedLayers;
  const KmlLoaderSuccess(this.newLayer, this.loadedLayers);

  @override
  List<Object> get props => [newLayer, loadedLayers];
}

class KmlLoaderError extends KmlLoaderState {
  final String message;
  final List<KmlLayer> loadedLayers;
  const KmlLoaderError(this.message, {this.loadedLayers = const []});

  @override
  List<Object> get props => [message, loadedLayers];
}

// --- KmlLoaderBloc ---
class KmlLoaderBloc extends Bloc<KmlLoaderEvent, KmlLoaderState> {
  final LoadKmlFileUseCase loadKmlFileUseCase;

  KmlLoaderBloc({required this.loadKmlFileUseCase}) : super(const KmlLoaderInitial()) {
    on<LoadKmlFile>(_onLoadKmlFile);
    on<LoadKmlFromPath>(_onLoadKmlFromPath);
    on<RemoveKmlLayer>(_onRemoveKmlLayer);
  }

  Future<void> _onLoadKmlFile(LoadKmlFile event, Emitter<KmlLoaderState> emit) async {
    final currentLayers = _getCurrentLayers();

    emit(KmlLoaderLoading('Abriendo selector de archivos...', loadedLayers: currentLayers));
    try {
      final KmlLayer? newKmlLayer = await loadKmlFileUseCase(); 
      
      // Si es null, el usuario cancel\u00f3 la selecci\u00f3n. Volvemos al estado inicial con las capas actuales.
      if (newKmlLayer == null) {
        emit(KmlLoaderInitial(loadedLayers: currentLayers));
        return;
      }

      final updatedLayers = _addLayerToList(currentLayers, newKmlLayer);
      emit(KmlLoaderSuccess(newKmlLayer, updatedLayers));
    } catch (e, stackTrace) {
      final errorMessage = 'Error al cargar el archivo KMZ: $e';
      emit(KmlLoaderError(errorMessage, loadedLayers: currentLayers));
      debugPrint('KmlLoaderBloc: $errorMessage\n$stackTrace');
    }
  }

  Future<void> _onLoadKmlFromPath(LoadKmlFromPath event, Emitter<KmlLoaderState> emit) async {
    final currentLayers = _getCurrentLayers();

    emit(KmlLoaderLoading('Procesando archivo compartido...', loadedLayers: currentLayers));
    try {
      final KmlLayer newKmlLayer = await LoadKmlFileUseCase.processFileFromPath(
        event.filePath, 
        loadKmlFileUseCase.kmlParserService,
      );

      final updatedLayers = _addLayerToList(currentLayers, newKmlLayer);
      emit(KmlLoaderSuccess(newKmlLayer, updatedLayers));
    } catch (e, stackTrace) {
      final errorMessage = 'Error al procesar archivo compartido: $e';
      emit(KmlLoaderError(errorMessage, loadedLayers: currentLayers));
      debugPrint('KmlLoaderBloc: $errorMessage\n$stackTrace');
    }
  }

  void _onRemoveKmlLayer(RemoveKmlLayer event, Emitter<KmlLoaderState> emit) {
    final currentLayers = _getCurrentLayers();
    final updatedLayers = currentLayers.where((layer) => layer.id != event.layerId).toList();
    emit(KmlLoaderInitial(loadedLayers: updatedLayers));
  }

  List<KmlLayer> _getCurrentLayers() {
    if (state is KmlLoaderInitial) return (state as KmlLoaderInitial).loadedLayers;
    if (state is KmlLoaderLoading) return (state as KmlLoaderLoading).loadedLayers;
    if (state is KmlLoaderSuccess) return (state as KmlLoaderSuccess).loadedLayers;
    if (state is KmlLoaderError) return (state as KmlLoaderError).loadedLayers;
    return [];
  }

  List<KmlLayer> _addLayerToList(List<KmlLayer> currentLayers, KmlLayer newLayer) {
    final updatedLayers = List<KmlLayer>.from(currentLayers);
    if (!updatedLayers.any((layer) => layer.id == newLayer.id)) {
      updatedLayers.add(newLayer);
    } else {
      debugPrint('KmlLoaderBloc: La capa KMZ "${newLayer.fileName}" ya est\u00e1 cargada.');
    }
    return updatedLayers;
  }
}