import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';

class PermisosService {
  static Future<bool> pedir(
    BuildContext context,
    Permission permiso,
    String nombre,
  ) async {
    final estado = await permiso.request();
    if (estado.isGranted || estado.isLimited) return true;
    if (!context.mounted) return false;

    if (estado.isPermanentlyDenied) {
      final abrir = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text('Permiso de $nombre bloqueado'),
          content: Text(
            'Para usar $nombre, actívalo en los Ajustes del teléfono.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Abrir ajustes'),
            ),
          ],
        ),
      );
      if (abrir == true) await openAppSettings();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Necesitas dar permiso de $nombre')),
      );
    }
    return false;
  }
}
