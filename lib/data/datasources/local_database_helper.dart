import 'package:path/path.dart';
import 'package:app_gis_campo/domain/entities/point.dart';
import 'package:app_gis_campo/domain/entities/polygon.dart';
import 'package:flutter/foundation.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';


class LocalDatabaseHelper {
  static final LocalDatabaseHelper instance = LocalDatabaseHelper._privateConstructor();
  static Database? _database;

  LocalDatabaseHelper._privateConstructor();

  static Future<void> initDatabase() async {
    debugPrint('LocalDatabaseHelper: Iniciando configuración FFI/Web de la base de datos...');
    if (kIsWeb) {
      sqfliteFfiInit();
      debugPrint('LocalDatabaseHelper: sqfliteFfiInit() llamado para Web.');
    } else if (defaultTargetPlatform == TargetPlatform.windows ||
               defaultTargetPlatform == TargetPlatform.linux ||
               defaultTargetPlatform == TargetPlatform.macOS) {
      sqfliteFfiInit();
      debugPrint('LocalDatabaseHelper: sqfliteFfiInit() llamado para Desktop.');
    }
  }

  Future<Database> get database async {
    debugPrint('LocalDatabaseHelper: Obteniendo instancia de la base de datos...');
    if (_database != null) {
      debugPrint('LocalDatabaseHelper: Base de datos ya existe, retornando instancia.');
      return _database!;
    }
    debugPrint('LocalDatabaseHelper: Base de datos no existe, inicializando...');
    // Cambia el nombre de la base de datos para forzar una recreación de las tablas
    // Esto es necesario porque hemos agregado folio_referencia y supervisa_nombre.
    _database = await _initDB('gis_data_v5.db'); // <-- CAMBIO DE NOMBRE DE LA DB A V5
    debugPrint('LocalDatabaseHelper: Base de datos inicializada y obtenida.');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    debugPrint('LocalDatabaseHelper: Iniciando _initDB()...');
    String dbPath = await getDatabasesPath();
    String path = join(dbPath, filePath);
    debugPrint('LocalDatabaseHelper: Ruta de la base de datos a abrir: $path');

    try {
      final database = await openDatabase(
        path,
        version: 1,
        onCreate: _createDB,
      );
      debugPrint('LocalDatabaseHelper: Base de datos abierta exitosamente en: $path');
      return database;
    } catch (e, stackTrace) {
      debugPrint('LocalDatabaseHelper: ERROR al abrir la base de datos en $path: $e\n$stackTrace');
      throw Exception('Failed to open database: $e');
    }
  }

  Future _createDB(Database db, int version) async {
    debugPrint('LocalDatabaseHelper: INICIANDO CREACIÓN DE TABLAS...');
    const idType = 'INTEGER PRIMARY KEY AUTOINCREMENT';
    const textType = 'TEXT NOT NULL';
    const nullableTextType = 'TEXT';
    const realType = 'REAL';
    const integerType = 'INTEGER'; // Para años de construcción

    await db.execute('''
      CREATE TABLE points (
        id $idType,
        type $textType,
        date $textType,
        latitude $realType,
        longitude $realType,
        observations $nullableTextType,
        ref_point_name $nullableTextType,
        ref_coord_x $realType,
        ref_coord_y $realType,
        ref_distance $realType,
        years_of_construction $integerType,   -- NUEVO CAMPO
        other_type_description $nullableTextType, -- NUEVO CAMPO
        utm_x $realType,                      -- NUEVO CAMPO
        utm_y $realType,                      -- NUEVO CAMPO
        folio_referencia $nullableTextType,   -- NUEVO CAMPO
        supervisa_nombre $nullableTextType    -- NUEVO CAMPO
      )
    ''');
    debugPrint('LocalDatabaseHelper: Tabla "points" creada.');

    await db.execute('''
      CREATE TABLE polygons (
        id $idType,
        type $textType,
        date $textType,
        coordinates $textType,
        folio $nullableTextType, -- Cambiado a nullable
        name $nullableTextType,  -- Cambiado a nullable
        community $nullableTextType, -- Cambiado a nullable
        predio_name $nullableTextType,
        hectares $realType
      )
    ''');
    debugPrint('LocalDatabaseHelper: Tabla "polygons" creada.');
    debugPrint('LocalDatabaseHelper: CREACIÓN DE TABLAS FINALIZADA.');
  }

