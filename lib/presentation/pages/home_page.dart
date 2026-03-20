import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart' as map_lib;
import 'package:latlong2/latlong.dart';
import 'package:geolocator/geolocator.dart';
import 'package:app_gis_campo/domain/entities/point.dart';
import 'package:app_gis_campo/domain/entities/polygon.dart';
import 'package:app_gis_campo/presentation/bloc/map_bloc.dart';
import 'package:app_gis_campo/presentation/pages/credits_page.dart';
import 'package:app_gis_campo/presentation/pages/point_form_page.dart';
// El tile provider ahora viene integrado en flutter_map 7+
import 'package:proj4dart/proj4dart.dart' as proj4;
import 'package:provider/provider.dart';
import 'package:app_gis_campo/presentation/providers/coordinate_provider.dart';
import 'package:app_gis_campo/presentation/providers/map_style_provider.dart';
import 'package:app_gis_campo/presentation/pages/utilities_page.dart';
import 'package:flutter_map_dragmarker/flutter_map_dragmarker.dart';
import 'package:app_gis_campo/presentation/pages/geometry_list_page.dart';
import 'package:app_gis_campo/presentation/bloc/geometry_list_bloc.dart';
import 'package:url_launcher/url_launcher.dart'; // Para abrir enlaces
import 'package:app_gis_campo/presentation/pages/polygon_form_page.dart';

