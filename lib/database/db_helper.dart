// path nos ayuda a armar la ruta del archivo de la base
import 'package:path/path.dart';
// sqflite es el paquete para usar SQLite en Flutter
import 'package:sqflite/sqflite.dart';

// Necesitamos el modelo para convertir filas <-> objetos
import '../models/reporte.dart';

// BASE DE DATOS — DBHelper es el único que habla con SQLite
// SOLID (S): DBHelper solo se encarga de SQLite
class DBHelper {
  // Aquí guardamos la conexión abierta
  static Database? _db;

  // Abre la base de datos
  static Future<Database> obtenerDB() async {
    if (_db != null) return _db!; // si ya estaba abierta

    // getDatabasesPath()
    final ruta = join(await getDatabasesPath(), 'reportes.db');
    _db = await openDatabase(
      ruta,
      // Versión 3: el proyecto final agregó columnas nuevas
      version: 3,
      // onCreate solo se ejecuta la PRIMERA vez
      onCreate: (db, version) async {
        // SQL normal para crear la tabla
        await db.execute('''
          CREATE TABLE reportes(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            tipo TEXT,
            descripcion TEXT,
            fecha TEXT,
            estado TEXT,
            imagen TEXT,
            latitud REAL,
            longitud REAL,
            urgencia INTEGER DEFAULT 3,
            referencia TEXT,
            peligroso INTEGER DEFAULT 0,
            fecha_visto TEXT,
            enviado INTEGER DEFAULT 0,
            servidor_id INTEGER
          )
        ''');
      },
      // onUpgrade: si la app ya tenía la base vieja (versión 1)
      onUpgrade: (db, versionVieja, versionNueva) async {
        if (versionVieja < 2) {
          await db.execute('ALTER TABLE reportes ADD COLUMN peligroso INTEGER DEFAULT 0');
          await db.execute('ALTER TABLE reportes ADD COLUMN fecha_visto TEXT');
          await db.execute('ALTER TABLE reportes ADD COLUMN enviado INTEGER DEFAULT 0');
        }
        if (versionVieja < 3) {
          await db.execute('ALTER TABLE reportes ADD COLUMN urgencia INTEGER DEFAULT 3');
          await db.execute('ALTER TABLE reportes ADD COLUMN referencia TEXT');
          await db.execute('ALTER TABLE reportes ADD COLUMN servidor_id INTEGER');
        }
      },
    );
    return _db!; // el "!" le asegura a Dart que ya no es null
  }

  // INSERT: agrega una fila nueva con los datos del reporte
  static Future<int> insertar(Reporte reporte) async {
    final db = await obtenerDB();
    return await db.insert('reportes', reporte.toMap());
  }

  // SELECT: trae todos los reportes
  static Future<List<Reporte>> obtenerTodos() async {
    final db = await obtenerDB();
    // orderBy 'id DESC' = ordenar por id de mayor a menor
    final filas = await db.query('reportes', orderBy: 'id DESC');
    // .map recorre cada fila y la convierte
    return filas.map((fila) => Reporte.fromMap(fila)).toList();
  }

  // UPDATE: cambia el estado de un reporte (ej
  static Future<void> actualizarEstado(int id, String estado) async {
    final db = await obtenerDB();
    await db.update(
      'reportes',
      {'estado': estado}, // solo cambiamos esta columna
      where: 'id = ?', // solo la fila con ese id
      whereArgs: [id], // el valor que reemplaza al "?"
    );
  }

  // UPDATE: marca que el reporte ya se mandó al servidor web
  static Future<void> marcarEnviado(int id, int servidorId) async {
    final db = await obtenerDB();
    await db.update('reportes', {'enviado': 1, 'servidor_id': servidorId},
        where: 'id = ?', whereArgs: [id]);
  }

  // DELETE: borra la fila cuyo id coincida
  static Future<void> eliminar(int id) async {
    final db = await obtenerDB();
    await db.delete('reportes', where: 'id = ?', whereArgs: [id]);
  }
}
