
import 'package:flutter/material.dart';

enum CoordinateFormat { latlon, utm }

class CoordinateProvider with ChangeNotifier {
  CoordinateFormat _format = CoordinateFormat.latlon;

  CoordinateFormat get format => _format;

  void setFormat(CoordinateFormat newFormat) {
    _format = newFormat;
    notifyListeners();
  }
}
