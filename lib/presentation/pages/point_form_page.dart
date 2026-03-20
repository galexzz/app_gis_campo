import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:latlong2/latlong.dart';
import 'package:app_gis_campo/domain/entities/point.dart';
import 'package:app_gis_campo/presentation/bloc/point_form_bloc.dart';
import 'package:proj4dart/proj4dart.dart' as proj4;
import 'package:provider/provider.dart';
import 'package:app_gis_campo/presentation/providers/coordinate_provider.dart';


// Enum y Extensiones (Actualizados)
enum PointType {
  casaHabitacion,
  pilaDeAgua,
  pozoDeAgua,
  represa,
  corral,

  otro
}

extension PointTypeExtension on PointType {
  String get displayName {
    switch (this) {
      case PointType.casaHabitacion:
        return 'Casa Habitación';
      case PointType.pilaDeAgua:
        return 'Pila de Agua';
      case PointType.pozoDeAgua:
        return 'Pozo de Agua';
      case PointType.represa:
        return 'Represa';
      case PointType.corral:
        return 'Corral';
   
      case PointType.otro:
        return 'Otro';
    }
  }

  static PointType fromDisplayName(String displayName) {
    return PointType.values.firstWhere(
      (type) => type.displayName == displayName,
      orElse: () => PointType.otro,
    );
  }
}

class PointFormPage extends StatefulWidget {
  final LatLng initialLatLng;
  final Point? pointToEdit;

  const PointFormPage({
    super.key,
    required this.initialLatLng,
    this.pointToEdit,
  });

  @override
  State<PointFormPage> createState() => _PointFormPageState();
}