  // Métodos CRUD para Puntos
  Future<Point> createPoint(Point point) async {
    debugPrint('LocalDatabaseHelper: Creando punto en la DB...');
    final db = await instance.database;
    final id = await db.insert('points', point.toMap());
    debugPrint('LocalDatabaseHelper: Punto creado con ID: $id');
    return point.copyWith(id: id);
  }

  Future<List<Point>> getPoints() async {
    debugPrint('LocalDatabaseHelper: Buscando todos los puntos en la tabla...');
    final db = await instance.database;
    final orderBy = 'date ASC';
    final result = await db.query('points', orderBy: orderBy);
    debugPrint('LocalDatabaseHelper: Puntos encontrados: ${result.length}');
    return result.map((json) => Point.fromMap(json)).toList();
  }

  Future<Point> updatePoint(Point point) async {
    debugPrint('LocalDatabaseHelper: Actualizando punto en la DB con ID: ${point.id}...');
    final db = await instance.database;
    await db.update(
      'points',
      point.toMap(),
      where: 'id = ?',
      whereArgs: [point.id],
    );
    debugPrint('LocalDatabaseHelper: Punto actualizado con ID: ${point.id}');
    return point;
  }

  Future<void> deletePoint(int id) async {
    debugPrint('LocalDatabaseHelper: Eliminando punto de la DB con ID: $id...');
    final db = await instance.database;
    await db.delete(
      'points',
      where: 'id = ?',
      whereArgs: [id],
    );
    debugPrint('LocalDatabaseHelper: Punto eliminado con ID: $id');
  }

  // Métodos CRUD para Polígonos
  Future<Polygon> createPolygon(Polygon polygon) async {
    debugPrint('LocalDatabaseHelper: Creando polígono en la DB...');
    final db = await instance.database;
    final id = await db.insert('polygons', polygon.toMap());
    debugPrint('LocalDatabaseHelper: Polígono creado con ID: $id');
    return polygon.copyWith(id: id);
  }

  Future<List<Polygon>> getPolygons() async {
    debugPrint('LocalDatabaseHelper: Buscando todos los polígonos en la tabla...');
    final db = await instance.database;
    final orderBy = 'date ASC';
    final result = await db.query('polygons', orderBy: orderBy);
    debugPrint('LocalDatabaseHelper: Polígonos encontrados: ${result.length}');
    return result.map((json) => Polygon.fromMap(json)).toList();
  }

  Future<Polygon> updatePolygon(Polygon polygon) async {
    debugPrint('LocalDatabaseHelper: Actualizando polígono en la DB con ID: ${polygon.id}...');
    final db = await instance.database;
    await db.update(
      'polygons',
      polygon.toMap(),
      where: 'id = ?',
      whereArgs: [polygon.id],
    );
    debugPrint('LocalDatabaseHelper: Polígono actualizado con ID: ${polygon.id}');
    return polygon;
  }

  Future<void> deletePolygon(int id) async {
    debugPrint('LocalDatabaseHelper: Eliminando polígono de la DB con ID: $id...');
    final db = await instance.database;
    await db.delete(
      'polygons',
      where: 'id = ?',
      whereArgs: [id],
    );
    debugPrint('LocalDatabaseHelper: Polígono eliminado con ID: $id');
  }

  Future close() async {
    debugPrint('LocalDatabaseHelper: Cerrando la base de datos...');
    final db = await instance.database;
    await db.close();
    _database = null;
    debugPrint('LocalDatabaseHelper: Base de datos cerrada.');
  }
}