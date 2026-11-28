// Importamos Material, que trae todos los widgets visuales
import 'package:flutter/material.dart';

// Importamos las 4 pantallas de la app para poder
import 'screens/bienvenida_screen.dart';
import 'screens/ciudad_screen.dart';
import 'screens/detalle_screen.dart';
import 'screens/galeria_screen.dart';
import 'screens/historial_screen.dart';
import 'screens/inicio_screen.dart';
import 'screens/login_screen.dart';
import 'screens/nuevo_reporte_screen.dart';
// Aquí están los colores azules que usa toda la app
import 'tema.dart';

// main.dart — Aquí arranca TODO
void main() {
  // runApp recibe el widget principal y lo pone en la pantalla
  runApp(const MiApp());
}

// MiApp es StatelessWidget porque no cambia nunca
class MiApp extends StatelessWidget {
  const MiApp({super.key});

  // build() es el método que "dibuja" el widget
  @override
  Widget build(BuildContext context) {
    // MaterialApp es la base de cualquier app con diseño
    return MaterialApp(
      title: 'ReportaCalle', // nombre que usa Android en la lista de apps
      debugShowCheckedModeBanner: false, // quita la etiqueta roja de "DEBUG
      // Tema: aquí se define el color de toda la app de una sola
      theme: ThemeData(
        colorSchemeSeed: azulApp, // a partir de este azul Flutter saca
        useMaterial3: true, // usamos la versión nueva de Material
        scaffoldBackgroundColor: azulClaro, // fondo azul claro en vez de blanco
        appBarTheme: const AppBarTheme(
          backgroundColor: azulApp, // barra de arriba azul fuerte
          foregroundColor: Colors.white, // título e íconos en blanco
        ),
        // El botón flotante
        floatingActionButtonTheme: const FloatingActionButtonThemeData(
          backgroundColor: azulApp,
          foregroundColor: Colors.white,
        ),
        drawerTheme: const DrawerThemeData(backgroundColor: azulClaro), // menú lateral azulito
        // Campos de texto con fondo blanco para que resalten sobre
        inputDecorationTheme: const InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
        ),
      ),
      // Rutas con nombre: cada pantalla tiene un "nombre
      initialRoute: '/',
      routes: {
        '/': (context) => const LoginScreen(), // pantalla 1: huella
        '/inicio': (context) => const InicioScreen(), // pantalla 2: lista de reportes
        '/nuevo': (context) => const NuevoReporteScreen(), // pantalla 3: formulario
        '/detalle': (context) => const DetalleScreen(), // pantalla 4: ver un reporte
        '/galeria': (context) => const GaleriaScreen(), // cuadrícula de reportes
        '/ciudad': (context) => const CiudadScreen(), // reportes del servidor web
        '/historial': (context) => const HistorialScreen(), // archivo plano
        '/bienvenida': (context) => const BienvenidaScreen(), // carrusel de imágenes
      },
    );
  }
}
