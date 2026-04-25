import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart'as path;
import 'package:path_provider/path_provider.dart';
import 'dart:io';
import 'package:smart_gadgets/models/expense.dart';
import '../models/expense.dart';

class ExpenseDb {
  ExpenseDb._();
  static final ExpenseDb instance = ExpenseDb._();
  static Database? _database;
  Future<Database> get database async {
    if (_database != null ) return _database!;
    _database = await _initDB('expenses.db');
    return _database!;
}
  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasePath();
    final path = path.join(dbPath, 'smart_gadgets.db');
    
    return openDatabase(
      path,
      version: 1,
      onCreate: _creatreDatabase,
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
  }
  Future<int