
import 'dart:math';
import 'database/database_helper.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:path/path.dart';
import 'package:sqflite_sqlcipher/sqflite.dart';

class DatabaseHelper {
  DatabaseHelper._();

  static final DatabaseHelper instance = DatabaseHelper._();

  static const FlutterSecureStorage _secureStorage =
  FlutterSecureStorage();

  static const String _keyName = 'expense_ease_database_key';

  Future<Database>? _database;

  Future<Database> get database =>
      _database ??= _initializeDatabase();

  Future<String> _getEncryptionKey() async {
    String? key = await _secureStorage.read(key: _keyName);

    if (key != null) {
      return key;
    }

    final random = Random.secure();

    final bytes = List<int>.generate(
      32,
          (_) => random.nextInt(256),
    );

    key = bytes
        .map((byte) => byte.toRadixString(16).padLeft(2, '0'))
        .join();

    await _secureStorage.write(
      key: _keyName,
      value: key,
    );

    return key;
  }

  Future<Database> _initializeDatabase() async {
    final databasePath = join(
      await getDatabasesPath(),
      'expense_ease.db',
    );

    final encryptionKey = await _getEncryptionKey();

    return openDatabase(
      databasePath,
      password: encryptionKey,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE transactions (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            title TEXT NOT NULL,
            amount REAL NOT NULL,
            category TEXT NOT NULL,
            date TEXT NOT NULL,
            is_income INTEGER NOT NULL
          )
        ''');
      },
    );
  }

  Future<int> insertTransaction(
      Map<String, dynamic> transaction,
      ) async {
    final db = await database;

    return db.insert(
      'transactions',
      transaction,
    );
  }

  Future<List<Map<String, dynamic>>> getTransactions() async {
    final db = await database;

    return db.query(
      'transactions',
      orderBy: 'date DESC, id DESC',
    );
  }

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

  Future<int> deleteTransaction(int id) async {
    final db = await database;

    return db.delete(
      'transactions',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
