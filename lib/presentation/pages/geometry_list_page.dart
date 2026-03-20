import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:app_gis_campo/domain/entities/point.dart';
import 'package:app_gis_campo/domain/entities/polygon.dart';
import 'package:app_gis_campo/presentation/bloc/geometry_list_bloc.dart';
import 'package:app_gis_campo/presentation/pages/point_form_page.dart';
import 'package:app_gis_campo/presentation/pages/polygon_form_page.dart';
import 'package:app_gis_campo/presentation/services/share_service.dart';
import 'package:latlong2/latlong.dart';
import 'package:proj4dart/proj4dart.dart' as proj4;
import 'package:provider/provider.dart';
import 'package:app_gis_campo/presentation/providers/coordinate_provider.dart';


class GeometryListPage extends StatefulWidget {
  const GeometryListPage({super.key});

  @override
  State<GeometryListPage> createState() => _GeometryListPageState();
}

class _GeometryListPageState extends State<GeometryListPage> {
  final ShareService _shareService = ShareService();
  final proj4.Projection _wgs84 = proj4.Projection.WGS84;
  late proj4.Projection _utmProjection;

  @override
  void initState() {
    super.initState();
    proj4.Projection.add('utm14n', '+proj=utm +zone=14 +datum=WGS84 +units=m +no_defs +ellps=WGS84');
    _utmProjection = proj4.Projection.get('utm14n')!;

    context.read<GeometryListBloc>().add(LoadGeometryList());
  }

  String _formatLocationDisplay(LatLng? location, CoordinateFormat format) {
    if (location == null) {
      return 'Ubicación no disponible';
    }

    if (format == CoordinateFormat.utm) {
      final proj4.Point wgs84Point = proj4.Point(x: location.longitude, y: location.latitude);
      final proj4.Point utmPoint = _wgs84.transform(_utmProjection, wgs84Point);
      int utmZone = ((location.longitude + 180) / 6).floor() + 1;
      String hemisphere = location.latitude >= 0 ? 'N' : 'S';
      return 'UTM: E ${utmPoint.x.toStringAsFixed(2)} N ${utmPoint.y.toStringAsFixed(2)} Zona $utmZone$hemisphere';
    } else {
      return 'Lat: ${location.latitude.toStringAsFixed(6)}, Lon: ${location.longitude.toStringAsFixed(6)}';
    }
  }

