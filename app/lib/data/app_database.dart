import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// Small embedded SQLite database used by the app.
///
/// On desktop we use the FFI implementation (`sqflite_common_ffi`), so the
/// same code runs on Linux, Windows and macOS without a device.
class AppDatabase {
  AppDatabase._(this.db, [this._temporaryDirectory]);

  final Database db;
  final Directory? _temporaryDirectory;

  static const fileName = 'ipv.sqlite';
  static const _version = 1;

  /// Opens (and creates if needed) the persistent database file.
  static Future<AppDatabase> open({String? path}) async {
    sqfliteFfiInit();
    final dbPath =
        path ?? p.join((await getApplicationSupportDirectory()).path, fileName);
    final db = await databaseFactoryFfi.openDatabase(
      dbPath,
      options: OpenDatabaseOptions(version: _version, onCreate: _createSchema),
    );
    return AppDatabase._(db);
  }

  /// Isolated database for the tests.
  ///
  /// It uses a unique temporary file (the in-memory path is cached by the
  /// sqflite factory and would be shared between tests) and runs SQLite in the
  /// calling isolate, so it also works inside `testWidgets`.
  static Future<AppDatabase> openForTest() async {
    sqfliteFfiInit();
    final directory = await Directory.systemTemp.createTemp('ipv_test_');
    final db = await databaseFactoryFfiNoIsolate.openDatabase(
      p.join(directory.path, fileName),
      options: OpenDatabaseOptions(
        version: _version,
        onCreate: _createSchema,
        singleInstance: false,
      ),
    );
    return AppDatabase._(db, directory);
  }

  static Future<void> _createSchema(Database db, int version) async {
    await db.execute('''
      CREATE TABLE products (
        id      INTEGER PRIMARY KEY AUTOINCREMENT,
        name    TEXT    NOT NULL,
        price   REAL    NOT NULL DEFAULT 0,
        cost    REAL    NOT NULL DEFAULT 0,
        entries INTEGER NOT NULL DEFAULT 0,
        sales   INTEGER NOT NULL DEFAULT 0,
        losses  INTEGER NOT NULL DEFAULT 0
      )
    ''');

    // Money put in as expense, with a mandatory explanation.
    await db.execute('''
      CREATE TABLE expenses (
        id          INTEGER PRIMARY KEY AUTOINCREMENT,
        description TEXT    NOT NULL,
        amount      REAL    NOT NULL DEFAULT 0,
        created_at  TEXT    NOT NULL
      )
    ''');

    // Justified write-offs: units removed from a product with a reason.
    await db.execute('''
      CREATE TABLE write_offs (
        id           INTEGER PRIMARY KEY AUTOINCREMENT,
        product_id   INTEGER NOT NULL REFERENCES products(id) ON DELETE CASCADE,
        product_name TEXT    NOT NULL,
        units        INTEGER NOT NULL DEFAULT 1,
        unit_cost    REAL    NOT NULL DEFAULT 0,
        total        REAL    NOT NULL DEFAULT 0,
        reason       TEXT    NOT NULL,
        created_at   TEXT    NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE settings (
        key   TEXT PRIMARY KEY,
        value TEXT NOT NULL
      )
    ''');
  }

  Future<void> close() async {
    await db.close();
    final directory = _temporaryDirectory;
    if (directory != null && directory.existsSync()) {
      directory.deleteSync(recursive: true);
    }
  }
}
