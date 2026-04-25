import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';
import '../models/monthly_budget.dart';
import '../models/expense.dart';

class ExpenseDb {
  ExpenseDb._();

  static final ExpenseDb instance = ExpenseDb._();

  Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;

    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = p.join(dbPath, 'smart_gadgets.db');

    return openDatabase(
      path,
      version: 2,
      onCreate: _createDatabase,
      onUpgrade: _upgradeDatabase,
    );
  }

  Future<void> _createDatabase(Database db, int version) async {
    await db.execute('''
      CREATE TABLE expenses (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        amount INTEGER NOT NULL,
        category TEXT NOT NULL,
        note TEXT,
        imagePath TEXT,
        spentAt INTEGER NOT NULL,
        createdAt INTEGER NOT NULL
      )
    ''');

    await db.execute('CREATE INDEX idx_expenses_spentAt ON expenses(spentAt)');
    await db.execute('''
      CREATE TABLE monthly_budgets (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        year INTEGER NOT NULL,
        month INTEGER NOT NULL,
        amount INTEGER NOT NULL,
        updatedAt INTEGER NOT NULL,
        UNIQUE(year, month)
      )
    ''');
  }
  Future<void> _upgradeDatabase(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await db.execute('''
        CREATE TABLE monthly_budgets (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          year INTEGER NOT NULL,
          month INTEGER NOT NULL,
          amount INTEGER NOT NULL,
          updatedAt INTEGER NOT NULL,
          UNIQUE(year, month)
        )
      ''');
    }
  }

  Future<int> insertExpense(Expense expense) async {
    final db = await database;
    return db.insert('expenses', expense.toMap());
  }

  Future<List<Expense>> getExpensesByDate(DateTime date) async {
    final db = await database;

    final start = DateTime(date.year, date.month, date.day);
    final end = start.add(const Duration(days: 1));

    final maps = await db.query(
      'expenses',
      where: 'spentAt >= ? AND spentAt < ?',
      whereArgs: [
        start.millisecondsSinceEpoch,
        end.millisecondsSinceEpoch,
      ],
      orderBy: 'spentAt DESC',
    );

    return maps.map(Expense.fromMap).toList();
  }

  Future<List<Expense>> getExpensesByMonth(DateTime month) async {
    final db = await database;

    final start = DateTime(month.year, month.month, 1);
    final end = DateTime(month.year, month.month + 1, 1);

    final maps = await db.query(
      'expenses',
      where: 'spentAt >= ? AND spentAt < ?',
      whereArgs: [
        start.millisecondsSinceEpoch,
        end.millisecondsSinceEpoch,
      ],
      orderBy: 'spentAt DESC',
    );

    return maps.map(Expense.fromMap).toList();
  }

  Future<int> getTotalBetween(DateTime start, DateTime end) async {
    final db = await database;

    final result = await db.rawQuery(
      '''
      SELECT SUM(amount) as total
      FROM expenses
      WHERE spentAt >= ? AND spentAt < ?
      ''',
      [
        start.millisecondsSinceEpoch,
        end.millisecondsSinceEpoch,
      ],
    );

    final total = result.first['total'];
    return total == null ? 0 : total as int;
  }

  Future<int> getTotalByDate(DateTime date) async {
    final start = DateTime(date.year, date.month, date.day);
    final end = start.add(const Duration(days: 1));
    return getTotalBetween(start, end);
  }

  Future<int> getTotalByMonth(DateTime month) async {
    final start = DateTime(month.year, month.month, 1);
    final end = DateTime(month.year, month.month + 1, 1);
    return getTotalBetween(start, end);
  }

  Future<void> deleteExpense(int id) async {
    final db = await database;
    await db.delete(
      'expenses',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
    Future<void> setMonthlyBudget({
    required int year,
    required int month,
    required int amount,
  }) async {
    final db = await database;

    await db.insert(
      'monthly_budgets',
      MonthlyBudget(
        year: year,
        month: month,
        amount: amount,
        updatedAt: DateTime.now(),
      ).toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<int> getMonthlyBudget({
    required int year,
    required int month,
  }) async {
    final db = await database;

    final maps = await db.query(
      'monthly_budgets',
      where: 'year = ? AND month = ?',
      whereArgs: [year, month],
      limit: 1,
    );

    if (maps.isEmpty) return 0;

    return maps.first['amount'] as int;
  }

  Future<Map<String, int>> getCategoryTotalsByMonth(DateTime month) async {
    final db = await database;

    final start = DateTime(month.year, month.month, 1);
    final end = DateTime(month.year, month.month + 1, 1);

    final rows = await db.rawQuery(
      '''
      SELECT category, SUM(amount) as total
      FROM expenses
      WHERE spentAt >= ? AND spentAt < ?
      GROUP BY category
      ORDER BY total DESC
      ''',
      [
        start.millisecondsSinceEpoch,
        end.millisecondsSinceEpoch,
      ],
    );

    final Map<String, int> result = {};

    for (final row in rows) {
      final category = row['category'] as String;
      final total = row['total'] as int? ?? 0;
      result[category] = total;
    }

    return result;
  }

  Future<Map<DateTime, int>> getDailyTotalsBetween(
    DateTime start,
    DateTime end,
  ) async {
    final db = await database;

    final rows = await db.query(
      'expenses',
      where: 'spentAt >= ? AND spentAt < ?',
      whereArgs: [
        start.millisecondsSinceEpoch,
        end.millisecondsSinceEpoch,
      ],
    );

    final Map<DateTime, int> result = {};

    for (final row in rows) {
      final expense = Expense.fromMap(row);
      final date = DateTime(
        expense.spentAt.year,
        expense.spentAt.month,
        expense.spentAt.day,
      );

      result[date] = (result[date] ?? 0) + expense.amount;
    }

    return result;
  }
}