// Importaciones para KML
import 'package:app_gis_campo/presentation/bloc/kml_loader_bloc.dart';
import 'package:app_gis_campo/domain/entities/kml_geometry.dart';
import 'package:app_gis_campo/domain/entities/kml_layer.dart';
import 'package:receive_sharing_intent/receive_sharing_intent.dart';
import 'dart:async'; // Para StreamSubscription

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final map_lib.MapController _mapController = map_lib.MapController();
  LatLng? _currentLocation;
  bool _showAddGeometryOptions = false;

  bool _isAddingPointMode = false;
  LatLng? _tempPointLocation;

  bool _isAddingPolygonMode = false;
  List<LatLng> _tempPolygonPoints = [];

  bool _isEditingPolygonVerticesMode = false;
  Polygon? _selectedPolygonForEditing;

  final proj4.Projection _wgs84 = proj4.Projection.WGS84;
  late proj4.Projection _utmProjection;

  // NUEVO: Lista para almacenar las geometrías KML cargadas
  List<KmlGeometry> _loadedKmlGeometries = [];
  // NUEVO: Lista para mantener las capas KML cargadas (para la lista de gestión)
  List<KmlLayer> _kmlLayers = [];

  // NUEVO: Suscripci\u00f3n para recibir archivos compartidos
  late StreamSubscription _intentMediaStreamSubscription;

  @override
  void initState() {
    super.initState();
    _getCurrentLocation();
    proj4.Projection.add('utm14n',
        '+proj=utm +zone=14 +datum=WGS84 +units=m +no_defs +ellps=WGS84');
    _utmProjection = proj4.Projection.get('utm14n')!;

    // NUEVO: Escuchar archivos compartidos mientras la app est\u00e1 abierta o en segundo plano
    _intentMediaStreamSubscription = ReceiveSharingIntent.instance.getMediaStream().listen(
      (List<SharedMediaFile> value) {
        _handleSharedFiles(value);
      },
      onError: (err) {
        debugPrint('HomePage: Error en stream de archivos compartidos: $err');
      },
    );

    // NUEVO: Revisar si la app se abri\u00f3 mediante un archivo compartido (app cerrada previamente)
    ReceiveSharingIntent.instance.getInitialMedia().then((List<SharedMediaFile> value) {
      if (value.isNotEmpty) {
        _handleSharedFiles(value);
      }
    });
  }

  Future<void> _getCurrentLocation() async {
    bool serviceEnabled;
    LocationPermission permission;

    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content:
                  Text('Los servicios de ubicación están deshabilitados.')),
        );
      }
      return;
    }

    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Permisos de ubicación denegados.')),
          );
        }
        return;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text(
                  'Los permisos de ubicación están permanentemente denegados, no podemos acceder.')),
        );
      }
      return;
    }

    try {
      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );
      if (mounted) {
        setState(() {
          _currentLocation = LatLng(position.latitude, position.longitude);
          _mapController.move(_currentLocation!, 19.0);
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error al obtener la ubicación: $e')),
        );
      }
    }
  }

  @override
  void dispose() {
    _intentMediaStreamSubscription.cancel();
    _mapController.dispose();
    super.dispose();
  }

  void _centerMapOnCurrentLocation() {
    if (_currentLocation != null) {
      _mapController.move(_currentLocation!, 19.0);
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text('Ubicación no disponible para centrar el mapa.')),
        );
        _getCurrentLocation();
      }
    }
  }

  // CORRECCIÓN: Eliminar el BlocProvider local para PointFormBloc
  void _navigateToPointForm(LatLng latLng, {Point? pointToEdit}) {
    Navigator.of(context)
        .push(
      MaterialPageRoute(
        builder: (context) => PointFormPage(
          // Ya no envuelto en BlocProvider aquí
          initialLatLng: latLng,
          pointToEdit: pointToEdit,
        ),
      ),
    )
        .then((_) {
      if (mounted) {
        context.read<GeometryListBloc>().add(LoadGeometryList());
        setState(() {
          _tempPointLocation = null;
        });
      }
    });
  }

  // CORRECCIÓN: Eliminar el BlocProvider local para PolygonFormBloc
  void _navigateToPolygonForm(List<LatLng> currentCoordinates,
      {Polygon? polygonToEdit}) {
    Navigator.of(context)
        .push(
      MaterialPageRoute(
        builder: (context) => PolygonFormPage(
          // Ya no envuelto en BlocProvider aquí
          initialCoordinates: currentCoordinates,
          polygonToEdit: polygonToEdit,
        ),
      ),
    )
        .then((_) {
      if (mounted) {
        context.read<GeometryListBloc>().add(LoadGeometryList());
        _clearPolygonDrawing();
      }
    });
  }

  Future<void> _onAddPointFromGPS() async {
    setState(() {
      _showAddGeometryOptions = false;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Obteniendo ubicación GPS actual...')),
    );

    try {
      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );
      if (mounted) {
        LatLng gpsLocation = LatLng(position.latitude, position.longitude);
        _navigateToPointForm(gpsLocation);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error al obtener la ubicación GPS: $e')),
        );
      }
    }
  }

  // ignore: unused_element
  void _onAddPointFromMapCenter() {
    setState(() {
      _showAddGeometryOptions = false;
    });
    _navigateToPointForm(_mapController.camera.center);
  }

  void _onMapTapForPoint(LatLng latLng) {
    setState(() {
      _tempPointLocation = latLng;
      _isAddingPointMode = false;
    });
    _navigateToPointForm(latLng);
  }

  void _onStartDrawingPolygon() {
    setState(() {
      _showAddGeometryOptions = false;
      _isAddingPolygonMode = true;
      _tempPolygonPoints.clear();
      _isEditingPolygonVerticesMode =
          false; // Asegurarse de salir del modo de edición
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
          content: Text(
              'Toca en el mapa para añadir vértices. Pulsa "Finalizar Polígono" para terminar.')),
    );
  }

  // ignore: unused_element
  Future<void> _onAddPolygonFromGPS() async {
    setState(() {
      _showAddGeometryOptions = false;
      _isAddingPolygonMode = true;
      _tempPolygonPoints.clear();
      _isEditingPolygonVerticesMode =
          false; // Asegurarse de salir del modo de edición
    });
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text(
            'Obteniendo ubicación GPS para el primer vértice del polígono...')));

    try {
      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );
      if (mounted) {
        LatLng gpsLocation = LatLng(position.latitude, position.longitude);
        setState(() {
          _tempPolygonPoints.add(gpsLocation);
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text(
                  'Primer vértice GPS añadido. Toca en el mapa para añadir más o pulsa "Finalizar Polígono".')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text(
                  'Error al obtener la ubicación GPS para el polígono: $e')),
        );
        _clearPolygonDrawing();
      }
    }
  }

  void _onMapTapForPolygon(LatLng latLng) {
    setState(() {
      _tempPolygonPoints.add(latLng);
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
          content:
              Text('Vértice añadido: ${_tempPolygonPoints.length} vértices.')),
    );
  }

  void _onFinishPolygonDrawing() {
    if (_tempPolygonPoints.length < 3) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Un polígono necesita al menos 3 vértices.')),
      );
      return;
    }
    _navigateToPolygonForm(_tempPolygonPoints);
  }

  void _onSavePolygonVertexEdits() {
    if (_tempPolygonPoints.length < 3) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Un polígono necesita al menos 3 vértices.')),
      );
      return;
    }
    _navigateToPolygonForm(_tempPolygonPoints,
        polygonToEdit: _selectedPolygonForEditing);
  }

  void _onCancelPolygonVertexEdits() {
    setState(() {
      _isEditingPolygonVerticesMode = false;
      _tempPolygonPoints.clear();
      _selectedPolygonForEditing = null;
    });
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Edición de vértices cancelada.')),
    );
  }

  void _clearPolygonDrawing() {
    setState(() {
      _isAddingPolygonMode = false;
      _tempPolygonPoints.clear();
      _selectedPolygonForEditing = null;
      _isEditingPolygonVerticesMode = false;
    });
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
  }

  // NUEVO: Método para limpiar las geometrías KMZ
  void _clearKmlGeometries() {
    setState(() {
      _loadedKmlGeometries.clear();
      _kmlLayers.clear(); // También limpiar las capas de la lista
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Capas KMZ limpiadas.')),
    );
  }

  // MEJORADO: Manejar archivos recibidos por Share Intent (o ACTION_VIEW)
  void _handleSharedFiles(List<SharedMediaFile> files) {
    if (files.isEmpty) return;

    for (var file in files) {
      final path = file.path.toLowerCase();
      // Verificamos extensión porque a veces el MIME type llega como text/plain en algunas apps de mensajería
      if (path.endsWith('.kmz') || path.endsWith('.kml')) {
        debugPrint('HomePage: Procesando archivo recibido: ${file.path}');
        if (mounted) {
          context.read<KmlLoaderBloc>().add(LoadKmlFromPath(file.path));
        }
      } else {
        debugPrint('HomePage: Archivo recibido no soportado (extensión desconocida): ${file.path}');
        // Opcional: Mostrar un aviso si el usuario intentó abrir algo no soportado
      }
    }
  }

  String _formatLocationDisplay(LatLng? location, CoordinateFormat format) {
    if (location == null) {
      return 'Ubicación no disponible';
    }

    if (format == CoordinateFormat.utm) {
      final proj4.Point wgs84Point =
          proj4.Point(x: location.longitude, y: location.latitude);
      final proj4.Point utmPoint = _wgs84.transform(_utmProjection, wgs84Point);
      int utmZone = ((location.longitude + 180) / 6).floor() + 1;
      String hemisphere = location.latitude >= 0 ? 'N' : 'S';
      return 'UTM: E ${utmPoint.x.toStringAsFixed(2)} N ${utmPoint.y.toStringAsFixed(2)} Zona $utmZone$hemisphere';
    } else {
      return 'Lat: ${location.latitude.toStringAsFixed(6)}, Lon: ${location.longitude.toStringAsFixed(6)}';
    }
  }

  bool _isPointInPolygon(LatLng point, List<LatLng> polygonVertices) {
    if (polygonVertices.length < 3) return false;

    bool inside = false;
    for (int i = 0, j = polygonVertices.length - 1;
        i < polygonVertices.length;
        j = i++) {
      final LatLng pi = polygonVertices[i];
      final LatLng pj = polygonVertices[j];

      final bool intersect = ((pi.longitude > point.longitude) !=
              (pj.longitude > point.longitude)) &&
          (point.latitude <
              (pj.latitude - pi.latitude) *
                      (point.longitude - pi.longitude) /
                      (pj.longitude - pi.longitude) +
                  pi.latitude);
      if (intersect) inside = !inside;
    }
    return inside;
  }

  map_lib.Marker _buildPointMarker(Point point) {
    IconData iconData;
    Color color;
    switch (point.pointType) {
      case 'Casa':
        iconData = Icons.home;
        color = Colors.brown;
        break;
      case 'Corral':
        iconData = Icons.pets;
        color = Colors.orange;
        break;

      case 'Pozo Profundo':
        iconData = Icons.waves;
        color = Colors.deepPurple;
        break;
      case 'Poza de Agua':
        iconData = Icons.water;
        color = Colors.blue;
        break;
      default:
        iconData = Icons.location_on;
        color = Colors.red;
        break;
    }
    return map_lib.Marker(
      width: 50.0,
      height: 50.0,
      point: point.coordinates,
      child: GestureDetector(
        onTap: () {
          _navigateToPointForm(point.coordinates, pointToEdit: point);
        },
        child: Tooltip(
          message:
              '${point.pointType}\nObservaciones: ${point.observations ?? 'N/A'}',
          child: Icon(
            iconData,
            color: color,
            size: 40.0,
          ),
        ),
      ),
    );
  }

  Color _getPolygonColor(Polygon polygon) {
    return Colors.green.withValues(alpha: 0.5);
  }

  // NUEVO: Método para construir marcadores KML
  map_lib.Marker _buildKmlPointMarker(KmlPoint kmlPoint) {
    return map_lib.Marker(
      width: 50.0,
      height: 50.0,
      point: kmlPoint.coordinates,
      child: Tooltip(
        message:
            '${kmlPoint.name ?? 'Punto KML'}\n${kmlPoint.description ?? ''}',
        child: const Icon(
          Icons.push_pin, // Icono para puntos KML
          color: Colors.blue,
          size: 40.0,
        ),
      ),
    );
  }

  // NUEVO: Método para construir polígonos KML
  map_lib.Polygon _buildKmlPolygon(KmlPolygon kmlPolygon) {
    return map_lib.Polygon(
      points: kmlPolygon.coordinates,
      color: Colors.purple.withValues(alpha: 0.3), // Color para polígonos KML
      borderColor: Colors.purple.shade900,
      borderStrokeWidth: 2,
      // isFilled removido en v8 (el color ya implica relleno)
    );
  }

  // NUEVO: Diálogo para mostrar información de KML
  void _showKmlInfoDialog(
      String? name, String? description, LatLng? coordinates) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(name ?? 'Información de Geometría KML'),
          content: SingleChildScrollView(
            child: ListBody(
              children: <Widget>[
                if (description != null && description.isNotEmpty)
                  Text(
                      'Descripción: ${description.replaceAll(RegExp(r'<[^>]*>|&[^;]+;'), '')}'), // Limpiar HTML
                if (coordinates != null)
                  Text(
                      'Coordenadas: Lat ${coordinates.latitude.toStringAsFixed(6)}, Lon ${coordinates.longitude.toStringAsFixed(6)}'),
              ],
            ),
          ),
          actions: <Widget>[
            TextButton(
              child: const Text('Cerrar'),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final mapStyleProvider = Provider.of<MapStyleProvider>(context);
    final coordinateProvider = Provider.of<CoordinateProvider>(context);

    final coordinateFormat = coordinateProvider.format;
    final tileLayerUrl = mapStyleProvider.tileUrl;
    final maxZoomLevel =
        mapStyleProvider.currentStyle == MapStyle.satellite ? 20.0 : 19.0;

    debugPrint(
        'HomePage: Usando TileLayer: $tileLayerUrl con maxZoom: $maxZoomLevel');

    return Scaffold(
      appBar: AppBar(
        title: const Text('App Zx-GIS'),
        centerTitle: true,
      ),
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            DrawerHeader(
              decoration: const BoxDecoration(
                color: Colors.white, // Fondo blanco para la imagen
              ),
              child: Image.asset(
                'assets/logo.png',
                fit: BoxFit.contain,
              ),
            ),
            ListTile(
              leading: const Icon(Icons.settings),
              title: const Text('Utilidad y configuración'),
              onTap: () {
                Navigator.pop(context); // Cierra el drawer
                Navigator.of(context).push(
                  MaterialPageRoute(
                      builder: (context) => const UtilitiesPage()),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.list),
              title: const Text('Mis geometrías'),
              onTap: () {
                Navigator.pop(context); // Cierra el drawer
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (context) => const GeometryListPage(),
                  ),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.info_outline),
              title: const Text('Créditos'),
              onTap: () {
                Navigator.pop(context); // Cierra el drawer
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (context) => const CreditsPage()),
                );
              },
            ),
          ],
        ),
      ),
      body: MultiBlocListener(
        listeners: [
          BlocListener<MapBloc, MapState>(
            listener: (context, mapState) {
              // Lógica de reacción a cambios en MapBloc si es necesario
            },
          ),
          BlocListener<GeometryListBloc, GeometryListState>(
            listener: (context, geometryListState) {
              if (geometryListState is GeometryListLoaded) {
                debugPrint(
                    'HomePage: BlocListener detectó GeometryListLoaded. Despachando LoadGeometries a MapBloc.');
                context.read<MapBloc>().add(LoadGeometries(
                      visiblePoints: geometryListState.visiblePoints,
                      visiblePolygons: geometryListState.visiblePolygons,
                    ));
              }
            },
          ),
          // NUEVO: BlocListener para KmlLoaderBloc
          BlocListener<KmlLoaderBloc, KmlLoaderState>(
            listener: (context, kmlState) {
              if (kmlState is KmlLoaderLoading) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(kmlState.message)),
                );
              } else if (kmlState is KmlLoaderSuccess) {
                setState(() {
                  _kmlLayers =
                      kmlState.loadedLayers; // Actualiza la lista de capas
                  // Aplanar todas las geometrías de todas las capas para la visualización en el mapa
                  _loadedKmlGeometries = kmlState.loadedLayers
                      .expand((layer) => layer.geometries)
                      .toList();
                });
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                      content: Text(
                          'KMZ cargado exitosamente! Total de geometrías: ${_loadedKmlGeometries.length}')),
                );
                // Opcional: Centrar el mapa en las geometrías cargadas
                if (_loadedKmlGeometries.isNotEmpty) {
                  final allCoords = _loadedKmlGeometries.expand((g) {
                    if (g is KmlPoint) return [g.coordinates];
                    if (g is KmlPolygon) return g.coordinates;
                    return [];
                  }).toList();
                  if (allCoords.isNotEmpty) {
                    _mapController.fitCamera(map_lib.CameraFit.bounds(
                      bounds: map_lib.LatLngBounds.fromPoints(
                          allCoords.cast<LatLng>()),
                      padding: const EdgeInsets.all(20.0), 
                    ));
                  }
                }
              } else if (kmlState is KmlLoaderError) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                      content:
                          Text('Error al cargar KMZ: ${kmlState.message}')),
                );
              } else if (kmlState is KmlLoaderInitial) {
                // Manejar el estado inicial después de una eliminación
                setState(() {
                  _kmlLayers = kmlState.loadedLayers;
                  _loadedKmlGeometries = kmlState.loadedLayers
                      .expand((layer) => layer.geometries)
                      .toList();
                });
              }
            },
          ),
        ],
        child: BlocBuilder<MapBloc, MapState>(
          builder: (context, mapState) {
            List<Point> points = [];
            List<Polygon> polygons = [];

            if (mapState is MapLoaded) {
              points = mapState.points;
              polygons = mapState.polygons;
              debugPrint(
                  'HomePage: BlocBuilder (MapBloc) - Conteo de puntos mostrados: ${points.length}, Conteo de polígonos mostrados: ${polygons.length}');
            } else if (mapState is MapError) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.error_outline,
                        color: Colors.red, size: 50),
                    const SizedBox(height: 10),
                    Text(
                      'Error al cargar datos del mapa: ${mapState.message}',
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.red, fontSize: 16),
                    ),
                    const SizedBox(height: 20),
                    ElevatedButton(
                      onPressed: () {
                        final currentGeometryListState =
                            context.read<GeometryListBloc>().state;
                        if (currentGeometryListState is GeometryListLoaded) {
                          context.read<MapBloc>().add(LoadGeometries(
                                visiblePoints:
                                    currentGeometryListState.visiblePoints,
                                visiblePolygons:
                                    currentGeometryListState.visiblePolygons,
                              ));
                        } else {
                          context.read<MapBloc>().add(const LoadGeometries());
                        }
                      },
                      child: const Text('Reintentar Cargar Mapa'),
                    ),
                  ],
                ),
              );
            }

            if (mapState is MapLoading) {
              return const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircularProgressIndicator(),
                    SizedBox(height: 10),
                    Text('Cargando mapa y datos...'),
                  ],
                ),
              );
            }

            final geometryListBlocState =
                context.select((GeometryListBloc bloc) => bloc.state);
            if (geometryListBlocState is GeometryListLoaded) {
              debugPrint(
                  'HomePage: BlocBuilder (MapBloc) leyendo estado de GeometryListBloc. Puntos visibles (desde list bloc): ${geometryListBlocState.visiblePoints.values.where((v) => v).length}, Polígonos visibles (desde list bloc): ${geometryListBlocState.visiblePolygons.values.where((v) => v).length}');
            }

            List<map_lib.Polygon> polygonsToDisplay = [];
            if (_isEditingPolygonVerticesMode) {
              if (_tempPolygonPoints.length >= 2) {
                polygonsToDisplay.add(
                  map_lib.Polygon(
                    points: _tempPolygonPoints,
                    color: Colors.blue.withValues(alpha: 0.3),
                    borderColor: Colors.blue.shade900,
                    borderStrokeWidth: 3,
                    // isFilled removido en v8
                  ),
                );
              }
            } else {
              polygonsToDisplay = polygons
                  .map<map_lib.Polygon>(
                    (p) => map_lib.Polygon(
                      points: p.coordinates,
                      color: _getPolygonColor(p),
                      borderColor: Colors.green.shade900,
                      borderStrokeWidth: 2,
                      // isFilled removido en v8
                    ),
                  )
                  .toList();
            }

            // NUEVO: Geometrías KML a mostrar
            final List<map_lib.Marker> kmlMarkers = _loadedKmlGeometries
                .whereType<KmlPoint>()
                .map((p) => _buildKmlPointMarker(p))
                .toList();
            final List<map_lib.Polygon> kmlPolygons = _loadedKmlGeometries
                .whereType<KmlPolygon>()
                .map((p) => _buildKmlPolygon(p))
                .toList();

            return Stack(
              children: [
                map_lib.FlutterMap(
                  mapController: _mapController,
                  options: map_lib.MapOptions(
                    initialCenter:
                        _currentLocation ?? const LatLng(19.4326, 99.1332),
                    initialZoom: 10.0,
                    maxZoom:
                        20.0, // Ajustado para que sea un valor fijo o dinámico si es necesario
                    onTap: (tapPos, latLng) {
                      // 1. Prioridad: Modo de edición de polígono existente (si ya está activo)
                      if (_isEditingPolygonVerticesMode) {
                        return; // No hacer nada más si ya estamos editando vértices
                      }

                      // 2. Prioridad: Tocar un polígono GUARDADO para iniciar edición
                      bool userPolygonTapped = false;
                      for (var p in polygons) {
                        if (_isPointInPolygon(latLng, p.coordinates)) {
                          setState(() {
                            _isEditingPolygonVerticesMode = true;
                            _selectedPolygonForEditing = p;
                            _tempPolygonPoints = List.from(
                                p.coordinates); // Copiar los puntos para editar
                            _showAddGeometryOptions = false;
                            _isAddingPointMode = false;
                            _isAddingPolygonMode = false;
                          });
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                                content: Text(
                                    'Modo de edición de vértices activado. Arrastra los puntos.')),
                          );
                          userPolygonTapped = true;
                          break;
                        }
                      }
                      if (userPolygonTapped) {
                        return; // Si se tocó un polígono guardado, no hacer nada más.
                      }

                      // 3. Prioridad: Tocar una geometría KML para ver info
                      bool kmlGeometryTapped = false;
                      for (final kmlGeo in _loadedKmlGeometries) {
                        if (kmlGeo is KmlPoint) {
                          // Calcular distancia para puntos KML
                          final distance = const Distance()
                              .as(LengthUnit.Meter, latLng, kmlGeo.coordinates);
                          // Un umbral de 20 metros para considerar un "tap" en el punto
                          if (distance < 20) {
                            _showKmlInfoDialog(kmlGeo.name, kmlGeo.description,
                                kmlGeo.coordinates);
                            kmlGeometryTapped = true;
                            break;
                          }
                        } else if (kmlGeo is KmlPolygon) {
                          if (_isPointInPolygon(latLng, kmlGeo.coordinates)) {
                            _showKmlInfoDialog(kmlGeo.name, kmlGeo.description,
                                null); // Polygons don't have a single coordinate
                            kmlGeometryTapped = true;
                            break;
                          }
                        }
                      }
                      if (kmlGeometryTapped) {
                        return; // Si se tocó una geometría KML, no hacer nada más.
                      }

                      // 4. Prioridad: Añadir nueva geometría (punto/polígono)
                      if (_isAddingPointMode) {
                        _onMapTapForPoint(latLng);
                      } else if (_isAddingPolygonMode) {
                        _onMapTapForPolygon(latLng);
                      }

                      // 5. Siempre cierra las opciones de añadir si están abiertas y no se hizo una acción específica
                      if (_showAddGeometryOptions &&
                          !_isAddingPointMode &&
                          !_isAddingPolygonMode &&
                          !_isEditingPolygonVerticesMode) {
                        setState(() {
                          _showAddGeometryOptions = false;
                        });
                      }
                    },
                  ),
                  children: [
                    map_lib.TileLayer(
                      urlTemplate: tileLayerUrl,
                      userAgentPackageName: 'com.example.mi_app_gis_campo',
                      tileProvider: map_lib.NetworkTileProvider(),
                      key: ValueKey(tileLayerUrl),
                      maxZoom: maxZoomLevel,
                    ),
                    map_lib.PolygonLayer(
                      polygons: [
                        ...polygonsToDisplay, // Tus polígonos guardados
                        ...kmlPolygons, // NUEVO: Polígonos cargados de KMZ
                      ],
                    ),
                    map_lib.MarkerLayer(
                      markers: [
                        if (_currentLocation != null)
                          map_lib.Marker(
                            width: 80.0,
                            height: 80.0,
                            point: _currentLocation!,
                            child: const Icon(
                              Icons.my_location,
                              color: Colors.blueAccent,
                              size: 40.0,
                            ),
                          ),
                        ...points.map((point) => _buildPointMarker(point)),
                        if (_isAddingPointMode && _tempPointLocation != null)
                          map_lib.Marker(
                            width: 80.0,
                            height: 80.0,
                            point: _tempPointLocation!,
                            child: const Icon(
                              Icons.add_location_alt,
                              color: Colors.purple,
                              size: 40.0,
                            ),
                          ),
                        if (_isAddingPolygonMode)
                          ..._tempPolygonPoints.map((latLng) => map_lib.Marker(
                                width: 40.0,
                                height: 40.0,
                                point: latLng,
                                child: Icon(
                                  Icons.circle,
                                  color: Colors.blue.shade700,
                                  size: 15.0,
                                ),
                              )),
                        ...kmlMarkers, // NUEVO: Marcadores cargados de KMZ
                      ],
                    ),
                    if (_isEditingPolygonVerticesMode)
                      DragMarkers(
                        markers:
                            _tempPolygonPoints.asMap().entries.map((entry) {
                          int index = entry.key;
                          LatLng latLng = entry.value;
                          return DragMarker(
                            point: latLng,
                            alignment: Alignment.topCenter,
                            size: const Size(40.0, 40.0),
                            builder: (context, point, animation) => Icon(
                              Icons.drag_indicator,
                              color: Colors.red.shade700,
                              size: 30.0,
                            ),
                            onDragEnd: (details, newLatLng) {
                              setState(() {
                                _tempPolygonPoints[index] = newLatLng;
                              });
                            },
                            onLongPress: (point) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                    content: Text(
                                        'Vértice ${index + 1} arrastrado. (Largo presionar para opciones adicionales)')),
                              );
                            },
                          );
                        }).toList(),
                      ),
                    map_lib.RichAttributionWidget(
                      attributions: [
                        map_lib.TextSourceAttribution(
                          '© Colaboradores de OpenStreetMap',
                          onTap: () async {
                            final Uri url = Uri.parse('https://openstreetmap.org/copyright');
                            if (await canLaunchUrl(url)) {
                              await launchUrl(url);
                            }
                          },
                        ),
                      ],
                    ),
                  ],
                ),
                Positioned(
                  top: 10,
                  left: 10,
                  right: 10,
                  child: Card(
                    elevation: 4,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8)),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 8),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              _formatLocationDisplay(
                                  _currentLocation, coordinateFormat),
                              style: const TextStyle(
                                  fontSize: 14, fontWeight: FontWeight.bold),
                              softWrap: true,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.startFloat,
      floatingActionButton: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          FloatingActionButton(
            heroTag: 'center_gps_fab',
            onPressed: _centerMapOnCurrentLocation,
            child: const Icon(Icons.gps_fixed),
          ),
          const SizedBox(height: 10),

          if (_isEditingPolygonVerticesMode) ...[
            FloatingActionButton.extended(
              heroTag: 'save_polygon_edits_fab',
              onPressed: _onSavePolygonVertexEdits,
              label: const Text('Guardar Edición'),
              icon: const Icon(Icons.save),
              backgroundColor: Colors.blue.shade700,
            ),
            const SizedBox(height: 10),
            FloatingActionButton.extended(
              heroTag: 'cancel_polygon_edits_fab',
              onPressed: _onCancelPolygonVertexEdits,
              label: const Text('Cancelar Edición'),
              icon: const Icon(Icons.cancel),
              backgroundColor: Colors.red,
            ),
            const SizedBox(height: 10),
          ],

          if (_isAddingPolygonMode && !_isEditingPolygonVerticesMode) ...[
            FloatingActionButton.extended(
              heroTag: 'finish_polygon_fab',
              onPressed: _onFinishPolygonDrawing,
              label: const Text('Finalizar Polígono'),
              icon: const Icon(Icons.check),
              backgroundColor: Colors.green,
            ),
            const SizedBox(height: 10),
            FloatingActionButton.extended(
              heroTag: 'cancel_polygon_fab',
              onPressed: _clearPolygonDrawing,
              label: const Text('Cancelar Dibujo'),
              icon: const Icon(Icons.cancel),
              backgroundColor: Colors.red,
            ),
            const SizedBox(height: 10),
          ],

          if (_showAddGeometryOptions &&
              !_isAddingPointMode &&
              !_isAddingPolygonMode &&
              !_isEditingPolygonVerticesMode) ...[
            FloatingActionButton.extended(
              heroTag: 'add_point_gps_fab',
              onPressed: _onAddPointFromGPS,
              label: const Text('Añadir Punto (GPS)'),
              icon: const Icon(Icons.my_location),
            ),
            const SizedBox(height: 10),
            FloatingActionButton.extended(
              heroTag: 'add_polygon_draw_fab',
              onPressed: _onStartDrawingPolygon,
              label: const Text('Añadir Polígono (Dibujar)'),
              icon: const Icon(Icons.polyline),
            ),
            const SizedBox(height: 10),
            // Botón para cargar KMZ
            FloatingActionButton.extended(
              heroTag: 'load_kmz_fab',
              onPressed: () {
                context.read<KmlLoaderBloc>().add(const LoadKmlFile());
                setState(() {
                  _showAddGeometryOptions = false;
                });
              },
              label: const Text('Cargar KMZ'),
              icon: const Icon(Icons.file_upload),
              backgroundColor: Colors.orange,
            ),
            const SizedBox(height: 10),
            // NUEVO: Botón para limpiar KMZ
            FloatingActionButton.extended(
              heroTag: 'clear_kmz_fab',
              onPressed: _clearKmlGeometries,
              label: const Text('Limpiar KMZ'),
              icon: const Icon(Icons.layers_clear),
              backgroundColor: Colors.grey,
            ),
            const SizedBox(height: 10),
          ],
          // Botón principal para mostrar/ocultar las opciones de añadir
          FloatingActionButton(
            heroTag: 'main_add_fab',
            onPressed: () {
              setState(() {
                _showAddGeometryOptions = !_showAddGeometryOptions;
                _isAddingPointMode = false;
                _clearPolygonDrawing();
              });
            },
            child: Icon(_showAddGeometryOptions ? Icons.close : Icons.add),
          ),
        ],
      ),
    );
  }
}
