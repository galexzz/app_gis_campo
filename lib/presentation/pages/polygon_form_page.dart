import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:latlong2/latlong.dart';
import 'package:app_gis_campo/domain/entities/polygon.dart';
import 'package:app_gis_campo/presentation/bloc/polygon_form_bloc.dart';
// Para debugPrint
import 'package:geodesy/geodesy.dart'; // Importa geodesy para cálculo de área


// Enum para los tipos de polígonos (se mantiene igual)
enum PolygonType {
  parcela,
  areaProtegida,
  cuerpoDeAgua,
  infraestructura,
  otro
}

// Extensión para obtener strings bonitos del enum (se mantiene igual)
extension PolygonTypeExtension on PolygonType {
  String get displayName {
    switch (this) {
      case PolygonType.parcela:
        return 'Parcela';
      case PolygonType.areaProtegida:
        return 'Área Protegida';
      case PolygonType.cuerpoDeAgua:
        return 'Cuerpo de Agua';
      case PolygonType.infraestructura:
        return 'Infraestructura';
      case PolygonType.otro:
        return 'Otro';
    }
  }

  // Método para obtener el enum desde un String (útil para prellenar)
  static PolygonType fromDisplayName(String displayName) {
    return PolygonType.values.firstWhere(
      (type) => type.displayName == displayName,
      orElse: () => PolygonType.otro, // Valor por defecto si no se encuentra
    );
  }
}

class PolygonFormPage extends StatefulWidget {
  final List<LatLng> initialCoordinates;
  final Polygon? polygonToEdit; // Polígono opcional para edición

  const PolygonFormPage({
    super.key,
    required this.initialCoordinates,
    this.polygonToEdit,
  });

  @override
  State<PolygonFormPage> createState() => _PolygonFormPageState();
}