class _PointFormPageState extends State<PointFormPage> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _observationsController = TextEditingController();
  final TextEditingController _folioReferenciaController = TextEditingController(); // NUEVO
  final TextEditingController _supervisaNombreController = TextEditingController(); // NUEVO
  final TextEditingController _yearsOfConstructionController = TextEditingController();
  final TextEditingController _otherTypeDescriptionController = TextEditingController();
  final TextEditingController _utmXController = TextEditingController();
  final TextEditingController _utmYController = TextEditingController();

  PointType? _selectedPointType;
  DateTime _selectedDate = DateTime.now();

  final proj4.Projection _wgs84 = proj4.Projection.WGS84;
  late proj4.Projection _utmProjection;

  @override
  void initState() {
    super.initState();
    proj4.Projection.add('utm14n', '+proj=utm +zone=14 +datum=WGS84 +units=m +no_defs +ellps=WGS84');
    _utmProjection = proj4.Projection.get('utm14n')!;

    _calculateUtmCoordinates(widget.initialLatLng); // Calcula UTM al inicio

    // --- Lógica para prellenar el formulario si estamos editando ---
    if (widget.pointToEdit != null) {
      final point = widget.pointToEdit!;
      _observationsController.text = point.observations ?? '';
      _folioReferenciaController.text = point.folioReferencia ?? '';
      _supervisaNombreController.text = point.supervisaNombre ?? '';
      _yearsOfConstructionController.text = point.yearsOfConstruction?.toString() ?? '';
      _otherTypeDescriptionController.text = point.otherTypeDescription ?? '';
      _selectedPointType = PointTypeExtension.fromDisplayName(point.pointType);
      _selectedDate = point.date;
      // Si el punto ya tiene UTMs guardados, los muestra, de lo contrario, usa los calculados
      _utmXController.text = point.utmX?.toStringAsFixed(2) ?? _utmXController.text;
      _utmYController.text = point.utmY?.toStringAsFixed(2) ?? _utmYController.text;
    }
  }

  // --- NUEVO MÉTODO: Calcular coordenadas UTM del punto ---
  void _calculateUtmCoordinates(LatLng latLng) {
    final proj4.Point wgs84Point = proj4.Point(x: latLng.longitude, y: latLng.latitude);
    final proj4.Point utmPoint = _wgs84.transform(_utmProjection, wgs84Point);
    setState(() {
      _utmXController.text = utmPoint.x.toStringAsFixed(2);
      _utmYController.text = utmPoint.y.toStringAsFixed(2);
    });
  }

  @override
  void dispose() {
    _observationsController.dispose();
    _folioReferenciaController.dispose();
    _supervisaNombreController.dispose();
    _yearsOfConstructionController.dispose();
    _otherTypeDescriptionController.dispose();
    _utmXController.dispose();
    _utmYController.dispose();
    super.dispose();
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2101),
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  String _formatCoordinatesDisplay(LatLng latLng, CoordinateFormat format) {
    if (format == CoordinateFormat.utm) {
      // Ya tenemos los valores UTM en los controladores, solo los mostramos
      return 'UTM: E ${_utmXController.text} N ${_utmYController.text}';
    } else {
      return 'Lat: ${latLng.latitude.toStringAsFixed(6)}, Lon: ${latLng.longitude.toStringAsFixed(6)}';
    }
  }

  void _saveForm() {
    debugPrint('Intentando guardar/actualizar formulario de punto...');
    if (_formKey.currentState!.validate()) {
      final Point pointToSave = Point(
        id: widget.pointToEdit?.id,
        date: _selectedDate,
        coordinates: widget.initialLatLng,
        pointType: _selectedPointType!.displayName,
        observations: _observationsController.text.isNotEmpty ? _observationsController.text : null,
        folioReferencia: _folioReferenciaController.text.isNotEmpty ? _folioReferenciaController.text : null,
        supervisaNombre: _supervisaNombreController.text.isNotEmpty ? _supervisaNombreController.text : null,
        // Los campos de referencia antiguos se conservan como nulos (o en default) para no quebrar back-end:
        // refPointName: null, refCoordX: null, refCoordY: null, refDistance: null,
        yearsOfConstruction: int.tryParse(_yearsOfConstructionController.text),
        otherTypeDescription: _selectedPointType == PointType.otro && _otherTypeDescriptionController.text.isNotEmpty
            ? _otherTypeDescriptionController.text
            : null,
        utmX: double.tryParse(_utmXController.text),
        utmY: double.tryParse(_utmYController.text),
      );

      if (widget.pointToEdit == null) {
        context.read<PointFormBloc>().add(SavePoint(pointToSave));
      } else {
        context.read<PointFormBloc>().add(UpdatePoint(pointToSave));
      }
    } else {
      debugPrint('Validación del formulario fallida.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final coordinateProvider = Provider.of<CoordinateProvider>(context);
    final coordinateFormat = coordinateProvider.format;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.pointToEdit == null ? 'Añadir Nuevo Punto' : 'Editar Punto'),
      ),
      body: BlocConsumer<PointFormBloc, PointFormState>(
        listener: (context, state) {
          if (state is PointFormSuccess) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(widget.pointToEdit == null ? 'Punto guardado exitosamente!' : 'Punto actualizado exitosamente!')),
            );
            Navigator.of(context).pop();
          } else if (state is PointFormError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Error al guardar/actualizar punto: ${state.message}')),
            );
          }
        },
        builder: (context, state) {
          final bool isSaving = state is PointFormSaving;

          return Stack(
            children: [
              SingleChildScrollView(
                padding: const EdgeInsets.all(16.0),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      // Display de coordenadas
                      Text(
                        _formatCoordinatesDisplay(widget.initialLatLng, coordinateFormat),
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                        softWrap: true,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 20),

                      ListTile(
                        title: Text(
                          'Fecha: ${_selectedDate.toLocal().toString().split(' ')[0]}',
                          style: const TextStyle(fontSize: 16),
                        ),
                        trailing: const Icon(Icons.calendar_today),
                        onTap: () => _selectDate(context),
                        contentPadding: EdgeInsets.zero,
                      ),
                      const SizedBox(height: 10),

                      DropdownButtonFormField<PointType>(
                        initialValue: _selectedPointType,
                        decoration: const InputDecoration(
                          labelText: 'Tipo de Punto',
                          border: OutlineInputBorder(),
                          contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        ),
                        items: PointType.values.map((type) {
                          return DropdownMenuItem(
                            value: type,
                            child: Text(type.displayName),
                          );
                        }).toList(),
                        onChanged: (newValue) {
                          setState(() {
                            _selectedPointType = newValue;
                          });
                        },
                        validator: (value) {
                          if (value == null) {
                            return 'Por favor, selecciona un tipo de punto';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 10),

                      // Campo para descripción de "Otros"
                      if (_selectedPointType == PointType.otro)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 10.0),
                          child: TextFormField(
                            controller: _otherTypeDescriptionController,
                            decoration: const InputDecoration(
                              labelText: 'Describa el tipo de punto',
                              border: OutlineInputBorder(),
                              contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                            ),
                            validator: (value) {
                              if (_selectedPointType == PointType.otro && (value == null || value.isEmpty)) {
                                return 'Este campo es requerido cuando el tipo es "Otro"';
                              }
                              return null;
                            },
                          ),
                        ),

                      TextFormField(
                        controller: _yearsOfConstructionController,
                        decoration: const InputDecoration(
                          labelText: 'Años de Construcción (Opcional)',
                          border: OutlineInputBorder(),
                          contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        ),
                        keyboardType: TextInputType.number,
                        validator: (value) {
                          if (value != null && value.isNotEmpty && int.tryParse(value) == null) {
                            return 'Por favor, introduce un número entero válido';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 10),

                      TextFormField(
                        controller: _observationsController,
                        decoration: const InputDecoration(
                          labelText: 'Observaciones',
                          border: OutlineInputBorder(),
                          contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        ),
                        maxLines: 3,
                      ),
                      const SizedBox(height: 10),

                      // Coordenadas UTM del punto (solo lectura)
                      TextFormField(
                        controller: _utmXController,
                        decoration: const InputDecoration(
                          labelText: 'Coordenada X (Este) del Punto (UTM)',
                          border: OutlineInputBorder(),
                          contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        ),
                        readOnly: true,
                      ),
                      const SizedBox(height: 10),
                      TextFormField(
                        controller: _utmYController,
                        decoration: const InputDecoration(
                          labelText: 'Coordenada Y (Norte) del Punto (UTM)',
                          border: OutlineInputBorder(),
                          contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        ),
                        readOnly: true,
                      ),
                      const SizedBox(height: 10),

                      TextFormField(
                        controller: _folioReferenciaController,
                        decoration: const InputDecoration(
                          labelText: 'Folio Referencia (Opcional)',
                          border: OutlineInputBorder(),
                          contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        ),
                      ),
                      const SizedBox(height: 10),
                      TextFormField(
                        controller: _supervisaNombreController,
                        decoration: const InputDecoration(
                          labelText: 'Supervisa Nombre (Opcional)',
                          border: OutlineInputBorder(),
                          contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        ),
                      ),
                      const SizedBox(height: 20),

                      Center(
                        child: ElevatedButton(
                          onPressed: isSaving ? null : _saveForm,
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 15),
                          ),
                          child: isSaving
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    color: Colors.white,
                                    strokeWidth: 2,
                                  ),
                                )
                              : Text(widget.pointToEdit == null ? 'Guardar Punto' : 'Actualizar Punto'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              if (isSaving)
                Positioned.fill(
                  child: Container(
                    color: Colors.black54,
                    child: const Center(
                      child: CircularProgressIndicator(),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
