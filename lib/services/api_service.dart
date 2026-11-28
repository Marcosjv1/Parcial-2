import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../models/reporte.dart';

class ApiService {
  static const String urlBase = 'http://10.0.2.2:3000/api';

  static const Duration espera = Duration(seconds: 8);

  static Future<int> enviarReporte(Reporte reporte) async {
    try {
      final datos = reporte.toApi();
      if (reporte.imagen != null && File(reporte.imagen!).existsSync()) {
        datos['foto_base64'] = base64Encode(File(reporte.imagen!).readAsBytesSync());
      }
      final respuesta = await http
          .post(
            Uri.parse('$urlBase/reportes'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode(datos),
          )
          .timeout(espera);

      if (respuesta.statusCode != 201) {
        final cuerpo = jsonDecode(respuesta.body) as Map<String, dynamic>;
        throw Exception(cuerpo['error'] ?? 'Error ${respuesta.statusCode}');
      }
      final cuerpo = jsonDecode(respuesta.body) as Map<String, dynamic>;
      return cuerpo['id'] as int;
    } on Exception catch (e) {
      throw Exception(_mensaje(e));
    }
  }

  static Future<List<Reporte>> obtenerReportes() async {
    try {
      final respuesta =
          await http.get(Uri.parse('$urlBase/reportes')).timeout(espera);
      if (respuesta.statusCode != 200) {
        throw Exception('Error ${respuesta.statusCode} del servidor');
      }
      final lista = jsonDecode(respuesta.body) as List<dynamic>;
      return lista.map((fila) {
        final mapa = fila as Map<String, dynamic>;
        final r = Reporte.fromMap(mapa);
        if (mapa['tiene_foto'] == true) r.fotoUrl = '$urlBase/reportes/${r.id}/foto';
        return r;
      }).toList();
    } on Exception catch (e) {
      throw Exception(_mensaje(e));
    }
  }

  static Future<void> actualizarEstado(int servidorId, String estado) async {
    try {
      final respuesta = await http
          .put(
            Uri.parse('$urlBase/reportes/$servidorId/estado'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({'estado': estado}),
          )
          .timeout(espera);
      if (respuesta.statusCode != 200) {
        throw Exception('Error ${respuesta.statusCode} del servidor');
      }
    } on Exception catch (e) {
      throw Exception(_mensaje(e));
    }
  }

  static String _mensaje(Exception e) {
    final texto = e.toString();
    if (texto.contains('SocketException') ||
        texto.contains('Connection refused') ||
        texto.contains('TimeoutException') ||
        texto.contains('ClientException')) {
      return 'No se pudo conectar con el servidor. ¿Está prendido?';
    }
    return texto.replaceFirst('Exception: ', '');
  }
}
