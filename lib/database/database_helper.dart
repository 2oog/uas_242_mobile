import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:io';

// Import the new classes
import 'package:latihan_database_with_navigations/classes/employee.dart';
import 'package:latihan_database_with_navigations/classes/inventory.dart';
import 'package:latihan_database_with_navigations/classes/note.dart';

/// A singleton helper class to manage the SQLite database.
class DatabaseHelper {
  // --- Database constants ---
  static const _databaseName = "MyDatabase.db";
  static const _databaseVersion = 1;

  // --- Table and column names for Notes ---
  static const tableNotes = 'notes';
  static const columnNoteId = 'id';
  static const columnNoteTitle = 'title';
  static const columnNoteContent = 'content';
  static const columnNoteCategory = 'category';

  // --- Table and column names for Employees ---
  static const tableEmployees = 'employees';
  static const columnEmployeeId = 'id';
  static const columnEmployeeFullname = 'fullname';
  static const columnEmployeeDateHired = 'dateHired';
  static const columnEmployeeIsActive = 'isActive';

  // --- Table and column names for Inventory ---
  static const tableInventory = 'inventory';
  static const columnInventorySku = 'sku';
  static const columnInventoryName = 'name';
  static const columnInventoryQty = 'qty';
  static const columnInventoryStorage = 'storageLocation';
  static const columnInventoryImage = 'image';

  // --- Singleton Pattern ---
  DatabaseHelper._privateConstructor();
  static final DatabaseHelper instance = DatabaseHelper._privateConstructor();

  // --- Database Connection ---
  static Database? _database;

  /// A getter for the database.
  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  /// Opens the database, creating it if it doesn't exist.
  Future<Database> _initDatabase() async {
    Directory documentsDirectory = await getApplicationDocumentsDirectory();
    String path = join(documentsDirectory.path, _databaseName);
    return await openDatabase(
      path,
      version: _databaseVersion,
      onCreate: _onCreate,
    );
  }

  /// Creates the database tables.
  Future _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE $tableNotes (
        $columnNoteId TEXT PRIMARY KEY,
        $columnNoteTitle TEXT NOT NULL,
        $columnNoteContent TEXT NOT NULL,
        $columnNoteCategory TEXT NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE $tableEmployees (
        $columnEmployeeId TEXT PRIMARY KEY,
        $columnEmployeeFullname TEXT NOT NULL,
        $columnEmployeeDateHired TEXT NOT NULL,
        $columnEmployeeIsActive INTEGER NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE $tableInventory (
        $columnInventorySku TEXT PRIMARY KEY,
        $columnInventoryName TEXT NOT NULL,
        $columnInventoryQty INTEGER NOT NULL,
        $columnInventoryStorage TEXT NOT NULL,
        $columnInventoryImage TEXT
      )
    ''');
  }

  // ===================================================================
  // ========================= Note CRUD ===============================
  // ===================================================================

  Future<int> insertNote(Note note) async {
    Database db = await instance.database;
    return await db.insert(tableNotes, note.toMap());
  }

  Future<List<Note>> getNotes() async {
    Database db = await instance.database;
    final List<Map<String, dynamic>> maps = await db.query(tableNotes);
    if (maps.isEmpty) return [];
    return List.generate(maps.length, (i) => Note.fromMap(maps[i]));
  }

  Future<int> updateNote(Note note) async {
    Database db = await instance.database;
    return await db.update(
      tableNotes,
      note.toMap(),
      where: '$columnNoteId = ?',
      whereArgs: [note.id],
    );
  }

  Future<int> deleteNote(String id) async {
    Database db = await instance.database;
    return await db.delete(
      tableNotes,
      where: '$columnNoteId = ?',
      whereArgs: [id],
    );
  }

  /// Queries a single note by its [id].
  Future<Note?> getNoteById(String id) async {
    Database db = await instance.database;
    List<Map<String, dynamic>> maps = await db.query(
      tableNotes,
      where: '$columnNoteId = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (maps.isNotEmpty) {
      return Note.fromMap(maps.first);
    }
    return null;
  }

  // ===================================================================
  // ======================= Employee CRUD =============================
  // ===================================================================

  Future<int> insertEmployee(Employee employee) async {
    Database db = await instance.database;
    return await db.insert(tableEmployees, employee.toMap());
  }

  Future<List<Employee>> getEmployees() async {
    Database db = await instance.database;
    final List<Map<String, dynamic>> maps = await db.query(tableEmployees);
    if (maps.isEmpty) return [];
    return List.generate(maps.length, (i) => Employee.fromMap(maps[i]));
  }

  Future<int> updateEmployee(Employee employee) async {
    Database db = await instance.database;
    return await db.update(
      tableEmployees,
      employee.toMap(),
      where: '$columnEmployeeId = ?',
      whereArgs: [employee.id],
    );
  }

  Future<int> deleteEmployee(String id) async {
    Database db = await instance.database;
    return await db.delete(
      tableEmployees,
      where: '$columnEmployeeId = ?',
      whereArgs: [id],
    );
  }

  /// Queries a single employee by their [id].
  Future<Employee?> getEmployeeById(String id) async {
    Database db = await instance.database;
    List<Map<String, dynamic>> maps = await db.query(
      tableEmployees,
      where: '$columnEmployeeId = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (maps.isNotEmpty) {
      return Employee.fromMap(maps.first);
    }
    return null;
  }

  // ===================================================================
  // ======================= Inventory CRUD ============================
  // ===================================================================

  Future<int> insertInventory(Inventory item) async {
    Database db = await instance.database;
    return await db.insert(tableInventory, item.toMap());
  }

  Future<List<Inventory>> getInventoryItems() async {
    Database db = await instance.database;
    final List<Map<String, dynamic>> maps = await db.query(tableInventory);
    if (maps.isEmpty) return [];
    return List.generate(maps.length, (i) => Inventory.fromMap(maps[i]));
  }

  Future<int> updateInventory(Inventory item) async {
    Database db = await instance.database;
    return await db.update(
      tableInventory,
      item.toMap(),
      where: '$columnInventorySku = ?',
      whereArgs: [item.sku],
    );
  }

  Future<int> deleteInventory(String sku) async {
    Database db = await instance.database;
    return await db.delete(
      tableInventory,
      where: '$columnInventorySku = ?',
      whereArgs: [sku],
    );
  }

  /// Queries a single inventory item by its [sku].
  Future<Inventory?> getInventoryBySku(String sku) async {
    Database db = await instance.database;
    List<Map<String, dynamic>> maps = await db.query(
      tableInventory,
      where: '$columnInventorySku = ?',
      whereArgs: [sku],
      limit: 1,
    );
    if (maps.isNotEmpty) {
      return Inventory.fromMap(maps.first);
    }
    return null;
  }
}
