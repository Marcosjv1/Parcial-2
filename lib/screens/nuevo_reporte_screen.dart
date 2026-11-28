import 'dart:io';

import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';

import '../database/db_helper.dart';
import '../models/reporte.dart';
import '../services/api_service.dart';
import '../services/camara_service.dart';
import '../services/historial_service.dart';
import '../services/permisos_service.dart';
import '../services/ubicacion_service.dart';
import '../services/voz_service.dart';
import '../tema.dart';
import '../widgets/reporte_widgets.dart';

class NuevoReporteScreen extends StatefulWidget {
  const NuevoReporteScreen({super.key});

  @override
  State<NuevoReporteScreen> createState() => _NuevoReporteScreenState();
}

class _NuevoReporteScreenState extends State<NuevoReporteScreen> {
  final _descripcionController = TextEditingController();
  final _voz = VozService();
  final _referenciaController = TextEditingController();
  double _urgencia = 3;

  String _tipo = Reporte.tipos.first;
  String? _imagen;
  bool _escuchando = false;
  bool _guardando = false;
  String _estado = '';
  bool _peligroso = false;
  DateTime _fechaVisto = DateTime.now();

  @override
  void dispose() {
    _descripcionController.dispose();
    _referenciaController.dispose();
    super.dispose();
  }

  Future<void> _tomarFoto() async {
    final permitido =
        await PermisosService.pedir(context, Permission.camera, 'la cámara');
    if (!permitido) return;
    try {
      final ruta = await CamaraService.tomarFoto();
      if (ruta != null) setState(() => _imagen = ruta);
    } catch (e) {
      _mostrarMensaje('Error con la cámara: $e');
    }
  }

  Future<void> _elegirDeGaleria() async {
    try {
      final ruta = await CamaraService.elegirDeGaleria();
      if (ruta != null) setState(() => _imagen = ruta);
    } catch (e) {
      _mostrarMensaje('Error con la galería: $e');
    }
  }

  Future<void> _dictar() async {
    if (_escuchando) {
      await _voz.detener();
      setState(() => _escuchando = false);
      return;
    }

    final conPermiso = await PermisosService.pedir(
        context, Permission.microphone, 'el micrófono');
    if (!conPermiso) return;

    try {
      final permitido = await _voz.iniciar(alTerminar: () {
        if (mounted) setState(() => _escuchando = false);
      });
      if (!permitido) {
        _mostrarMensaje('No hay permiso para usar el micrófono');
        return;
      }

      final textoAnterior = _descripcionController.text;
      setState(() => _escuchando = true);

      await _voz.escuchar((textoDictado) {
        _descripcionController.text = '$textoAnterior $textoDictado'.trim();
      });
    } catch (e) {
      if (mounted) setState(() => _escuchando = false);
      _mostrarMensaje('Error con el micrófono: $e');
    }
  }

  Future<void> _elegirFecha() async {
    final hoy = DateTime.now();
    final elegida = await showDatePicker(
      context: context,
      initialDate: _fechaVisto,
      firstDate: DateTime(hoy.year - 1, hoy.month, hoy.day),
      lastDate: hoy,
      helpText: '¿Cuándo lo viste?',
    );
    if (elegida != null) setState(() => _fechaVisto = elegida);
  }

  String _fechaIso(DateTime f) =>
      '${f.year}-${f.month.toString().padLeft(2, '0')}-${f.day.toString().padLeft(2, '0')}';

  Future<void> _guardar() async {
    if (_descripcionController.text.trim().isEmpty) {
      _mostrarMensaje('Escribe o dicta qué problema viste');
      return;
    }
    if (_escuchando) {
      await _voz.detener();
      setState(() => _escuchando = false);
    }
    if (!mounted) return;

    double? latitud;
    double? longitud;
    final conPermiso = await PermisosService.pedir(
        context, Permission.locationWhenInUse, 'la ubicación');

    setState(() {
      _guardando = true;
      _estado = 'Obteniendo tu ubicación GPS...';
    });
    if (conPermiso) {
      try {
        final posicion = await UbicacionService.obtenerUbicacion();
        latitud = posicion.latitude;
        longitud = posicion.longitude;
      } catch (e) {
        _mostrarMensaje('Se guardará sin ubicación: $e');
      }
    } else {
      _mostrarMensaje('Se guardará sin ubicación');
    }
    if (mounted) setState(() => _estado = 'Guardando...');

    try {
      final ahora = DateTime.now();
      final minutos = ahora.minute.toString().padLeft(2, '0');
      final reporte = Reporte(
        tipo: _tipo,
        descripcion: _descripcionController.text.trim(),
        fecha: '${ahora.day}/${ahora.month}/${ahora.year} ${ahora.hour}:$minutos',
        imagen: _imagen,
        latitud: latitud,
        longitud: longitud,
        urgencia: _urgencia.round(),
        referencia: _referenciaController.text.trim().isEmpty
            ? null
            : _referenciaController.text.trim(),
        peligroso: _peligroso,
        fechaVisto: _fechaIso(_fechaVisto),
      );
      final idLocal = await DBHelper.insertar(reporte);
      await HistorialService.registrar('Reporte guardado: $_tipo');

      if (mounted) setState(() => _estado = 'Enviando al servidor...');
      try {
        final idServidor = await ApiService.enviarReporte(reporte);
        await DBHelper.marcarEnviado(idLocal, idServidor);
        await HistorialService.registrar(
            'Reporte enviado al servidor (id $idServidor)');
        _mostrarMensaje('Reporte guardado y enviado al servidor');
      } catch (e) {
        _mostrarMensaje(
            'Guardado en el teléfono. ${e.toString().replaceFirst('Exception: ', '')}');
      }

      if (!mounted) return;
      Navigator.pop(context);
    } catch (e) {
      _mostrarMensaje('Error al guardar: $e');
    } finally {
      if (mounted) setState(() => _guardando = false);
    }
  }

