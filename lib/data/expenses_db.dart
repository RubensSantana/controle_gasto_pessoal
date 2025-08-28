import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';
import '../models/expense.dart';

class ExpensesDb {
  static final ExpensesDb instance = ExpensesDb._();
  ExpensesDb._();

  Database? _db;

  Future<Database> get database async {
    if (_db != null) return _db!;
    _db = await _init();
    return _db!;
  }

  Future<Database> _init() async {
    final databasesPath = await getDatabasesPath();
    final path = p.join(databasesPath, 'expenses.db');

    return await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE expenses (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            uuid TEXT NOT NULL,
            description TEXT NOT NULL,
            value REAL NOT NULL,
            date TEXT NOT NULL,
            updated_at TEXT NOT NULL,
            deleted INTEGER NOT NULL DEFAULT 0
          );
        ''');
        await db.execute(
          'CREATE INDEX IF NOT EXISTS idx_expenses_uuid ON expenses(uuid);',
        );
        await db.execute(
          'CREATE INDEX IF NOT EXISTS idx_expenses_date ON expenses(date);',
        );
      },
    );
  }

  Future<int> addExpense(Expense e) async {
    final db = await database;
    return await db.insert('expenses', e.toMap());
  }

  Future<List<Expense>> listExpenses({bool includeDeleted = false}) async {
    final db = await database;
    final rows = await db.query(
      'expenses',
      where: includeDeleted ? null : 'deleted = 0',
      orderBy: 'date DESC, id DESC',
    );
    return rows.map(Expense.fromMap).toList();
  }

  Future<int> updateExpense(Expense e) async {
    final db = await database;
    final updated = e.copyWith(updatedAt: DateTime.now().toUtc());
    return await db.update(
      'expenses',
      updated.toMap(),
      where: 'id = ?',
      whereArgs: [e.id],
    );
  }

  Future<int> softDeleteById(int id) async {
    final db = await database;
    return await db.update(
      'expenses',
      {'deleted': 1, 'updated_at': DateTime.now().toUtc().toIso8601String()},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<Expense?> getByUuid(String uuid) async {
    final db = await database;
    final rows = await db.query(
      'expenses',
      where: 'uuid = ?',
      whereArgs: [uuid],
    );
    if (rows.isEmpty) return null;
    return Expense.fromMap(rows.first);
  }
}
