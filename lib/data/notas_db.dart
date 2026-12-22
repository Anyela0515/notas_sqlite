import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../models/nota.dart';

class NotasDb {
  static Database? _db;

  // Abre la base una sola vez y luego reutiliza la misma conexión.
  static Future<Database> get database async {
    return _db ??= await openDatabase(
      join(await getDatabasesPath(), 'notas.db'),
      version: 1,
      // onCreate solo se ejecuta la primera vez, cuando la base no existe.
      onCreate: (db, version) {
        return db.execute('''
          CREATE TABLE notas(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            titulo TEXT NOT NULL,
            contenido TEXT NOT NULL,
            fecha INTEGER NOT NULL,
            importante INTEGER NOT NULL DEFAULT 0
          )
        ''');
      },
    );
  }

  // CREAR
  static Future<int> crear(Nota nota) async {
    final db = await database;
    return db.insert('notas', nota.toMap());
  }

  // LISTAR (y buscar con LIKE si se escribe un texto)
  static Future<List<Nota>> listar([String busqueda = '']) async {
    final db = await database;
    final filas = await db.query(
      'notas',
      where: busqueda.isEmpty ? null : 'titulo LIKE ? OR contenido LIKE ?',
      whereArgs: busqueda.isEmpty ? null : ['%$busqueda%', '%$busqueda%'],
      orderBy: 'fecha DESC',
    );
    return filas.map(Nota.fromMap).toList();
  }

  // EDITAR
  static Future<int> editar(Nota nota) async {
    final db = await database;
    return db.update(
      'notas',
      nota.toMap(),
      where: 'id = ?',
      whereArgs: [nota.id],
    );
  }

  // BORRAR
  static Future<int> borrar(int id) async {
    final db = await database;
    return db.delete('notas', where: 'id = ?', whereArgs: [id]);
  }
}