class _PolygonFormPageState extends State<PolygonFormPage> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _folioController = TextEditingController();
  final TextEditingController _communityController = TextEditingController();
  final TextEditingController _predioNameController = TextEditingController();
  final TextEditingController _hectaresController = TextEditingController(); // Para mostrar el área calculada

  PolygonType? _selectedPolygonType;
  DateTime _selectedDate = DateTime.now();

  @override
  void initState() {
    super.initState();
    // --- Lógica para prellenar el formulario si estamos editando ---
    if (widget.polygonToEdit != null) {
      final polygon = widget.polygonToEdit!;
      debugPrint('PolygonFormPage: Editando polígono con ID: ${polygon.id}');
      _nameController.text = polygon.name ?? '';
      _folioController.text = polygon.folio ?? '';
      _communityController.text = polygon.community ?? '';
      _predioNameController.text = polygon.predioName ?? '';
      _selectedPolygonType = PolygonTypeExtension.fromDisplayName(polygon.type ?? 'Otro');
      _selectedDate = polygon.date;
      // Si ya tiene hectáreas guardadas, las muestra
      _hectaresController.text = polygon.hectares?.toStringAsFixed(3) ?? '';
    } else {
      debugPrint('PolygonFormPage: Creando nuevo polígono.');
      // Si es un nuevo polígono, calcula el área automáticamente
      _calculateAndSetArea();
    }
  }

  // --- NUEVO MÉTODO: Calcular y establecer el área en hectáreas ---
  void _calculateAndSetArea() {
    if (widget.initialCoordinates.length >= 3) {
      final Polygon tempPolygon = Polygon(
        date: DateTime.now(), // La fecha no importa para el cálculo del área
        coordinates: widget.initialCoordinates,
      );
      final double area = tempPolygon.calculateAreaInHectares();
      _hectaresController.text = area.toStringAsFixed(3); // Formatear a 3 decimales
    } else {
      _hectaresController.text = '0.000'; // Menos de 3 vértices, área 0
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _folioController.dispose();
    _communityController.dispose();
    _predioNameController.dispose();
    _hectaresController.dispose();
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

  void _saveForm() {
    debugPrint('Intentando guardar/actualizar formulario de polígono...');
    if (_formKey.currentState!.validate()) {
      final Polygon polygonToSave = Polygon(
        id: widget.polygonToEdit?.id,
        date: _selectedDate,
        coordinates: widget.initialCoordinates,
        name: _nameController.text.isNotEmpty ? _nameController.text : null,
        folio: _folioController.text.isNotEmpty ? _folioController.text : null,
        community: _communityController.text.isNotEmpty ? _communityController.text : null,
        predioName: _predioNameController.text.isNotEmpty ? _predioNameController.text : null,
        hectares: double.tryParse(_hectaresController.text), // Guarda el valor (calculado o manual)
        type: _selectedPolygonType!.displayName,
      );

      debugPrint('PolygonFormPage: Polígono a guardar/actualizar con ID: ${polygonToSave.id}');

      if (widget.polygonToEdit == null) {
        debugPrint('PolygonFormPage: Despachando SavePolygon (nuevo).');
        context.read<PolygonFormBloc>().add(SavePolygon(polygonToSave));
      } else {
        debugPrint('PolygonFormPage: Despachando UpdatePolygon (edición).');
        context.read<PolygonFormBloc>().add(UpdatePolygon(polygonToSave));
      }
    } else {
      debugPrint('Validación del formulario fallida.');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.polygonToEdit == null ? 'Añadir Nuevo Polígono' : 'Editar Polígono'),
      ),
      body: BlocConsumer<PolygonFormBloc, PolygonFormState>(
        listener: (context, state) {
          if (state is PolygonFormSuccess) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(widget.polygonToEdit == null ? 'Polígono guardado exitosamente!' : 'Polígono actualizado exitosamente!')),
            );
            Navigator.of(context).pop();
          } else if (state is PolygonFormError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Error al guardar/actualizar polígono: ${state.message}')),
            );
          }
        },
        builder: (context, state) {
          final bool isSaving = state is PolygonFormSaving;

          return Stack(
            children: [
              SingleChildScrollView(
                padding: const EdgeInsets.all(16.0),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        'Vértices capturados: ${widget.initialCoordinates.length}',
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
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

                      DropdownButtonFormField<PolygonType>(
                        initialValue: _selectedPolygonType,
                        decoration: const InputDecoration(
                          labelText: 'Tipo de Polígono',
                          border: OutlineInputBorder(),
                          contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        ),
                        items: PolygonType.values.map((type) {
                          return DropdownMenuItem(
                            value: type,
                            child: Text(type.displayName),
                          );
                        }).toList(),
                        onChanged: (newValue) {
                          setState(() {
                            _selectedPolygonType = newValue;
                          });
                        },
                        validator: (value) {
                          if (value == null) {
                            return 'Por favor, selecciona un tipo de polígono';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 10),

                      TextFormField(
                        controller: _nameController,
                        decoration: const InputDecoration(
                          labelText: 'Nombre del Polígono',
                          border: OutlineInputBorder(),
                          contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Por favor, introduce un nombre';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 10),

                      TextFormField(
                        controller: _folioController,
                        decoration: const InputDecoration(
                          labelText: 'Folio',
                          border: OutlineInputBorder(),
                          contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        ),
                      ),
                      const SizedBox(height: 10),

                      TextFormField(
                        controller: _communityController,
                        decoration: const InputDecoration(
                          labelText: 'Comunidad',
                          border: OutlineInputBorder(),
                          contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        ),
                      ),
                      const SizedBox(height: 10),

                      TextFormField(
                        controller: _predioNameController,
                        decoration: const InputDecoration(
                          labelText: 'Nombre del Predio',
                          border: OutlineInputBorder(),
                          contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        ),
                      ),
                      const SizedBox(height: 10),

                      TextFormField(
                        controller: _hectaresController,
                        decoration: const InputDecoration(
                          labelText: 'Hectáreas (Área Calculada)',
                          border: OutlineInputBorder(),
                          contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        ),
                        keyboardType: TextInputType.number,
                        readOnly: true, // Hacer el campo de solo lectura
                        validator: (value) {
                          if (value != null && value.isNotEmpty) {
                            if (double.tryParse(value) == null) {
                              return 'Por favor, introduce un número válido';
                            }
                          }
                          return null;
                        },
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
                              : Text(widget.polygonToEdit == null ? 'Guardar Polígono' : 'Actualizar Polígono'),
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