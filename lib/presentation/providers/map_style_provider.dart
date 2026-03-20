
import 'package:flutter/material.dart';

enum MapStyle { street, satellite }

class MapStyleProvider with ChangeNotifier {
  MapStyle _currentStyle = MapStyle.street;

  MapStyle get currentStyle => _currentStyle;

  String get tileUrl => _currentStyle == MapStyle.street
      ? 'https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png'
      : 'https://server.arcgisonline.com/ArcGIS/rest/services/World_Imagery/MapServer/tile/{z}/{y}/{x}';

  void setStyle(MapStyle style) {
    _currentStyle = style;
    notifyListeners();
  }
}
