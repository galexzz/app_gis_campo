import 'package:flutter/material.dart';
import 'package:app_gis_campo/presentation/pages/home_page.dart';

class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  @override
  void initState() {
    super.initState();
    // Navegar a HomePage después de 15 segundos
    Future.delayed(const Duration(seconds: 15), () {
      if (mounted) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => const HomePage()),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white, // Puedes cambiar el color de fondo si lo deseas
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // El logo o imagen que pusiste en assets
            Image.asset(
              'assets/logo.png',
              width: 300, 
              fit: BoxFit.contain,
              errorBuilder: (context, error, stackTrace) {
                return const Text('Error cargando la imagen');
              },
            ),
            const SizedBox(height: 30),
            // Un indicador de carga opcional
            const CircularProgressIndicator(),
            const SizedBox(height: 20),
            const Text(
              'Cargando mapas y configuraciones...',
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
