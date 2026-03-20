import 'package:app_gis_campo/data/datasources/local_database_helper.dart';
import 'package:app_gis_campo/data/repositories/geometry_repository_impl.dart';
import 'package:app_gis_campo/data/services/kml_parser_service.dart';
import 'package:app_gis_campo/domain/usecases/add_point_usecase.dart';
import 'package:app_gis_campo/domain/usecases/add_polygon_usecase.dart';
import 'package:app_gis_campo/domain/usecases/delete_point_usecase.dart';
import 'package:app_gis_campo/domain/usecases/delete_polygon_usecase.dart';
import 'package:app_gis_campo/domain/usecases/get_all_geometries_usecase.dart';
import 'package:app_gis_campo/domain/usecases/get_nearest_point_usecase.dart';
import 'package:app_gis_campo/domain/usecases/load_kml_file_usecase.dart';
import 'package:app_gis_campo/domain/usecases/update_point_usecase.dart';
import 'package:app_gis_campo/domain/usecases/update_polygon_usecase.dart';
import 'package:app_gis_campo/presentation/bloc/geometry_list_bloc.dart';
import 'package:app_gis_campo/presentation/bloc/kml_loader_bloc.dart';
import 'package:app_gis_campo/presentation/bloc/map_bloc.dart';
import 'package:app_gis_campo/presentation/bloc/point_form_bloc.dart';
import 'package:app_gis_campo/presentation/bloc/polygon_form_bloc.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:app_gis_campo/presentation/providers/map_style_provider.dart';
import 'package:app_gis_campo/presentation/providers/theme_provider.dart';
import 'package:app_gis_campo/presentation/providers/coordinate_provider.dart';
import 'package:app_gis_campo/presentation/pages/home_page.dart';
import 'package:app_gis_campo/presentation/pages/geometry_list_page.dart';
import 'package:app_gis_campo/presentation/pages/credits_page.dart';
import 'package:app_gis_campo/presentation/pages/utilities_page.dart';

void main() {
  // Instanciación de dependencias
  final dbHelper = LocalDatabaseHelper.instance;
  final geometryRepository = GeometryRepositoryImpl(dbHelper);
  final kmlParserService = KmlParserService();

  // Instanciación de Casos de Uso
  final getAllGeometriesUseCase = GetAllGeometriesUseCase(geometryRepository);
  final addPointUseCase = AddPointUseCase(geometryRepository);
  final updatePointUseCase = UpdatePointUseCase(geometryRepository);
  final deletePointUseCase = DeletePointUseCase(geometryRepository);
  final addPolygonUseCase = AddPolygonUseCase(geometryRepository);
  final updatePolygonUseCase = UpdatePolygonUseCase(geometryRepository);
  final deletePolygonUseCase = DeletePolygonUseCase(geometryRepository);
  final getNearestPointUseCase = GetNearestPointUseCase(geometryRepository);
  final loadKmlFileUseCase = LoadKmlFileUseCase(kmlParserService);

  runApp(
    MultiProvider(
      providers: [
        // ChangeNotifierProviders
        ChangeNotifierProvider(create: (_) => MapStyleProvider()),
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
        ChangeNotifierProvider(create: (_) => CoordinateProvider()),

        // BlocProviders
        BlocProvider(
          create: (_) => MapBloc(
            getAllGeometriesUseCase: getAllGeometriesUseCase,
          )..add(const LoadGeometries()),
        ),
        BlocProvider(
          create: (_) => GeometryListBloc(
            getAllGeometriesUseCase: getAllGeometriesUseCase,
            deletePointUseCase: deletePointUseCase,
            deletePolygonUseCase: deletePolygonUseCase,
          )..add(LoadGeometryList()),
        ),
        BlocProvider(
          create: (_) => KmlLoaderBloc(
            loadKmlFileUseCase: loadKmlFileUseCase,
          ),
        ),
        BlocProvider(
          create: (_) => PointFormBloc(
            addPointUseCase: addPointUseCase,
            updatePointUseCase: updatePointUseCase,
            getNearestPointUseCase: getNearestPointUseCase,
          ),
        ),
        BlocProvider(
          create: (_) => PolygonFormBloc(
            addPolygonUseCase: addPolygonUseCase,
            updatePolygonUseCase: updatePolygonUseCase,
          ),
        ),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'App GIS Campo',
      theme: Provider.of<ThemeProvider>(context).themeData,
      initialRoute: '/',
      routes: {
        '/': (context) => const HomePage(),
        '/layers': (context) => const GeometryListPage(),
        '/settings': (context) => const UtilitiesPage(),
        '/about': (context) => const CreditsPage(),
      },
    );
  }
}