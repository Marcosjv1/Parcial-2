import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../database/db_helper.dart';
import '../models/reporte.dart';
import '../services/api_service.dart';
import '../services/historial_service.dart';
import '../widgets/reporte_widgets.dart';

class DetalleScreen extends StatelessWidget {
  const DetalleScreen({super.key});

  Future<void> _abrirMapa(BuildContext context, Reporte reporte) async {
    final url = Uri.parse(
      'https://www.google.com/maps/search/?api=1'
      '&query=${reporte.latitud},${reporte.longitud}',
    );
    try {
      await launchUrl(url, mode: LaunchMode.externalApplication);
    } catch (e) {
      if (!context.mounted) return;
      _mensaje(context, 'No se pudo abrir el mapa: $e');
    }
  }

  Future<void> _cambiarEstado(BuildContext context, Reporte reporte) async {
    final nuevo = reporte.resuelto ? 'Pendiente' : 'Resuelto';
    try {
      await DBHelper.actualizarEstado(reporte.id!, nuevo);
      await HistorialService.registrar('${reporte.tipo} marcado como $nuevo');
      var aviso = '';
      if (reporte.servidorId != null) {
        try {
          await ApiService.actualizarEstado(reporte.servidorId!, nuevo);
          await HistorialService.registrar('Estado actualizado en el servidor: $nuevo');
        } catch (e) {
          aviso = ' (no se pudo avisar al servidor)';
        }
      }
      if (!context.mounted) return;
      _mensaje(context, 'Marcado como $nuevo$aviso');
      Navigator.pop(context);
    } catch (e) {
      if (!context.mounted) return;
      _mensaje(context, 'Error al actualizar: $e');
    }
  }

  Future<void> _enviar(BuildContext context, Reporte reporte) async {
    try {
      final idServidor = await ApiService.enviarReporte(reporte);
      await DBHelper.marcarEnviado(reporte.id!, idServidor);
      await HistorialService.registrar(
          'Reporte enviado al servidor (id $idServidor)');
      if (!context.mounted) return;
      _mensaje(context, 'Enviado al servidor');
      Navigator.pop(context);
    } catch (e) {
      if (!context.mounted) return;
      _mensaje(context, e.toString().replaceFirst('Exception: ', ''));
    }
  }

  void _verJson(BuildContext context, Reporte reporte) {
    final json = const JsonEncoder.withIndent('  ').convert(reporte.toMap());
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Datos guardados (JSON)'),
        content: SingleChildScrollView(child: SelectableText(json)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cerrar'),
          ),
        ],
      ),
    );
  }

  Future<void> _eliminar(BuildContext context, Reporte reporte) async {
    try {
      await DBHelper.eliminar(reporte.id!);
      await HistorialService.registrar('Reporte eliminado: ${reporte.tipo}');
      if (!context.mounted) return;
      Navigator.pop(context);
    } catch (e) {
      if (!context.mounted) return;
      _mensaje(context, 'Error al eliminar: $e');
    }
  }

  void _mensaje(BuildContext context, String texto) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(texto)));
  }

  @override
  Widget build(BuildContext context) {
    final reporte = ModalRoute.of(context)!.settings.arguments as Reporte;

    return Scaffold(
      appBar: AppBar(
        title: Text(reporte.tipo),
        actions: [
          IconButton(
            tooltip: 'Ver datos en JSON',
            icon: const Icon(Icons.data_object),
            onPressed: () => _verJson(context, reporte),
          ),
          IconButton(
            tooltip: 'Eliminar',
            icon: const Icon(Icons.delete),
            onPressed: () => _eliminar(context, reporte),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Hero(
            tag: 'foto${reporte.id}',
            child: reporte.imagen != null
                ? FotoReporte(reporte: reporte, tamano: 320)
                : Icon(iconoDeTipo(reporte.tipo), size: 120),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              EstadoChip(estado: reporte.estado),
              const SizedBox(width: 12),
              Text(reporte.fecha, style: const TextStyle(color: Colors.grey)),
            ],
          ),
          const SizedBox(height: 16),
          const Text('Descripción',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          Text(reporte.descripcion, style: const TextStyle(fontSize: 18)),
          const SizedBox(height: 24),
          const Text('Detalles',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          Text(
            'Urgencia: ${reporte.urgencia} de 5 - ${Reporte.textoUrgencia(reporte.urgencia)}',
            style: TextStyle(
                fontWeight: FontWeight.bold, color: colorDeUrgencia(reporte.urgencia)),
          ),
          if (reporte.referencia != null) Text('Referencia: ${reporte.referencia}'),
          Text('¿Es peligroso?: ${reporte.peligroso ? 'Sí' : 'No'}'),
          if (reporte.fechaVisto != null) Text('Lo viste el: ${reporte.fechaVisto}'),
          const SizedBox(height: 24),
          const Text('Ubicación',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          if (reporte.latitud != null) ...[
            Text(
              'Coordenadas: ${reporte.latitud!.toStringAsFixed(5)}, '
              '${reporte.longitud!.toStringAsFixed(5)}',
            ),
            const SizedBox(height: 8),
            ElevatedButton.icon(
              onPressed: () => _abrirMapa(context, reporte),
              icon: const Icon(Icons.map),
              label: const Text('Ver en Google Maps'),
            ),
          ] else
            const Text('Este reporte no tiene ubicación'),
          const SizedBox(height: 24),
          const Text('¿Ya lo arreglaron?',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          FilledButton.icon(
            onPressed: () => _cambiarEstado(context, reporte),
            icon: Icon(reporte.resuelto ? Icons.undo : Icons.check),
            label: Text(
              reporte.resuelto ? 'Marcar como pendiente' : 'Marcar como resuelto',
            ),
          ),
          const SizedBox(height: 24),
          const Text('Servidor',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          if (reporte.enviado)
            const Row(children: [
              Icon(Icons.cloud_done, color: Colors.green),
              SizedBox(width: 8),
              Text('Ya está en el servidor'),
            ])
          else
            OutlinedButton.icon(
              onPressed: () => _enviar(context, reporte),
              icon: const Icon(Icons.cloud_upload),
              label: const Text('Enviar al servidor'),
            ),
        ],
      ),
    );
  }
}
