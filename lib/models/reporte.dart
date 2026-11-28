import 'dart:convert';

class Reporte {
  int? id;
  String tipo;
  String descripcion;
  String fecha;
  String estado;
  String? imagen;
  double? latitud;
  double? longitud;

  int urgencia;
  String? referencia;
  bool peligroso;
  String? fechaVisto;
  bool enviado;
  int? servidorId;
  String? fotoUrl;

  static const int urgenciaMinima = 1;
  static const int urgenciaMaxima = 5;

  static const List<String> tipos = [
    'Bache',
    'Luminaria apagada',
    'Basura',
    'Fuga de agua',
    'Otro',
  ];

  Reporte({
    this.id,
    required this.tipo,
    required this.descripcion,
    required this.fecha,
    this.estado = 'Pendiente',
    this.imagen,
    this.latitud,
    this.longitud,
    this.urgencia = 3,
    this.referencia,
    this.peligroso = false,
    this.fechaVisto,
    this.enviado = false,
    this.servidorId,
    this.fotoUrl,
  });

  static String textoUrgencia(int nivel) {
    const textos = ['', 'Muy baja', 'Baja', 'Media', 'Alta', 'Muy alta'];
    return textos[nivel.clamp(1, 5)];
  }

  bool get resuelto => estado == 'Resuelto';

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'tipo': tipo,
      'descripcion': descripcion,
      'fecha': fecha,
      'estado': estado,
      'imagen': imagen,
      'latitud': latitud,
      'longitud': longitud,
      'urgencia': urgencia,
      'referencia': referencia,
      'peligroso': peligroso ? 1 : 0,
      'fecha_visto': fechaVisto,
      'enviado': enviado ? 1 : 0,
      'servidor_id': servidorId,
    };
  }

  factory Reporte.fromMap(Map<String, dynamic> map) {
    return Reporte(
      id: map['id'] as int?,
      tipo: map['tipo'] as String,
      descripcion: map['descripcion'] as String,
      fecha: map['fecha'] as String? ?? '',
      estado: map['estado'] as String? ?? 'Pendiente',
      imagen: map['imagen'] as String?,
      latitud: (map['latitud'] as num?)?.toDouble(),
      longitud: (map['longitud'] as num?)?.toDouble(),
      urgencia: (map['urgencia'] as num?)?.toInt() ?? 3,
      referencia: map['referencia'] as String?,
      peligroso: _aBool(map['peligroso']),
      fechaVisto: map['fecha_visto'] as String?,
      enviado: _aBool(map['enviado']),
      servidorId: (map['servidor_id'] as num?)?.toInt(),
    );
  }

  static bool _aBool(dynamic valor) => valor == true || valor == 1;

  Map<String, dynamic> toApi() {
    return {
      'tipo': tipo,
      'descripcion': descripcion,
      'fecha': fecha,
      'estado': estado,
      'latitud': latitud,
      'longitud': longitud,
      'urgencia': urgencia,
      'referencia': referencia,
      'peligroso': peligroso,
      'fecha_visto': fechaVisto,
    };
  }

  String toJson() => jsonEncode(toMap());

  factory Reporte.fromJson(String json) {
    return Reporte.fromMap(jsonDecode(json) as Map<String, dynamic>);
  }
}
