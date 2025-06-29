// ignore_for_file: avoid_print

import 'package:flutter_bloc/flutter_bloc.dart';
import 'database_helper.dart';

class FavoritesState {
  final List<Map<String, dynamic>> favoriteProducts;
  final bool isLoading;
  final String? error;

  FavoritesState({
    required this.favoriteProducts,
    this.isLoading = false,
    this.error,
  });
}

class FavoritesCubit extends Cubit<FavoritesState> {
  final DatabaseHelper _databaseHelper = DatabaseHelper();

  FavoritesCubit() : super(FavoritesState(favoriteProducts: [])) {
    loadFavorites();
  }

  Future<void> loadFavorites() async {
    try {
      print('FavoritesCubit: Favoriler yükleniyor...');
      emit(
        FavoritesState(
          favoriteProducts: state.favoriteProducts,
          isLoading: true,
          error: null,
        ),
      );

      final products = await _databaseHelper.getFavorites();
      print('FavoritesCubit: ${products.length} favori yüklendi');

      emit(
        FavoritesState(
          favoriteProducts: products,
          isLoading: false,
          error: null,
        ),
      );
    } catch (e) {
      print('FavoritesCubit: Favoriler yüklenirken hata: $e');
      emit(
        FavoritesState(
          favoriteProducts: state.favoriteProducts,
          isLoading: false,
          error: e.toString(),
        ),
      );
    }
  }

  Future<void> toggleFavorite(Map<String, dynamic> product) async {
    try {
      print(
        'FavoritesCubit: toggleFavorite çağrıldı - Ürün ID: ${product['id']}',
      );

      // Loading state
      emit(
        FavoritesState(
          favoriteProducts: state.favoriteProducts,
          isLoading: true,
          error: null,
        ),
      );

      final isFavorite = await _databaseHelper.isFavorite(product['id']);
      print('FavoritesCubit: Ürün favori mi: $isFavorite');

      if (isFavorite) {
        print('FavoritesCubit: Favorilerden çıkarılıyor...');
        await _databaseHelper.deleteFavorite(product['id']);
      } else {
        print('FavoritesCubit: Favorilere ekleniyor...');
        final result = await _databaseHelper.insertFavorite(product);
        print('FavoritesCubit: Favori ekleme sonucu: $result');
      }

      print('FavoritesCubit: Favoriler yeniden yükleniyor...');
      await loadFavorites();
      print(
        'FavoritesCubit: Favoriler güncellendi. Toplam favori sayısı: ${state.favoriteProducts.length}',
      );
    } catch (e) {
      print('FavoritesCubit: Favori toggle hatası: $e');
      emit(
        FavoritesState(
          favoriteProducts: state.favoriteProducts,
          isLoading: false,
          error: e.toString(),
        ),
      );
    }
  }

  Future<void> removeFavorite(String productId) async {
    try {
      print('FavoritesCubit: removeFavorite çağrıldı - Ürün ID: $productId');

      emit(
        FavoritesState(
          favoriteProducts: state.favoriteProducts,
          isLoading: true,
          error: null,
        ),
      );

      await _databaseHelper.deleteFavorite(int.parse(productId));
      await loadFavorites();
      print('FavoritesCubit: Favori silindi ve liste güncellendi');
    } catch (e) {
      print('FavoritesCubit: Favori silme hatası: $e');
      emit(
        FavoritesState(
          favoriteProducts: state.favoriteProducts,
          isLoading: false,
          error: e.toString(),
        ),
      );
    }
  }

  Future<void> clearFavorites() async {
    try {
      print('FavoritesCubit: clearFavorites çağrıldı');

      emit(
        FavoritesState(
          favoriteProducts: state.favoriteProducts,
          isLoading: true,
          error: null,
        ),
      );

      await _databaseHelper.clearFavorites();
      emit(FavoritesState(favoriteProducts: [], isLoading: false, error: null));
      print('FavoritesCubit: Tüm favoriler temizlendi');
    } catch (e) {
      print('FavoritesCubit: Favorileri temizleme hatası: $e');
      emit(
        FavoritesState(
          favoriteProducts: state.favoriteProducts,
          isLoading: false,
          error: e.toString(),
        ),
      );
    }
  }

  Future<bool> isFavorite(int productId) async {
    try {
      return await _databaseHelper.isFavorite(productId);
    } catch (e) {
      print('FavoritesCubit: isFavorite kontrol hatası: $e');
      return false;
    }
  }
}
