import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/subscription.dart';
import '../models/sms_transaction.dart';
import '../models/budget.dart';

class DatabaseService {
  static final DatabaseService _instance = DatabaseService._internal();
  static Database? _database;

  factory DatabaseService() => _instance;

  DatabaseService._internal();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final databasesPath = await getDatabasesPath();
    final path = join(databasesPath, 'subscription_manager.db');

    return await openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE subscriptions (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        amount REAL NOT NULL,
        currency TEXT NOT NULL DEFAULT 'USD',
        cycle TEXT NOT NULL,
        startDate TEXT NOT NULL,
        nextRenewalDate TEXT NOT NULL,
        category TEXT NOT NULL DEFAULT 'Other',
        paymentMethod TEXT,
        accountNumber TEXT,
        notes TEXT,
        isAutoDetected INTEGER NOT NULL DEFAULT 0,
        isActive INTEGER NOT NULL DEFAULT 1,
        createdAt TEXT NOT NULL,
        updatedAt TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE sms_transactions (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        sender TEXT NOT NULL,
        body TEXT NOT NULL,
        amount REAL,
        date TEXT NOT NULL,
        isProcessed INTEGER NOT NULL DEFAULT 0,
        detectedMerchant TEXT,
        accountNumber TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE budgets (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        monthlyLimit REAL NOT NULL,
        currency TEXT NOT NULL DEFAULT 'USD',
        createdAt TEXT NOT NULL,
        updatedAt TEXT NOT NULL
      )
    ''');
  }

  // Budgets
  Future<int> insertOrUpdateBudget(Budget budget) async {
    final db = await database;
    final existing = await db.query('budgets');
    if (existing.isEmpty) {
      return await db.insert('budgets', budget.toMap());
    }
    return await db.update(
      'budgets',
      budget.copyWith(id: existing.first['id'] as int).toMap(),
      where: 'id = ?',
      whereArgs: [existing.first['id']],
    );
  }

  Future<Budget?> getBudget() async {
    final db = await database;
    final maps = await db.query('budgets');
    if (maps.isEmpty) return null;
    return Budget.fromMap(maps.first);
  }

  // Subscriptions
  Future<int> insertSubscription(Subscription subscription) async {
    final db = await database;
    return await db.insert('subscriptions', subscription.toMap());
  }

  Future<int> updateSubscription(Subscription subscription) async {
    final db = await database;
    return await db.update(
      'subscriptions',
      subscription.copyWith(updatedAt: DateTime.now()).toMap(),
      where: 'id = ?',
      whereArgs: [subscription.id],
    );
  }

  Future<int> deleteSubscription(int id) async {
    final db = await database;
    return await db.delete(
      'subscriptions',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<List<Subscription>> getSubscriptions() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'subscriptions',
      orderBy: 'nextRenewalDate ASC',
    );
    return List.generate(maps.length, (i) => Subscription.fromMap(maps[i]));
  }

  Future<List<Subscription>> getActiveSubscriptions() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'subscriptions',
      where: 'isActive = ?',
      whereArgs: [1],
      orderBy: 'nextRenewalDate ASC',
    );
    return List.generate(maps.length, (i) => Subscription.fromMap(maps[i]));
  }

  Future<Subscription?> getSubscriptionById(int id) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'subscriptions',
      where: 'id = ?',
      whereArgs: [id],
    );
    if (maps.isEmpty) return null;
    return Subscription.fromMap(maps.first);
  }

  // SMS transactions
  Future<int> insertSmsTransaction(SmsTransaction transaction) async {
    final db = await database;
    return await db.insert('sms_transactions', transaction.toMap());
  }

  Future<int> updateSmsTransaction(SmsTransaction transaction) async {
    final db = await database;
    return await db.update(
      'sms_transactions',
      transaction.toMap(),
      where: 'id = ?',
      whereArgs: [transaction.id],
    );
  }

  Future<List<SmsTransaction>> getSmsTransactions() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'sms_transactions',
      orderBy: 'date DESC',
    );
    return List.generate(maps.length, (i) => SmsTransaction.fromMap(maps[i]));
  }

  Future<List<SmsTransaction>> getUnprocessedSmsTransactions() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'sms_transactions',
      where: 'isProcessed = ?',
      whereArgs: [0],
      orderBy: 'date DESC',
    );
    return List.generate(maps.length, (i) => SmsTransaction.fromMap(maps[i]));
  }

  Future<void> close() async {
    if (_database != null) {
      await _database!.close();
      _database = null;
    }
  }
}