  Widget _tarjetaTipo(String tipo) {
    final elegido = tipo == _tipo;
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: () => setState(() => _tipo = tipo),
      child: Container(
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          color: elegido ? Colors.white : Colors.white54,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
              color: elegido ? azulApp : Colors.transparent, width: 3),
        ),
        child: Column(
          children: [
            Expanded(child: Image.asset(imagenDeTipo(tipo))),
            const SizedBox(height: 4),
            Text(
              tipo,
              textAlign: TextAlign.center,
              style: TextStyle(
                  fontSize: 12,
                  fontWeight: elegido ? FontWeight.bold : FontWeight.normal),
            ),
          ],
        ),
      ),
    );
  }

  Widget _paso(int numero, String titulo, String ayuda) {
    return Padding(
      padding: const EdgeInsets.only(top: 20, bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(radius: 14, child: Text('$numero')),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  titulo,
                  style: const TextStyle(
                      fontSize: 16, fontWeight: FontWeight.bold),
                ),
                Text(ayuda, style: const TextStyle(color: Colors.grey)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _mostrarMensaje(String mensaje) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(mensaje)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Nuevo reporte')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
        children: [
          _paso(1, 'Toma una foto del problema',
              'Opcional, pero ayuda a que lo arreglen más rápido'),
          if (_imagen != null)
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.file(File(_imagen!), height: 200, fit: BoxFit.cover),
            )
          else
            Container(
              height: 200,
              color: Colors.grey[300],
              child: const Icon(Icons.add_a_photo, size: 80, color: Colors.grey),
            ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _tomarFoto,
                  icon: const Icon(Icons.camera_alt),
                  label: const Text('Cámara'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _elegirDeGaleria,
                  icon: const Icon(Icons.photo_library),
                  label: const Text('Galería'),
                ),
              ),
            ],
          ),
          _paso(2, '¿Qué tipo de problema es?', 'Toca la imagen que más se parezca'),
          GridView.count(
            crossAxisCount: 3,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 8,
            crossAxisSpacing: 8,
            childAspectRatio: 0.85,
            children: Reporte.tipos.map(_tarjetaTipo).toList(),
          ),
          _paso(3, 'Describe lo que pasa',
              'Escríbelo o toca "Dictar con voz" y habla'),
          TextField(
            controller: _descripcionController,
            maxLines: 5,
            decoration: const InputDecoration(
              labelText: 'Descripción',
              hintText: 'Ej. Bache grande frente a la tienda, ya rompió una llanta',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 8),
          ElevatedButton.icon(
            onPressed: _dictar,
            icon: Icon(_escuchando ? Icons.stop : Icons.mic),
            label: Text(_escuchando ? 'Detener' : 'Dictar con voz'),
            style: ElevatedButton.styleFrom(
              backgroundColor: _escuchando ? Colors.red : null,
              foregroundColor: _escuchando ? Colors.white : null,
            ),
          ),
          _paso(4, 'Algunos detalles', 'Ayudan a saber qué tan urgente es'),
          Card(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Urgencia: ${_urgencia.round()} - ${Reporte.textoUrgencia(_urgencia.round())}',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: colorDeUrgencia(_urgencia.round()),
                    ),
                  ),
                  Slider(
                    value: _urgencia,
                    min: Reporte.urgenciaMinima.toDouble(),
                    max: Reporte.urgenciaMaxima.toDouble(),
                    divisions: 4,
                    activeColor: colorDeUrgencia(_urgencia.round()),
                    onChanged: (valor) => setState(() => _urgencia = valor),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _referenciaController,
            maxLength: 80,
            decoration: const InputDecoration(
              labelText: 'Referencia del lugar (opcional)',
              hintText: 'Ej. frente a la tienda, junto al parque',
              prefixIcon: Icon(Icons.place_outlined),
              border: OutlineInputBorder(),
            ),
          ),
          Card(
            child: SwitchListTile(
              title: const Text('¿Es peligroso?'),
              subtitle: const Text('Puede causar un accidente'),
              value: _peligroso,
              onChanged: (valor) => setState(() => _peligroso = valor),
            ),
          ),
          Card(
            child: ListTile(
              leading: const Icon(Icons.calendar_month, color: azulApp),
              title: const Text('¿Cuándo lo viste?'),
              subtitle: Text(
                  '${_fechaVisto.day}/${_fechaVisto.month}/${_fechaVisto.year}'),
              trailing: const Icon(Icons.edit_calendar),
              onTap: _elegirFecha,
            ),
          ),
          const SizedBox(height: 24),
          Card(
            child: ListTile(
              leading: const Icon(Icons.my_location, color: azulApp),
              title: const Text('Tu ubicación se guarda sola'),
              subtitle: const Text(
                'Al enviar, tomamos tu ubicación GPS para saber dónde está el problema.',
              ),
            ),
          ),
          const SizedBox(height: 16),
          if (_guardando)
            Column(
              children: [
                const CircularProgressIndicator(),
                const SizedBox(height: 8),
                Text(_estado),
              ],
            )
          else
            FilledButton.icon(
              onPressed: _guardar,
              icon: const Icon(Icons.send),
              label: const Text('Enviar reporte'),
            ),
        ],
      ),
    );
  }
}
