// todo-01-local-03: create a service that handle a database service
import 'package:sqflite/sqflite.dart';

import '../model/resto.dart';

class LocalDatabaseService {
  // todo-01-local-04: make a static value
  static const String _databaseName = 'resto-app.db';
  static const String _tableName = 'resto';
  static const int _version = 1;

  // todo-01-local-05: add a table to create a table
  Future<void> createTables(Database database) async {
    await database.execute("""CREATE TABLE $_tableName(
        id TEXT PRIMARY KEY,
        name TEXT,
        description TEXT,
        pictureId TEXT,
        city TEXT,
        rating DOUBLE,
        like INTEGER,
        image TEXT
      )
      """);
  }

  Future<Database> _initializeDb() async {
    return openDatabase(
      _databaseName,
      version: _version,
      onCreate: (Database database, int version) async {
        await createTables(database);
      },
    );
  }

  // todo-01-local-07: create new item
  // ignore: unused_element
  Future<int> insertItem(Resto resto) async {
    final db = await _initializeDb();

    final data = resto.toJson();
    final id = await db.insert(
      _tableName,
      data,
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
    return id;
  }

  Future<List<Resto>> getAllItems() async {
    final db = await _initializeDb();
    final results = await db.query(_tableName);

    return results.map((result) => Resto.fromJson(result)).toList();
  }

  // todo-01-local-09: get a single item by id
  Future<Resto?> getItemById(String id) async {
    final db = await _initializeDb();
    final results = await db.query(
      _tableName,
      where: "id = ?",
      whereArgs: [id],
      limit: 1,
    );

    return results.isEmpty ? null : Resto.fromJson(results.first);
  }

  // todo-01-local-10: delete an item by id
  Future<int> removeItem(String id) async {
    final db = await _initializeDb();

    final result = await db.delete(
      _tableName,
      where: "id = ?",
      whereArgs: [id],
    );
    return result;
  }
}
