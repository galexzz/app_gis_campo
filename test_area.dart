import 'package:geodesy/geodesy.dart';
import 'package:flutter/foundation.dart';

void main() {
  final geodesy = Geodesy();
  
  // A square polygon
  List<LatLng> polygon = [
    LatLng(0.0, 0.0),
    LatLng(0.0, 1.0),
    LatLng(1.0, 1.0),
    LatLng(1.0, 0.0),
  ];
  
  debugPrint("Area open: ${geodesy.calculatePolygonArea(polygon)}");
  
  // Closed square polygon
  List<LatLng> polygonClosed = [
    LatLng(0.0, 0.0),
    LatLng(0.0, 1.0),
    LatLng(1.0, 1.0),
    LatLng(1.0, 0.0),
    LatLng(0.0, 0.0),
  ];
  
  debugPrint("Area closed: ${geodesy.calculatePolygonArea(polygonClosed)}");
}
