import 'dart:async';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import '../models/product.dart';
import '../models/sale.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:io';

class DBHelper {
  static final DBHelper instance = DBHelper._init();
  static Database? _database;
  DBHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('inventory.db');
    return _database!;
  }

  Future<void> initialize() async {
    await database;
  }

  Future<Database> _initDB(String fileName) async {
    final documentsDirectory = await getApplicationDocumentsDirectory();
    final path = join(documentsDirectory.path, fileName);
    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDB,
    );
  }

  Future _createDB(Database db, int version) async {
    await db.execute('''
    CREATE TABLE products (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      name TEXT NOT NULL,
      quantity INTEGER NOT NULL,
      price REAL NOT NULL
    );
    ''');

    await db.execute('''
    CREATE TABLE sales (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      productId INTEGER NOT NULL,
      productName TEXT NOT NULL,
      quantitySold INTEGER NOT NULL,
      total REAL NOT NULL,
      date TEXT NOT NULL,
      FOREIGN KEY(productId) REFERENCES products(id)
    );
    ''');
  }

  Future<int> insertProduct(Product product) async {
    final db = await instance.database;
    return await db.insert('products', product.toMap());
  }

  Future<List<Product>> getAllProducts() async {
    final db = await instance.database;
    final result = await db.query('products', orderBy: 'name');
    return result.map((map) => Product.fromMap(map)).toList();
  }

  Future<Product?> getProductById(int id) async {
    final db = await instance.database;
    final result = await db.query('products', where: 'id = ?', whereArgs: [id]);
    if (result.isNotEmpty) return Product.fromMap(result.first);
    return null;
  }

  Future<int> updateProduct(Product product) async {
    final db = await instance.database;
    return db.update('products', product.toMap(),
        where: 'id = ?', whereArgs: [product.id]);
  }

  Future<int> deleteProduct(int id) async {
    final db = await instance.database;
    return await db.delete('products', where: 'id = ?', whereArgs: [id]);
  }

  Future<int> insertSale(Sale sale) async {
    final db = await instance.database;
    return await db.insert('sales', sale.toMap());
  }

  Future<List<Sale>> getAllSales() async {
    final db = await instance.database;
    final result = await db.query('sales', orderBy: 'date DESC');
    return result.map((map) => Sale.fromMap(map)).toList();
  }

  Future<double> getTotalRevenue() async {
    final db = await instance.database;
    final result = await db.rawQuery('SELECT SUM(total) as revenue FROM sales');
    final revenue = result.first['revenue'];
    if (revenue == null) return 0.0;
    return (revenue as num).toDouble();
  }

  Future<int> getTotalItemsInStock() async {
    final db = await instance.database;
    final result =
        await db.rawQuery('SELECT SUM(quantity) as totalQuantity FROM products');
    final total = result.first['totalQuantity'];
    if (total == null) return 0;
    return (total as num).toInt();
  }

  Future<int> getTotalItemsSold() async {
    final db = await instance.database;
    final result =
        await db.rawQuery('SELECT SUM(quantitySold) as totalSold FROM sales');
    final total = result.first['totalSold'];
    if (total == null) return 0;
    return (total as num).toInt();
  }

  Future close() async {
    final db = await instance.database;
    db.close();
  }
}
