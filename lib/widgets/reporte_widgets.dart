import 'dart:io';

import 'package:flutter/material.dart';

import '../models/reporte.dart';

IconData iconoDeTipo(String tipo) {
  switch (tipo) {
    case 'Bache':
      return Icons.warning_amber;
    case 'Luminaria apagada':
      return Icons.lightbulb_outline;
    case 'Basura':
      return Icons.delete_outline;
    case 'Fuga de agua':
      return Icons.water_drop_outlined;
    default:
      return Icons.report_problem_outlined;
  }
}

String imagenDeTipo(String tipo) {
  switch (tipo) {
    case 'Bache':
      return 'assets/images/tipos/bache.png';
    case 'Luminaria apagada':
      return 'assets/images/tipos/lampara.png';
    case 'Basura':
      return 'assets/images/tipos/basura.png';
    case 'Fuga de agua':
      return 'assets/images/tipos/fuga.png';
    default:
      return 'assets/images/tipos/otro.png';
  }
}

Color colorDeUrgencia(int nivel) {
  const colores = [
    Colors.grey,
    Color(0xFF43A047),
    Color(0xFF9CCC65),
    Color(0xFFFFB300),
    Color(0xFFF57C00),
    Color(0xFFE53935),
  ];
  return colores[nivel.clamp(1, 5)];
}

class EstadoChip extends StatelessWidget {
  const EstadoChip({super.key, required this.estado});

  final String estado;

  @override
  Widget build(BuildContext context) {
    final resuelto = estado == 'Resuelto';
    return Chip(
      label: Text(estado),
      avatar: Icon(
        resuelto ? Icons.check_circle : Icons.schedule,
        size: 18,
        color: resuelto ? Colors.green : Colors.orange,
      ),
      visualDensity: VisualDensity.compact,
    );
  }
}

class FotoReporte extends StatelessWidget {
  const FotoReporte({super.key, required this.reporte, required this.tamano});

  final Reporte reporte;
  final double tamano;

  @override
  Widget build(BuildContext context) {
    if (reporte.imagen == null) return _ilustracion();
    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: Image.file(
        File(reporte.imagen!),
        width: tamano,
        height: tamano,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stack) => _ilustracion(),
      ),
    );
  }

  Widget _ilustracion() {
    return Image.asset(imagenDeTipo(reporte.tipo), width: tamano, height: tamano);
  }
}
