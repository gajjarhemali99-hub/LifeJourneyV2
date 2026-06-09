import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseService {
  static Database? _db;

  static Future<Database> get database async {
    if (_db != null) return _db!;
    _db = await _init();
    return _db!;
  }

  static Future<Database> _init() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'lifejourney.db');
    return openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE expenses (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT NOT NULL,
            expense_type TEXT NOT NULL,
            note TEXT
          )
        ''');
        await db.execute('''
          CREATE TABLE monthly_notes (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            month TEXT NOT NULL UNIQUE,
            note TEXT
          )
        ''');
        await db.execute('''
          CREATE TABLE yearly_summaries (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            year INTEGER NOT NULL,
            month TEXT NOT NULL,
            expense REAL DEFAULT 0,
            saving REAL DEFAULT 0,
            note TEXT,
            UNIQUE(year, month)
          )
        ''');
        await db.execute('''
          CREATE TABLE travel_destinations (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT NOT NULL,
            region TEXT NOT NULL,
            note TEXT,
            created_at TEXT
          )
        ''');
        await db.execute('''
          CREATE TABLE travel_expenses (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            destination_id INTEGER NOT NULL,
            name TEXT NOT NULL,
            amount REAL DEFAULT 0,
            note TEXT,
            FOREIGN KEY(destination_id) REFERENCES travel_destinations(id) ON DELETE CASCADE
          )
        ''');
        await db.execute('''
          CREATE TABLE travel_budgets (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            destination_id INTEGER NOT NULL,
            category TEXT NOT NULL,
            amount REAL DEFAULT 0,
            note TEXT,
            FOREIGN KEY(destination_id) REFERENCES travel_destinations(id) ON DELETE CASCADE
          )
        ''');
        await db.execute('''
          CREATE TABLE packing_items (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            destination_id INTEGER NOT NULL,
            item TEXT NOT NULL,
            packed INTEGER DEFAULT 0,
            note TEXT,
            FOREIGN KEY(destination_id) REFERENCES travel_destinations(id) ON DELETE CASCADE
          )
        ''');
        await db.execute('''
          CREATE TABLE trip_places (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            destination_id INTEGER NOT NULL,
            name TEXT NOT NULL,
            visited INTEGER DEFAULT 0,
            note TEXT,
            FOREIGN KEY(destination_id) REFERENCES travel_destinations(id) ON DELETE CASCADE
          )
        ''');
        await db.execute('''
          CREATE TABLE trip_others (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            destination_id INTEGER NOT NULL,
            title TEXT NOT NULL,
            note TEXT,
            FOREIGN KEY(destination_id) REFERENCES travel_destinations(id) ON DELETE CASCADE
          )
        ''');
      },
    );
  }

  // Expenses (Need/Want)
  static Future<List<Map<String, dynamic>>> getExpenses(String type) async {
    final db = await database;
    return db.query('expenses',
        where: 'expense_type = ?', whereArgs: [type], orderBy: 'id DESC');
  }

  static Future<void> addExpense(
      String name, String type, String note) async {
    final db = await database;
    await db.insert('expenses', {
      'name': name,
      'expense_type': type,
      'note': note,
    });
  }

  static Future<void> updateExpense(
      int id, String name, String note) async {
    final db = await database;
    await db.update('expenses', {'name': name, 'note': note},
        where: 'id = ?', whereArgs: [id]);
  }

  static Future<void> deleteExpense(int id) async {
    final db = await database;
    await db.delete('expenses', where: 'id = ?', whereArgs: [id]);
  }

  // Monthly notes
  static const months = [
    'January', 'February', 'March', 'April', 'May', 'June',
    'July', 'August', 'September', 'October', 'November', 'December',
  ];

  static Future<Map<String, dynamic>?> getMonthlyNote(String month) async {
    final db = await database;
    final rows =
        await db.query('monthly_notes', where: 'month = ?', whereArgs: [month]);
    return rows.isEmpty ? null : rows.first;
  }

  static Future<void> saveMonthlyNote(String month, String note) async {
    final db = await database;
    await db.insert(
      'monthly_notes',
      {'month': month, 'note': note},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  // Yearly summaries
  static Future<Map<String, dynamic>?> getYearlySummary(
      int year, String month) async {
    final db = await database;
    final rows = await db.query('yearly_summaries',
        where: 'year = ? AND month = ?', whereArgs: [year, month]);
    return rows.isEmpty ? null : rows.first;
  }

  static Future<List<Map<String, dynamic>>> getYearSummaries(int year) async {
    final db = await database;
    return db.query('yearly_summaries',
        where: 'year = ?', whereArgs: [year]);
  }

  static Future<void> saveYearlySummary(
    int year,
    String month,
    double expense,
    double saving,
    String note,
  ) async {
    final db = await database;
    final existing = await getYearlySummary(year, month);
    final data = {
      'year': year,
      'month': month,
      'expense': expense,
      'saving': saving,
      'note': note,
    };
    if (existing != null) {
      await db.update(
        'yearly_summaries',
        data,
        where: 'id = ?',
        whereArgs: [existing['id']],
      );
    } else {
      await db.insert('yearly_summaries', data);
    }
  }

  // Travel destinations
  static Future<List<Map<String, dynamic>>> getDestinations(String region) async {
    final db = await database;
    return db.query('travel_destinations',
        where: 'region = ?', whereArgs: [region], orderBy: 'id DESC');
  }

  static Future<Map<String, dynamic>?> getDestination(int id) async {
    final db = await database;
    final rows =
        await db.query('travel_destinations', where: 'id = ?', whereArgs: [id]);
    return rows.isEmpty ? null : rows.first;
  }

  static Future<int> addDestination(
      String name, String region, String note) async {
    final db = await database;
    return db.insert('travel_destinations', {
      'name': name,
      'region': region,
      'note': note,
      'created_at': DateTime.now().toIso8601String(),
    });
  }

  static Future<void> updateDestinationNotes(int id, String note) async {
    final db = await database;
    await db.update('travel_destinations', {'note': note},
        where: 'id = ?', whereArgs: [id]);
  }

  static Future<void> deleteDestination(int id) async {
    final db = await database;
    await db.delete('travel_destinations', where: 'id = ?', whereArgs: [id]);
    for (final table in [
      'travel_expenses',
      'travel_budgets',
      'packing_items',
      'trip_places',
      'trip_others',
    ]) {
      await db.delete(table, where: 'destination_id = ?', whereArgs: [id]);
    }
  }

  // Travel expenses
  static Future<List<Map<String, dynamic>>> getTravelExpenses(int destId) async {
    final db = await database;
    return db.query('travel_expenses',
        where: 'destination_id = ?', whereArgs: [destId], orderBy: 'id DESC');
  }

  static Future<void> addTravelExpense(
      int destId, String name, double amount, String note) async {
    final db = await database;
    await db.insert('travel_expenses', {
      'destination_id': destId,
      'name': name,
      'amount': amount,
      'note': note,
    });
  }

  static Future<void> deleteTravelExpense(int id) async {
    final db = await database;
    await db.delete('travel_expenses', where: 'id = ?', whereArgs: [id]);
  }

  // Travel budgets
  static Future<List<Map<String, dynamic>>> getTravelBudgets(int destId) async {
    final db = await database;
    return db.query('travel_budgets',
        where: 'destination_id = ?', whereArgs: [destId], orderBy: 'id DESC');
  }

  static Future<void> addTravelBudget(
      int destId, String category, double amount, String note) async {
    final db = await database;
    await db.insert('travel_budgets', {
      'destination_id': destId,
      'category': category,
      'amount': amount,
      'note': note,
    });
  }

  static Future<void> deleteTravelBudget(int id) async {
    final db = await database;
    await db.delete('travel_budgets', where: 'id = ?', whereArgs: [id]);
  }

  // Packing
  static Future<List<Map<String, dynamic>>> getPackingItems(int destId) async {
    final db = await database;
    return db.query('packing_items',
        where: 'destination_id = ?', whereArgs: [destId], orderBy: 'id DESC');
  }

  static Future<void> addPackingItem(
      int destId, String item, String note) async {
    final db = await database;
    await db.insert('packing_items', {
      'destination_id': destId,
      'item': item,
      'note': note,
      'packed': 0,
    });
  }

  static Future<void> togglePacked(int id, bool packed) async {
    final db = await database;
    await db.update('packing_items', {'packed': packed ? 1 : 0},
        where: 'id = ?', whereArgs: [id]);
  }

  static Future<void> deletePackingItem(int id) async {
    final db = await database;
    await db.delete('packing_items', where: 'id = ?', whereArgs: [id]);
  }

  // Trip places
  static Future<List<Map<String, dynamic>>> getTripPlaces(int destId) async {
    final db = await database;
    return db.query('trip_places',
        where: 'destination_id = ?', whereArgs: [destId], orderBy: 'id DESC');
  }

  static Future<void> addTripPlace(
      int destId, String name, String note) async {
    final db = await database;
    await db.insert('trip_places', {
      'destination_id': destId,
      'name': name,
      'note': note,
      'visited': 0,
    });
  }

  static Future<void> toggleVisited(int id, bool visited) async {
    final db = await database;
    await db.update('trip_places', {'visited': visited ? 1 : 0},
        where: 'id = ?', whereArgs: [id]);
  }

  static Future<void> deleteTripPlace(int id) async {
    final db = await database;
    await db.delete('trip_places', where: 'id = ?', whereArgs: [id]);
  }

  // Trip others
  static Future<List<Map<String, dynamic>>> getTripOthers(int destId) async {
    final db = await database;
    return db.query('trip_others',
        where: 'destination_id = ?', whereArgs: [destId], orderBy: 'id DESC');
  }

  static Future<void> addTripOther(
      int destId, String title, String note) async {
    final db = await database;
    await db.insert('trip_others', {
      'destination_id': destId,
      'title': title,
      'note': note,
    });
  }

  static Future<void> deleteTripOther(int id) async {
    final db = await database;
    await db.delete('trip_others', where: 'id = ?', whereArgs: [id]);
  }
}
