import 'dart:io';

import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';

class CamaraService {
  static final ImagePicker _picker = ImagePicker();

  static Future<String?> tomarFoto() {
    return _obtenerImagen(ImageSource.camera);
  }

  static Future<String?> elegirDeGaleria() {
    return _obtenerImagen(ImageSource.gallery);
  }

  static Future<String?> _obtenerImagen(ImageSource origen) async {
    final XFile? foto = await _picker.pickImage(
      source: origen,
      imageQuality: 80,
    );
    if (foto == null) return null;

    final carpeta = await getApplicationDocumentsDirectory();
    final nombre = 'foto_${DateTime.now().millisecondsSinceEpoch}.jpg';
    final nuevaRuta = join(carpeta.path, nombre);
    await File(foto.path).copy(nuevaRuta);
    return nuevaRuta;
  }
}
