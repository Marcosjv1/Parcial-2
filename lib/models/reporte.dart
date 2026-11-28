// dart:convert trae jsonEncode y jsonDecode para trabajar
import 'dart:convert';

// MODELO — La clase Reporte es "el molde" de un problema
// SOLID (S - Responsabilidad única)
class Reporte {
  // El "?" significa que puede ser null (vacío)
  int? id; // lo asigna SQLite automáticamente
  String tipo; // Bache, Luminaria apagada, Basura
  String descripcion; // lo que escribiste o dictaste
  String fecha; // la guardamos como texto, ej
  String estado; // 'Pendiente' o 'Resuelto'
  String? imagen; // ruta de la foto en el teléfono
  double? latitud; // coordenadas GPS de dónde está el problema
  double? longitud; // (pueden ser null si el GPS falló)

  // Campos nuevos del proyecto final
  int urgencia; // qué tan urgente es, de 1 (poco) a 5
  String? referencia; // referencia del lugar, ej
  bool peligroso; // ¿es peligroso?
  String? fechaVisto; // cuándo lo vio el usuario, ej
  bool enviado; // ¿ya se mandó al servidor web?
  int? servidorId; // el id que le dio PostgreSQL
  String? fotoUrl; // dirección de la foto en el servidor

  // Regla de negocio: la urgencia va de 1 a 5
  static const int urgenciaMinima = 1;
  static const int urgenciaMaxima = 5;

  // Los tipos de problema que se pueden reportar
  // SOLID (O - Abierto/cerrado)
  static const List<String> tipos = [
    'Bache',
    'Luminaria apagada',
    'Basura',
    'Fuga de agua',
    'Otro',
  ];

  // Constructor: así se crea un Reporte nuevo
  Reporte({
    this.id,
    required this.tipo,
    required this.descripcion,
    required this.fecha,
    this.estado = 'Pendiente', // todo reporte nuevo empieza pendiente
    this.imagen,
    this.latitud,
    this.longitud,
    this.urgencia = 3, // por defecto, urgencia media
    this.referencia,
    this.peligroso = false,
    this.fechaVisto,
    this.enviado = false,
    this.servidorId,
    this.fotoUrl,
  });

  // Texto de la urgencia para mostrarla en pantalla
  static String textoUrgencia(int nivel) {
    const textos = ['', 'Muy baja', 'Baja', 'Media', 'Alta', 'Muy alta'];
    return textos[nivel.clamp(1, 5)];
  }

  // Getter: un atajo para preguntar "¿ya está resuelto?" sin
  bool get resuelto => estado == 'Resuelto';

  // toMap: pasa el Reporte a un Map (clave: valor)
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

  // fromMap: lo contrario
  factory Reporte.fromMap(Map<String, dynamic> map) {
    return Reporte(
      id: map['id'] as int?, // "as" le dice a Dart de qué tipo es el dato
      tipo: map['tipo'] as String,
      descripcion: map['descripcion'] as String,
      fecha: map['fecha'] as String? ?? '',
      estado: map['estado'] as String? ?? 'Pendiente', // "??" = si viene null, usa 'Pendiente'
      imagen: map['imagen'] as String?,
      // "as num" acepta 21 o 21.04; luego lo pasamos a double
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

  // SQLite manda 1/0 y el servidor manda true/false
  static bool _aBool(dynamic valor) => valor == true || valor == 1;

  // toApi: el JSON que se le manda al servicio web (Node.js)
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

  // toJson / fromJson: lo mismo, pero en texto JSON
  String toJson() => jsonEncode(toMap()); // Map -> texto JSON

  // texto JSON -> Map -> Reporte
  factory Reporte.fromJson(String json) {
    return Reporte.fromMap(jsonDecode(json) as Map<String, dynamic>);
  }
}
