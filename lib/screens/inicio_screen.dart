import 'package:flutter/material.dart';

import '../database/db_helper.dart';
import '../models/reporte.dart';
import '../widgets/reporte_widgets.dart';
import '../tema.dart';

class InicioScreen extends StatefulWidget {
  const InicioScreen({super.key});

  @override
  State<InicioScreen> createState() => _InicioScreenState();
}

class _InicioScreenState extends State<InicioScreen> {
  late Future<List<Reporte>> _reportes;

  @override
  void initState() {
    super.initState();
    _reportes = DBHelper.obtenerTodos();
  }

  void _recargar() {
    setState(() {
      _reportes = DBHelper.obtenerTodos();
    });
  }

  Future<void> _irANuevoReporte() async {
    await Navigator.pushNamed(context, '/nuevo');
    _recargar();
  }

  Future<void> _irA(String ruta) async {
    Navigator.pop(context);
    await Navigator.pushNamed(context, ruta);
    _recargar();
  }

  Future<void> _irADetalle(Reporte reporte) async {
    await Navigator.pushNamed(context, '/detalle', arguments: reporte);
    _recargar();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Mis reportes')),
      drawer: _menuLateral(),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _irANuevoReporte,
        icon: const Icon(Icons.add_a_photo),
        label: const Text('Reportar'),
      ),
      body: FutureBuilder<List<Reporte>>(
        future: _reportes,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Error al cargar: ${snapshot.error}'));
          }

          final reportes = snapshot.data ?? [];
          if (reportes.isEmpty) {
            return Padding(
              padding: const EdgeInsets.all(32),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Image.asset('assets/images/vacio.png', height: 160),
                  const SizedBox(height: 16),
                  Text(
                    'Aún no has reportado nada',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 16),
                  Text(
                    '¿Viste un bache, una lámpara apagada o basura?\n\n'
                    '1. Toca "Reportar"\n'
                    '2. Toma una foto y describe el problema\n'
                    '3. Envíalo: guardamos dónde está',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 16),
                  ),
                ],
              ),
            );
          }

          final pendientes = reportes.where((r) => !r.resuelto).length;

          return ListView.builder(
            padding: const EdgeInsets.only(bottom: 88),
            itemCount: reportes.length + 1,
            itemBuilder: (context, i) {
              if (i == 0) {
                return Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                  child: Text(
                    '${reportes.length} reporte(s) · $pendientes pendiente(s)\n'
                    'Toca uno para ver los detalles',
                    style: const TextStyle(color: Colors.grey),
                  ),
                );
              }
              final reporte = reportes[i - 1];
              return Card(
                child: ListTile(
                  leading: Hero(
                    tag: 'foto${reporte.id}',
                    child: FotoReporte(reporte: reporte, tamano: 56),
                  ),
                  title: Text(reporte.tipo),
                  subtitle: Text(
                    '${reporte.fecha}\n${reporte.descripcion}',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  isThreeLine: true,
                  trailing: EstadoChip(estado: reporte.estado),
                  onTap: () => _irADetalle(reporte),
                ),
              );
            },
          );
        },
      ),
    );
  }

  Widget _menuLateral() {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          const DrawerHeader(
            decoration: BoxDecoration(
              color: azulApp,
              image: DecorationImage(
                image: AssetImage('assets/images/fondo_menu.png'),
                fit: BoxFit.cover,
              ),
            ),
            child: Text(
              'ReportaCalle\nReporta problemas de tu ciudad',
              style: TextStyle(color: Colors.white, fontSize: 22),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.list),
            title: const Text('Mis reportes'),
            onTap: () => Navigator.pop(context),
          ),
          ListTile(
            leading: const Icon(Icons.add_a_photo),
            title: const Text('Nuevo reporte'),
            onTap: () {
              Navigator.pop(context);
              _irANuevoReporte();
            },
          ),
          ListTile(
            leading: const Icon(Icons.grid_view),
            title: const Text('Galería'),
            onTap: () => _irA('/galeria'),
          ),
          ListTile(
            leading: const Icon(Icons.cloud),
            title: const Text('Reportes de la ciudad'),
            onTap: () => _irA('/ciudad'),
          ),
          ListTile(
            leading: const Icon(Icons.slideshow),
            title: const Text('Cómo funciona'),
            onTap: () => _irA('/bienvenida'),
          ),
          ListTile(
            leading: const Icon(Icons.history),
            title: const Text('Historial'),
            onTap: () => _irA('/historial'),
          ),
          ListTile(
            leading: const Icon(Icons.logout),
            title: const Text('Cerrar sesión'),
            onTap: () {
              Navigator.pushNamedAndRemoveUntil(context, '/', (ruta) => false);
            },
          ),
          ListTile(
            leading: const Icon(Icons.info),
            title: const Text('Acerca de'),
            onTap: () {
              Navigator.pop(context);
              showAboutDialog(
                context: context,
                applicationName: 'ReportaCalle',
                applicationVersion: '2.0',
                applicationIcon:
                    Image.asset('assets/images/logo.png', width: 56, height: 56),
                children: const [
                  Text(
                    'Reporta baches, luminarias apagadas, basura y fugas '
                    'con foto, descripción por voz y ubicación GPS.',
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}
