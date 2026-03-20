abstract class Geometry {
  final int? id; // El ID de la base de datos, puede ser nulo hasta que se guarde
  final String type; // 'Point' o 'Polygon'
  final DateTime date; // Fecha de captura

  Geometry({this.id, required this.type, required this.date});

  // Método abstracto para convertir a un mapa (para la base de datos)
  Map<String, dynamic> toMap();

  // Método abstracto para crear desde un mapa de la base de datos
  // factory Geometry.fromMap(Map<String, dynamic> map);
}