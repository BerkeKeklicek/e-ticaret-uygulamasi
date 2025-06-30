import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import '../models/product.dart';

class ProductService {
  static const String _baseUrl = 'https://fakestoreapi.com';
  late final Dio _dio;

  ProductService() {
    _dio = Dio(
      BaseOptions(
        baseUrl: _baseUrl,
        connectTimeout: const Duration(seconds: 15),
        receiveTimeout: const Duration(seconds: 15),
        sendTimeout: const Duration(seconds: 15),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'User-Agent':
              kIsWeb
                  ? 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/119.0.0.0 Safari/537.36'
                  : 'Mozilla/5.0 (Linux; Android 13; Mobile) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/119.0.0.0 Mobile Safari/537.36',
        },
      ),
    );

    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          // print('🌐 API İsteği: ${options.method} ${options.path}');
          handler.next(options);
        },
        onResponse: (response, handler) {
          // print(
          //   '✅ API Yanıtı: ${response.statusCode} ${response.requestOptions.path}',
          // );
          handler.next(response);
        },
        onError: (error, handler) {
          // print(
          //   '❌ API Hatası: ${error.response?.statusCode} ${error.requestOptions.path}',
          // );
          handler.next(error);
        },
      ),
    );
  }

  String _getErrorMessage(DioException e) {
    switch (e.response?.statusCode) {
      case 400:
        return 'Geçersiz istek. Lütfen parametrelerinizi kontrol edin ve tekrar deneyin.';
      case 401:
        return 'Yetkilendirme hatası. Oturum süreniz dolmuş olabilir.';
      case 403:
        return 'Erişim reddedildi. Bu kaynağa erişim yetkiniz bulunmuyor.';
      case 404:
        return 'İstenen kaynak bulunamadı. URL\'yi kontrol edin.';
      case 500:
        return 'Sunucu hatası. Lütfen daha sonra tekrar deneyin.';
      default:
        switch (e.type) {
          case DioExceptionType.connectionTimeout:
            return 'Bağlantı zaman aşımı. İnternet bağlantınızı kontrol edin.';
          case DioExceptionType.sendTimeout:
            return 'Gönderme zaman aşımı. İnternet bağlantınız yavaş olabilir.';
          case DioExceptionType.receiveTimeout:
            return 'Yanıt zaman aşımı. Sunucu yavaş yanıt veriyor.';
          case DioExceptionType.badResponse:
            return 'Sunucu geçersiz yanıt verdi. Lütfen tekrar deneyin.';
          case DioExceptionType.cancel:
            return 'İstek iptal edildi.';
          case DioExceptionType.connectionError:
            return 'Bağlantı hatası. İnternet bağlantınızı kontrol edin.';
          case DioExceptionType.unknown:
            return 'Bilinmeyen bir hata oluştu. Lütfen tekrar deneyin.';
          default:
            return 'Beklenmeyen bir hata oluştu.';
        }
    }
  }

  Future<List<Product>> getProducts() async {
    try {
      final response = await _dio.get('/products');

      if (response.statusCode == 200) {
        final List<dynamic> data = response.data;
        // print('📦 ${data.length} ürün başarıyla yüklendi');
        return data.map((item) => Product.fromJson(item)).toList();
      } else {
        throw DioException(
          requestOptions: response.requestOptions,
          response: response,
          message: 'Ürünler yüklenemedi. Status: ${response.statusCode}',
        );
      }
    } on DioException catch (e) {
      final errorMessage = _getErrorMessage(e);
      // print('❌ Ürün yükleme hatası: $errorMessage');
      throw Exception(errorMessage);
    } catch (e) {
      // print('💥 Beklenmeyen hata: $e');
      throw Exception('Beklenmeyen bir hata oluştu: $e');
    }
  }

  Future<List<String>> getCategories() async {
    try {
      final response = await _dio.get('/products/categories');

      if (response.statusCode == 200) {
        final List<dynamic> data = response.data;
        // print('🏷️ ${data.length} kategori başarıyla yüklendi');
        return data.map((item) => item.toString()).toList();
      } else {
        throw DioException(
          requestOptions: response.requestOptions,
          response: response,
          message: 'Kategoriler yüklenemedi. Status: ${response.statusCode}',
        );
      }
    } on DioException catch (e) {
      final errorMessage = _getErrorMessage(e);
      // print('❌ Kategori yükleme hatası: $errorMessage');
      throw Exception(errorMessage);
    } catch (e) {
      // print('💥 Beklenmeyen hata: $e');
      throw Exception('Beklenmeyen bir hata oluştu: $e');
    }
  }

  Future<Product> getProductById(int id) async {
    try {
      final response = await _dio.get('/products/$id');

      if (response.statusCode == 200) {
        final data = response.data;
        // print('📦 Ürün detayı başarıyla yüklendi: ID $id');
        return Product.fromJson(data);
      } else {
        throw DioException(
          requestOptions: response.requestOptions,
          response: response,
          message: 'Ürün detayı yüklenemedi. Status: ${response.statusCode}',
        );
      }
    } on DioException catch (e) {
      final errorMessage = _getErrorMessage(e);
      // print('❌ Ürün detayı yükleme hatası: $errorMessage');
      throw Exception(errorMessage);
    } catch (e) {
      // print('💥 Beklenmeyen hata: $e');
      throw Exception('Beklenmeyen bir hata oluştu: $e');
    }
  }
}
