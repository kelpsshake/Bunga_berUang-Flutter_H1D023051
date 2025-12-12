import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import '../models/category_model.dart';
import '../models/transaction_model.dart';

class DBService {
  DBService._();
  static final DBService instance = DBService._();

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await initDB();
    return _database!;
  }

  Future<Database> initDB() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'beruang.db');

    return await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        // Create categories table
        await db.execute('''
        CREATE TABLE categories (
          id TEXT PRIMARY KEY,
          name TEXT,
          isIncome INTEGER
        )
        ''');

        // Create transactions table
        await db.execute('''
        CREATE TABLE transactions (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          amount REAL,
          categoryId TEXT,
          date INTEGER,
          note TEXT,
          isIncome INTEGER
        )
        ''');

        // Insert default categories
        await db.insert(
          'categories',
          CategoryModel(id: 'salary', name: 'Salary', isIncome: true).toMap(),
        );
        await db.insert(
          'categories',
          CategoryModel(id: 'other_income', name: 'Other Income', isIncome: true).toMap(),
        );
        await db.insert(
          'categories',
          CategoryModel(id: 'food', name: 'Food', isIncome: false).toMap(),
        );
        await db.insert(
          'categories',
          CategoryModel(id: 'transport', name: 'Transport', isIncome: false).toMap(),
        );
      },
    );
  }

  // ---------------------------------------------------
  // CATEGORY CRUD
  // ---------------------------------------------------

  Future<int> insertCategory(CategoryModel c) async {
    final db = await database;
    return db.insert('categories', c.toMap());
  }

  Future<int> deleteCategory(String id) async {
    final db = await database;
    return db.delete('categories', where: 'id = ?', whereArgs: [id]);
  }

  Future<List<CategoryModel>> getCategories({bool? isIncome}) async {
    final db = await database;

    String where = '';
    List<dynamic> args = [];

    if (isIncome != null) {
      where = 'WHERE isIncome = ?';
      args = [isIncome ? 1 : 0];
    }

    final res = await db.rawQuery(
      'SELECT * FROM categories $where',
      args,
    );

    return res.map((json) => CategoryModel.fromMap(json)).toList();
  }

  // ---------------------------------------------------
  // TRANSACTION CRUD
  // ---------------------------------------------------

  Future<int> addTransaction(TransactionModel tx) async {
    final db = await database;
    return db.insert('transactions', tx.toMap());
  }

  // NOW FIXED → supports filtering by month
  Future<List<TransactionModel>> getTransactions({int? month}) async {
    final db = await database;

    String where = '';
    List args = [];

    if (month != null) {
      where = 'WHERE strftime("%m", date/1000, "unixepoch") = ?';
      args = [month.toString().padLeft(2, '0')];
    }

    final res = await db.rawQuery(
      'SELECT * FROM transactions $where ORDER BY date DESC',
      args,
    );

    return res.map((json) => TransactionModel.fromMap(json)).toList();
  }

  Future<int> deleteTransaction(int id) async {
    final db = await database;
    return db.delete('transactions', where: 'id = ?', whereArgs: [id]);
  }
}
