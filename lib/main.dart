import 'package:flutter/material.dart';

import 'screens/bienvenida_screen.dart';
import 'screens/ciudad_screen.dart';
import 'screens/detalle_screen.dart';
import 'screens/galeria_screen.dart';
import 'screens/historial_screen.dart';
import 'screens/inicio_screen.dart';
import 'screens/login_screen.dart';
import 'screens/nuevo_reporte_screen.dart';
import 'tema.dart';

void main() {
  runApp(const MiApp());
}

class MiApp extends StatelessWidget {
  const MiApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ReportaCalle',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: azulApp,
        useMaterial3: true,
        scaffoldBackgroundColor: azulClaro,
        appBarTheme: const AppBarTheme(
          backgroundColor: azulApp,
          foregroundColor: Colors.white,
        ),
        floatingActionButtonTheme: const FloatingActionButtonThemeData(
          backgroundColor: azulApp,
          foregroundColor: Colors.white,
        ),
        drawerTheme: const DrawerThemeData(backgroundColor: azulClaro),
        inputDecorationTheme: const InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
        ),
      ),
      initialRoute: '/',
      routes: {
        '/': (context) => const LoginScreen(),
        '/inicio': (context) => const InicioScreen(),
        '/nuevo': (context) => const NuevoReporteScreen(),
        '/detalle': (context) => const DetalleScreen(),
        '/galeria': (context) => const GaleriaScreen(),
        '/ciudad': (context) => const CiudadScreen(),
        '/historial': (context) => const HistorialScreen(),
        '/bienvenida': (context) => const BienvenidaScreen(),
      },
    );
  }
}
