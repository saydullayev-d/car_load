import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DB {
  static Database? _db;

  static Future<Database> instance() async {
    if (_db != null) return _db!;

    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'products.db');

    _db = await openDatabase(
      path,
      version: 1,
        onCreate: (db, _) async {
          await db.execute('''
            CREATE TABLE IF NOT EXISTS product_items (
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              product TEXT NOT NULL,
              count INTEGER NOT NULL,
              barcode TEXT NOT NULL,
              scannedCount INTEGER NOT NULL,
              invoiceNumber TEXT NOT NULL
            )
            ''');

                    await db.execute('''
            CREATE TABLE IF NOT EXISTS invoices (
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              invoiceNumber TEXT NOT NULL
            )
            ''');
        }
    );

    return _db!;
  }
}
