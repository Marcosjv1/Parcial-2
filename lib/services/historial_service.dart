import 'dart:io';

import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';

class HistorialService {
  static const String nombreArchivo = 'historial.txt';

  static Future<File> _archivo() async {
    final carpeta = await getApplicationDocumentsDirectory();
    return File(join(carpeta.path, nombreArchivo));
  }

  static Future<void> registrar(String accion) async {
    try {
      final ahora = DateTime.now();
      String dos(int n) => n.toString().padLeft(2, '0');
      final fecha =
          '${dos(ahora.day)}/${dos(ahora.month)}/${ahora.year} ${dos(ahora.hour)}:${dos(ahora.minute)}';
      final archivo = await _archivo();
      await archivo.writeAsString('$fecha | $accion\n', mode: FileMode.append);
    } catch (_) {
      return;
    }
  }

  static Future<List<String>> leer() async {
    final archivo = await _archivo();
    if (!await archivo.exists()) return [];
    final lineas = await archivo.readAsLines();
    return lineas.where((l) => l.trim().isNotEmpty).toList().reversed.toList();
  }

  static Future<void> borrar() async {
    final archivo = await _archivo();
    if (await archivo.exists()) await archivo.delete();
  }
}
