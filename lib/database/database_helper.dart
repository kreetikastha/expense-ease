import 'dart:math';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:path/path.dart';
import 'package:sqflite_sqlcipher/sqflite.dart';

class DatabaseHelper {
  DatabaseHelper._();

  static final DatabaseHelper instance = DatabaseHelper._();

  static const FlutterSecureStorage _secureStorage = FlutterSecureStorage();
  static const String _keyName = 'expense_ease_database_key';

  Future<Database>? _database;

  Future<Database> get database => _database ??= _initializeDatabase();

  /// Securely retrieves or generates a 256-bit AES key stored in Flutter Secure Storage
  Future<String> _getEncryptionKey() async {
    String? key = await _secureStorage.read(key: _keyName);

    if (key != null && key.isNotEmpty) {
      return key;
    }

    final random = Random.secure();
    final bytes = List<int>.generate(32, (_) => random.nextInt(256));
    key = bytes.map((byte) => byte.toRadixString(16).padLeft(2, '0')).join();

    await _secureStorage.write(
      key: _keyName,
      value: key,
    );

    return key;
  }

  /// Initializes the SQLCipher encrypted SQLite database
  Future<Database> _initializeDatabase() async {
    final databasesPath = await getDatabasesPath();
    final path = join(databasesPath, 'expense_ease.db');
    final encryptionKey = await _getEncryptionKey();

    return openDatabase(
      path,
      password: encryptionKey,
      version: 3,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE transactions (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            user_email TEXT NOT NULL DEFAULT '',
            title TEXT NOT NULL,
            amount REAL NOT NULL,
            category TEXT NOT NULL,
            date TEXT NOT NULL,
            is_income INTEGER NOT NULL,
            description TEXT
          )
        ''');
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          await db.execute(
            'ALTER TABLE transactions ADD COLUMN description TEXT DEFAULT ""',
          );
        }
        if (oldVersion < 3) {
          await db.execute(
            'ALTER TABLE transactions ADD COLUMN user_email TEXT DEFAULT ""',
          );
        }
      },
    );
  }

  /// Create - Insert a new transaction
  Future<int> insertTransaction(Map<String, dynamic> transaction) async {
    final db = await database;
    return db.insert('transactions', transaction);
  }

  /// Read - Fetch transactions (filtered by user_email if provided, sorted by date)
  Future<List<Map<String, dynamic>>> getTransactions([String? userEmail]) async {
    final db = await database;
    if (userEmail != null && userEmail.isNotEmpty) {
      return db.query(
        'transactions',
        where: 'user_email = ?',
        whereArgs: [userEmail],
        orderBy: 'date DESC, id DESC',
      );
    }
    return db.query(
      'transactions',
      orderBy: 'date DESC, id DESC',
    );
  }

  /// Update - Modify an existing transaction by ID
  Future<int> updateTransaction(
      int id,
      Map<String, dynamic> transaction,
      ) async {
    final db = await database;
    return db.update(
      'transactions',
      transaction,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  /// Delete - Remove a transaction by ID
  Future<int> deleteTransaction(int id) async {
    final db = await database;
    return db.delete(
      'transactions',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