  Future<bool> _confirmDelete(BuildContext context, String itemName) async {
    return await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('Confirmar Eliminación'),
          content: Text('¿Estás seguro de que quieres eliminar "$itemName"? Esta acción es irreversible.'),
          actions: <Widget>[
            TextButton(
              child: const Text('Cancelar'),
              onPressed: () {
                Navigator.of(dialogContext).pop(false);
              },
            ),
            TextButton(
              child: const Text('Eliminar', style: TextStyle(color: Colors.red)),
              onPressed: () {
                Navigator.of(dialogContext).pop(true);
              },
            ),
          ],
        );
      },
    ) ?? false;
  }

  Widget _buildPointTile(Point point, bool isVisible, CoordinateFormat coordinateFormat) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 16.0),
      elevation: 3,
      child: ListTile(
        leading: Icon(Icons.location_on, color: isVisible ? Colors.blue : Colors.grey),
        title: Text(point.pointType),
        subtitle: Text('${_formatLocationDisplay(point.coordinates, coordinateFormat)} Obs: ${point.observations ?? 'N/A'}'),
        isThreeLine: true,
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (context) => PointFormPage( // YA NO SE ENVUELVE EN BLOCPROVIDER AQUÍ
                initialLatLng: point.coordinates,
                pointToEdit: point,
              ),
            ),
          ).then((_) {
            if (mounted) {
              context.read<GeometryListBloc>().add(LoadGeometryList());
            }
          });
        },
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: Icon(isVisible ? Icons.visibility : Icons.visibility_off),
              onPressed: () {
                context.read<GeometryListBloc>().add(TogglePointVisibility(point.id!));
              },
            ),
            PopupMenuButton<String>(
              onSelected: (String result) async {
                if (result == 'geojson') {
                  _shareService.sharePoint(point, format: 'geojson');
                } else if (result == 'kmz') {
                  _shareService.sharePoint(point, format: 'kmz');
                } else if (result == 'csv') {
                  _shareService.sharePoint(point, format: 'csv');
                } else if (result == 'delete') {
                  final confirm = await _confirmDelete(context, point.pointType);
                  if (confirm && mounted) {
                    context.read<GeometryListBloc>().add(DeletePointFromList(point.id!));
                  }
                }
              },
              itemBuilder: (BuildContext context) => <PopupMenuEntry<String>>[
                PopupMenuItem<String>(
                  value: 'geojson',
                  child: Row(
                    children: const [
                      Icon(Icons.share, size: 20),
                      SizedBox(width: 8),
                      Text('Compartir GeoJSON'),
                    ],
                  ),
                ),
                PopupMenuItem<String>(
                  value: 'kmz',
                  child: Row(
                    children: const [
                      Icon(Icons.share, size: 20),
                      SizedBox(width: 8),
                      Text('Compartir KMZ'),
                    ],
                  ),
                ),
                PopupMenuItem<String>(
                  value: 'csv',
                  child: Row(
                    children: const [
                      Icon(Icons.table_rows, size: 20),
                      SizedBox(width: 8),
                      Text('Compartir CSV (Excel)'),
                    ],
                  ),
                ),
                const PopupMenuDivider(),
                PopupMenuItem<String>(
                  value: 'delete',
                  child: Row(
                    children: const [
                      Icon(Icons.delete, color: Colors.red, size: 20),
                      SizedBox(width: 8),
                      Text('Eliminar', style: TextStyle(color: Colors.red)),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPolygonTile(Polygon polygon, bool isVisible, CoordinateFormat coordinateFormat) {
    // Usamos el valor guardado si existe, de lo contrario calculamos al vuelo
    final area = polygon.hectares ?? polygon.calculateAreaInHectares();
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 16.0),
      elevation: 3,
      child: ListTile(
        leading: Icon(Icons.architecture, color: isVisible ? Colors.green : Colors.grey),
        title: Text(polygon.name ?? 'Polígono sin nombre'),
        subtitle: Text('Tipo: ${polygon.type ?? 'N/A'}\nVértices: ${polygon.coordinates.length}\nÁrea: ${area.toStringAsFixed(3)} ha\nCoord Ref: ${_formatLocationDisplay(polygon.coordinates.isNotEmpty ? polygon.coordinates.first : null, coordinateFormat)}'),
        isThreeLine: true,
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (context) => PolygonFormPage( // YA NO SE ENVUELVE EN BLOCPROVIDER AQUÍ
                initialCoordinates: polygon.coordinates,
                polygonToEdit: polygon,
              ),
            ),
          ).then((_) {
            if (mounted) {
              context.read<GeometryListBloc>().add(LoadGeometryList());
            }
          });
        },
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: Icon(isVisible ? Icons.visibility : Icons.visibility_off),
              onPressed: () {
                context.read<GeometryListBloc>().add(TogglePolygonVisibility(polygon.id!));
              },
            ),
            PopupMenuButton<String>(
              onSelected: (String result) async {
                if (result == 'geojson') {
                  _shareService.sharePolygon(polygon, format: 'geojson');
                } else if (result == 'kmz') {
                  _shareService.sharePolygon(polygon, format: 'kmz');
                } else if (result == 'csv') {
                  _shareService.sharePolygon(polygon, format: 'csv');
                } else if (result == 'delete') {
                  final confirm = await _confirmDelete(context, polygon.name ?? 'Polígono');
                  if (confirm && mounted) {
                    context.read<GeometryListBloc>().add(DeletePolygonFromList(polygon.id!));
                  }
                }
              },
              itemBuilder: (BuildContext context) => <PopupMenuEntry<String>>[
                PopupMenuItem<String>(
                  value: 'geojson',
                  child: Row(
                    children: const [
                      Icon(Icons.share, size: 20),
                      SizedBox(width: 8),
                      Text('Compartir GeoJSON'),
                    ],
                  ),
                ),
                PopupMenuItem<String>(
                  value: 'kmz',
                  child: Row(
                    children: const [
                      Icon(Icons.share, size: 20),
                      SizedBox(width: 8),
                      Text('Compartir KMZ'),
                    ],
                  ),
                ),
                PopupMenuItem<String>(
                  value: 'csv',
                  child: Row(
                    children: const [
                      Icon(Icons.table_rows, size: 20),
                      SizedBox(width: 8),
                      Text('Compartir CSV (Excel)'),
                    ],
                  ),
                ),
                const PopupMenuDivider(),
                PopupMenuItem<String>(
                  value: 'delete',
                  child: Row(
                    children: const [
                      Icon(Icons.delete, color: Colors.red, size: 20),
                      SizedBox(width: 8),
                      Text('Eliminar', style: TextStyle(color: Colors.red)),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final coordinateProvider = Provider.of<CoordinateProvider>(context);
    final coordinateFormat = coordinateProvider.format;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mis Geometrías'),
        centerTitle: true,
      ),
      body: BlocConsumer<GeometryListBloc, GeometryListState>(
        listener: (context, state) {
          if (state is GeometryListLoaded) {
            // No es necesario inicializar _pointVisibility y _polygonVisibility aquí
            // porque el MapBloc ya recibe los mapas de visibilidad del GeometryListBloc.
            // La lógica de visibilidad se maneja dentro del GeometryListBloc.
          } else if (state is GeometryListError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Error al cargar geometrías: ${state.message}')),
            );
          }
          // Los estados GeometryDeletedSuccess y GeometryDeletedError no son manejados aquí
          // directamente con un SnackBar, sino que el LoadGeometryList() posterior
          // en el Bloc se encargará de actualizar la UI.
        },
        builder: (context, state) {
          if (state is GeometryListLoading) {
            return const Center(child: CircularProgressIndicator());
          } else if (state is GeometryListError) {
            return Center(child: Text('Error: ${state.message}'));
          } else if (state is GeometryListLoaded) {
            final allGeometries = <dynamic>[];
            allGeometries.addAll(state.points);
            allGeometries.addAll(state.polygons);

            if (allGeometries.isEmpty) {
              return const Center(
                child: Text('No hay geometrías guardadas. ¡Añade algunas desde el mapa!'),
              );
            }

            allGeometries.sort((a, b) {
              DateTime dateA = a is Point ? a.date : (a as Polygon).date;
              DateTime dateB = b is Point ? b.date : (b as Polygon).date;
              return dateB.compareTo(dateA);
            });

            return ListView.builder(
              itemCount: allGeometries.length,
              itemBuilder: (context, index) {
                final geometry = allGeometries[index];
                if (geometry is Point) {
                  final isVisible = state.visiblePoints[geometry.id!] ?? true;
                  return _buildPointTile(geometry, isVisible, coordinateFormat);
                } else if (geometry is Polygon) {
                  final isVisible = state.visiblePolygons[geometry.id!] ?? true;
                  return _buildPolygonTile(geometry, isVisible, coordinateFormat);
                }
                return const SizedBox.shrink();
              },
            );
          }
          return const SizedBox.shrink();
        },
      ),
    );
  }
}
