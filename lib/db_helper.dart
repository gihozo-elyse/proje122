

import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/trip.dart';  

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  factory DatabaseHelper() => _instance;
  static Database? _database;

  DatabaseHelper._internal();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB();
    return _database!;
  }

  Future<Database> _initDB() async {
    String path = join(await getDatabasesPath(), 'transport_app.db');
    return await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE users (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT,
            email TEXT UNIQUE,
            password TEXT
          )
        ''');

        await db.execute('''
          CREATE TABLE trips (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            user_id INTEGER,
            from_location TEXT,
            to_location TEXT,
            company TEXT,
            time TEXT,
            seats_available INTEGER,
            FOREIGN KEY(user_id) REFERENCES users(id)
          )
        ''');

        await db.execute('''
          CREATE TABLE payments (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            user_id INTEGER,
            amount REAL,
            method TEXT,
            status TEXT,
            FOREIGN KEY(user_id) REFERENCES users(id)
          )
        ''');
      },
    );
  }

  
  Future<int> registerUser(String name, String email, String password) async {
  final db = await database;

  int userId = await db.insert(
    'users',
    {'name': name, 'email': email, 'password': password},
    conflictAlgorithm: ConflictAlgorithm.replace,
  );

  
  List<Map<String, dynamic>> allUsers = await db.query('users');
  print("Users after registration: $allUsers");  

  return userId;
}

  Future<bool> loginUser(String email, String password) async {
  final db = await database;

  
  List<Map<String, dynamic>> allUsers = await db.query('users');
  print("Users in database: $allUsers");  

  List<Map<String, dynamic>> result = await db.query(
    'users',
    where: 'email = ? AND password = ?',
    whereArgs: [email, password],
  );

  print("Login Query Result: $result"); 

  return result.isNotEmpty;
}


  
  Future<int> insertTrip(Trip trip) async {
    final db = await database;
    return await db.insert(
      'trips',
      trip.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace, 
    );
  }

  
  Future<int> insertPayment(Map<String, dynamic> payment) async {
    final db = await database;
    return await db.insert(
      'payments',
      payment,
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }
}
