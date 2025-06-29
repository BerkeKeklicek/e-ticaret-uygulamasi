// ignore_for_file: avoid_print, unused_import, unused_field, duplicate_ignore

import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
// ignore: unused_import
import 'package:path_provider/path_provider.dart';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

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
      String path = join(await getDatabasesPath(), 'favorites.db');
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
      await db.execute('''
        CREATE TABLE favorites(
          id INTEGER PRIMARY KEY,
          product_id INTEGER UNIQUE,
          product_data TEXT,
          created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
        )
      ''');
      print('Favoriler tablosu oluşturuldu');
    } catch (e) {
      print('Tablo oluşturma hatası: $e');
    }
  }

  Future<int> insertFavorite(Map<String, dynamic> product) async {
    try {
      print('insertFavorite çağrıldı - Ürün ID: ${product['id']}');
      return await _insertFavoriteSharedPrefs(product);
    } catch (e) {
      print('Favori ekleme hatası: $e');
      return -1;
    }
  }

  Future<int> _insertFavoriteSharedPrefs(Map<String, dynamic> product) async {
    try {
      print(
        'SharedPreferences ile favori ekleniyor - Ürün ID: ${product['id']}',
      );
      final prefs = await SharedPreferences.getInstance();
      final favorites = prefs.getStringList('favorites') ?? [];
      final productJson = json.encode(product);

      bool alreadyExists = favorites.any((favorite) {
        try {
          final existingProduct = json.decode(favorite);
          return existingProduct['id'] == product['id'];
        } catch (e) {
          return false;
        }
      });

      if (!alreadyExists) {
        favorites.add(productJson);
        await prefs.setStringList('favorites', favorites);
        print(
          'Favori başarıyla eklendi. Toplam favori sayısı: ${favorites.length}',
        );
        return 1;
      } else {
        print('Ürün zaten favorilerde');
        return 0;
      }
    } catch (e) {
      print('SharedPreferences favori ekleme hatası: $e');
      return -1;
    }
  }

  Future<int> deleteFavorite(int productId) async {
    try {
      print('deleteFavorite çağrıldı - Ürün ID: $productId');
      return await _deleteFavoriteSharedPrefs(productId);
    } catch (e) {
      print('Favori silme hatası: $e');
      return -1;
    }
  }

  Future<int> _deleteFavoriteSharedPrefs(int productId) async {
    try {
      print('SharedPreferences ile favori siliniyor - Ürün ID: $productId');
      final prefs = await SharedPreferences.getInstance();
      final favorites = prefs.getStringList('favorites') ?? [];
      final initialLength = favorites.length;

      final updatedFavorites =
          favorites.where((favorite) {
            try {
              final product = json.decode(favorite);
              return product['id'] != productId;
            } catch (e) {
              return true;
            }
          }).toList();

      await prefs.setStringList('favorites', updatedFavorites);
      final deletedCount = initialLength - updatedFavorites.length;
      print('Favori silindi. Silinen sayı: $deletedCount');
      return deletedCount;
    } catch (e) {
      print('SharedPreferences favori silme hatası: $e');
      return -1;
    }
  }

  Future<List<Map<String, dynamic>>> getFavorites() async {
    try {
      print('getFavorites çağrıldı');
      return await _getFavoritesSharedPrefs();
    } catch (e) {
      print('Favorileri getirme hatası: $e');
      return [];
    }
  }

  Future<List<Map<String, dynamic>>> _getFavoritesSharedPrefs() async {
    try {
      print('SharedPreferences\'dan favoriler getiriliyor');
      final prefs = await SharedPreferences.getInstance();
      final favorites = prefs.getStringList('favorites') ?? [];
      print('SharedPreferences\'dan ${favorites.length} favori bulundu');

      final result = <Map<String, dynamic>>[];
      for (String favorite in favorites) {
        try {
          final product = json.decode(favorite) as Map<String, dynamic>;
          result.add(product);
        } catch (e) {
          print('Hatalı favori JSON: $favorite');
          continue;
        }
      }

      print('Favoriler dönüştürüldü. Sonuç sayısı: ${result.length}');
      return result;
    } catch (e) {
      print('SharedPreferences favorileri getirme hatası: $e');
      return [];
    }
  }

  Future<bool> isFavorite(int productId) async {
    try {
      print('isFavorite kontrol ediliyor - Ürün ID: $productId');
      return await _isFavoriteSharedPrefs(productId);
    } catch (e) {
      print('Favori kontrol hatası: $e');
      return false;
    }
  }

  Future<bool> _isFavoriteSharedPrefs(int productId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final favorites = prefs.getStringList('favorites') ?? [];

      bool isFav = favorites.any((favorite) {
        try {
          final product = json.decode(favorite);
          return product['id'] == productId;
        } catch (e) {
          return false;
        }
      });

      print('SharedPreferences favori kontrol sonucu: $isFav');
      return isFav;
    } catch (e) {
      print('SharedPreferences favori kontrol hatası: $e');
      return false;
    }
  }

  Future<int> clearFavorites() async {
    try {
      print('clearFavorites çağrıldı');
      return await _clearFavoritesSharedPrefs();
    } catch (e) {
      print('Favorileri temizleme hatası: $e');
      return -1;
    }
  }

  Future<int> _clearFavoritesSharedPrefs() async {
    try {
      print('SharedPreferences favorileri temizleniyor');
      final prefs = await SharedPreferences.getInstance();
      final favorites = prefs.getStringList('favorites') ?? [];
      final count = favorites.length;
      await prefs.remove('favorites');
      print('Favoriler temizlendi. Silinen sayı: $count');
      return count;
    } catch (e) {
      print('SharedPreferences favorileri temizleme hatası: $e');
      return -1;
    }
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
