import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../models/reporte.dart';

class DBHelper {
  static Database? _db;

  static Future<Database> obtenerDB() async {
    if (_db != null) return _db!;

    final ruta = join(await getDatabasesPath(), 'reportes.db');
    _db = await openDatabase(
      ruta,
      version: 3,
      onCreate: (db, version) async {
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
    return _db!;
  }

  static Future<int> insertar(Reporte reporte) async {
    final db = await obtenerDB();
    return await db.insert('reportes', reporte.toMap());
  }

  static Future<List<Reporte>> obtenerTodos() async {
    final db = await obtenerDB();
    final filas = await db.query('reportes', orderBy: 'id DESC');
    return filas.map((fila) => Reporte.fromMap(fila)).toList();
  }

  static Future<void> actualizarEstado(int id, String estado) async {
    final db = await obtenerDB();
    await db.update(
      'reportes',
      {'estado': estado},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  static Future<void> marcarEnviado(int id, int servidorId) async {
    final db = await obtenerDB();
    await db.update('reportes', {'enviado': 1, 'servidor_id': servidorId},
        where: 'id = ?', whereArgs: [id]);
  }

  static Future<void> eliminar(int id) async {
    final db = await obtenerDB();
    await db.delete('reportes', where: 'id = ?', whereArgs: [id]);
  }
}
