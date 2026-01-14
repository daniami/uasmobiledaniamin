import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DBHelper {
  static Database? _db;

  static Future<Database> get db async {
    if (_db != null) return _db!;
    _db = await _initDb();
    return _db!;
  }

  static Future<Database> _initDb() async {
    final path = join(await getDatabasesPath(), 'barbershop.db');

    return openDatabase(
      path,
      version: 3,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE services (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT NOT NULL,
            price INTEGER NOT NULL
          )
        ''');

        await db.execute('''
          CREATE TABLE queue (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            queue_no INTEGER NOT NULL,
            queue_date TEXT NOT NULL,
            created_at TEXT NOT NULL,
            customer_name TEXT,
            phone TEXT,
            service_id INTEGER,
            service_name TEXT,
            price INTEGER,
            status TEXT,
            payment_method TEXT,
            paid_at TEXT
          )
        ''');

        final items = [
          {"name": "Gunting Anak", "price": 12000},
          {"name": "Gunting Anak + Keramas", "price": 17000},
          {"name": "Gunting Dewasa", "price": 15000},
          {"name": "Gunting Dewasa + Keramas", "price": 20000},
          {"name": "Cat Hairlight", "price": 110000},
          {"name": "Cat Warna Full", "price": 120000},
          {"name": "Toning / Cat Hitam", "price": 50000},
        ];

        final batch = db.batch();
        for (final it in items) {
          batch.insert('services', it);
        }
        await batch.commit(noResult: true);
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          await db.execute('ALTER TABLE queue ADD COLUMN payment_method TEXT');
          await db.execute('ALTER TABLE queue ADD COLUMN paid_at TEXT');
        }
        if (oldVersion < 3) {
          await db.execute('ALTER TABLE queue ADD COLUMN queue_no INTEGER');
          await db.execute('ALTER TABLE queue ADD COLUMN queue_date TEXT');
          await db.execute('ALTER TABLE queue ADD COLUMN created_at TEXT');

          await db.execute("UPDATE queue SET queue_date = date('now') WHERE queue_date IS NULL");
          await db.execute("UPDATE queue SET queue_no = id WHERE queue_no IS NULL");
          await db.execute("UPDATE queue SET created_at = datetime('now') WHERE created_at IS NULL");
        }
      },
    );
  }
}
