import 'dart:io';

import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart';

class PrimerUsoService {
  static Future<File> _archivo() async {
    final carpeta = await getApplicationDocumentsDirectory();
    return File(join(carpeta.path, 'bienvenida_vista.txt'));
  }

  static Future<bool> yaVioBienvenida() async {
    try {
      return await (await _archivo()).exists();
    } catch (_) {
      return true;
    }
  }

  static Future<void> marcarVista() async {
    try {
      await (await _archivo()).writeAsString('visto');
    } catch (_) {
    }
  }
}
