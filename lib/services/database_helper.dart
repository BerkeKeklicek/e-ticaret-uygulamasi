// ignore_for_file: avoid_print

import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/cart_item.dart';
import '../models/order.dart';
import '../models/user.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  static Database? _database;
  static const String _favoritesFileName = 'favorites.json';

  factory DatabaseHelper() => _instance;

  DatabaseHelper._internal();

  bool get _isWeb => kIsWeb;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    try {
      String path = join(await getDatabasesPath(), 'ecommerce.db');
      print('Veritabanı yolu: $path');
      return await openDatabase(path, version: 1, onCreate: _onCreate);
    } catch (e) {
      print('Veritabanı başlatma hatası: $e');
      return await _createDummyDatabase();
    }
  }

  Future<Database> _createDummyDatabase() async {
    return await openDatabase(':memory:', version: 1);
  }

  Future<void> _onCreate(Database db, int version) async {
    try {
      // Users tablosu
      await db.execute('''
        CREATE TABLE users (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          email TEXT UNIQUE NOT NULL,
          password TEXT NOT NULL,
          name TEXT,
          phone TEXT,
          address TEXT,
          profileImage TEXT,
          createdAt TEXT NOT NULL
        )
      ''');

      // Cart items tablosu
      await db.execute('''
        CREATE TABLE cart_items (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          productId INTEGER NOT NULL,
          title TEXT NOT NULL,
          price REAL NOT NULL,
          image TEXT NOT NULL,
          quantity INTEGER NOT NULL,
          userId TEXT NOT NULL
        )
      ''');

      // Orders tablosu
      await db.execute('''
        CREATE TABLE orders (
          id TEXT PRIMARY KEY,
          userId TEXT NOT NULL,
          totalAmount REAL NOT NULL,
          status TEXT NOT NULL,
          orderDate TEXT NOT NULL,
          shippingAddress TEXT,
          paymentMethod TEXT
        )
      ''');

      // Order items tablosu
      await db.execute('''
        CREATE TABLE order_items (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          orderId TEXT NOT NULL,
          productId INTEGER NOT NULL,
          title TEXT NOT NULL,
          price REAL NOT NULL,
          image TEXT NOT NULL,
          quantity INTEGER NOT NULL,
          FOREIGN KEY (orderId) REFERENCES orders (id)
        )
      ''');

      // Favorites tablosu
      await db.execute('''
        CREATE TABLE favorites (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          productId INTEGER NOT NULL,
          userId TEXT NOT NULL,
          title TEXT NOT NULL,
          price REAL NOT NULL,
          image TEXT NOT NULL,
          category TEXT NOT NULL,
          description TEXT,
          UNIQUE(productId, userId)
        )
      ''');

      print('Tablolar oluşturuldu');
    } catch (e) {
      print('Tablo oluşturma hatası: $e');
    }
  }

  // User işlemleri
  Future<int> insertUser(User user) async {
    final db = await database;
    return await db.insert('users', user.toJson());
  }

  Future<User?> getUserByEmail(String email) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'users',
      where: 'email = ?',
      whereArgs: [email],
    );

    if (maps.isNotEmpty) {
      return User.fromJson(maps.first);
    }
    return null;
  }

  Future<int> updateUser(User user) async {
    final db = await database;
    return await db.update(
      'users',
      user.toJson(),
      where: 'email = ?',
      whereArgs: [user.email],
    );
  }

  // Cart işlemleri
  Future<int> insertCartItem(CartItem item, String userId) async {
    final db = await database;
    final data = item.toJson();
    data['userId'] = userId;
    return await db.insert('cart_items', data);
  }

  Future<List<CartItem>> getCartItems(String userId) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'cart_items',
      where: 'userId = ?',
      whereArgs: [userId],
    );

    return List.generate(maps.length, (i) => CartItem.fromJson(maps[i]));
  }

  Future<int> updateCartItemQuantity(
    int productId,
    int quantity,
    String userId,
  ) async {
    final db = await database;
    return await db.update(
      'cart_items',
      {'quantity': quantity},
      where: 'productId = ? AND userId = ?',
      whereArgs: [productId, userId],
    );
  }

  Future<int> removeCartItem(int productId, String userId) async {
    final db = await database;
    return await db.delete(
      'cart_items',
      where: 'productId = ? AND userId = ?',
      whereArgs: [productId, userId],
    );
  }

  Future<int> clearCart(String userId) async {
    final db = await database;
    return await db.delete(
      'cart_items',
      where: 'userId = ?',
      whereArgs: [userId],
    );
  }

  // Order işlemleri
  Future<int> insertOrder(Order order, String userId) async {
    final db = await database;
    final orderData = order.toJson();
    orderData['userId'] = userId;
    await db.insert('orders', orderData);
    // Order items'ları ekle
    if (order.items != null) {
      for (var item in order.items!) {
        final itemData = item.toJson();
        itemData['orderId'] = order.id;
        await db.insert('order_items', itemData);
      }
    }
    return 1;
  }

  Future<List<Order>> getOrders(String userId) async {
    final db = await database;
    final List<Map<String, dynamic>> orderMaps = await db.query(
      'orders',
      where: 'userId = ?',
      whereArgs: [userId],
      orderBy: 'orderDate DESC',
    );
    List<Order> orders = [];
    for (var orderMap in orderMaps) {
      final List<Map<String, dynamic>> itemMaps = await db.query(
        'order_items',
        where: 'orderId = ?',
        whereArgs: [orderMap['id']],
      );
      final items = List.generate(
        itemMaps.length,
        (i) => CartItem.fromJson(itemMaps[i]),
      );
      final order = Order(
        id: orderMap['id'] ?? '',
        items: items,
        totalAmount: (orderMap['totalAmount'] ?? 0).toDouble(),
        status: orderMap['status'] ?? '',
        orderDate: DateTime.parse(
          orderMap['orderDate'] ?? DateTime.now().toIso8601String(),
        ),
        shippingAddress: orderMap['shippingAddress'],
        paymentMethod: orderMap['paymentMethod'],
      );
      orders.add(order);
    }
    return orders;
  }

  Future<int> updateOrderStatus(String orderId, String status) async {
    final db = await database;
    return await db.update(
      'orders',
      {'status': status},
      where: 'id = ?',
      whereArgs: [orderId],
    );
  }

  // Favorites işlemleri
  Future<int> insertFavorite(
    Map<String, dynamic> product,
    String userId,
  ) async {
    final db = await database;
    final data = {
      'productId': product['id'],
      'userId': userId,
      'title': product['title'],
      'price': product['price'],
      'image': product['image'],
      'category': product['category'],
      'description': product['description'],
    };
    return await db.insert('favorites', data);
  }

  Future<List<Map<String, dynamic>>> getFavorites(String userId) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'favorites',
      where: 'userId = ?',
      whereArgs: [userId],
    );

    return maps
        .map(
          (map) => {
            'id': map['productId'],
            'title': map['title'],
            'price': map['price'],
            'image': map['image'],
            'category': map['category'],
            'description': map['description'],
          },
        )
        .toList();
  }

  Future<int> removeFavorite(int productId, String userId) async {
    final db = await database;
    return await db.delete(
      'favorites',
      where: 'productId = ? AND userId = ?',
      whereArgs: [productId, userId],
    );
  }

  Future<bool> isFavorite(int productId, String userId) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'favorites',
      where: 'productId = ? AND userId = ?',
      whereArgs: [productId, userId],
    );
    return maps.isNotEmpty;
  }

  Future<void> close() async {
    try {
      if (!_isWeb && _database != null) {
        await _database!.close();
        print('Veritabanı kapatıldı');
      }
    } catch (e) {
      print('Veritabanı kapatma hatası: $e');
    }
  }
}
