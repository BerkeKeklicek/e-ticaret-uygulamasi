// ignore: unused_import
// ignore_for_file: avoid_print

// ignore: unused_import
import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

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
          print('🌐 API İsteği: ${options.method} ${options.path}');
          print('📡 Headers: ${options.headers}');
          handler.next(options);
        },
        onResponse: (response, handler) {
          print(
            '✅ API Yanıtı: ${response.statusCode} ${response.requestOptions.path}',
          );
          print('📊 Response Size: ${response.data.toString().length} bytes');
          handler.next(response);
        },
        onError: (error, handler) {
          print(
            '❌ API Hatası: ${error.response?.statusCode} ${error.requestOptions.path}',
          );
          print('🔍 Hata Tipi: ${error.type}');
          print('📝 Hata Mesajı: ${error.message}');
          if (error.response != null) {
            print('📄 Response Data: ${error.response!.data}');
            print('📋 Response Headers: ${error.response!.headers}');
          }
          handler.next(error);
        },
      ),
    );

    _dio.interceptors.add(
      RetryInterceptor(
        dio: _dio,
        logPrint: print,
        retries: 3,
        retryDelays: const [
          Duration(seconds: 1),
          Duration(seconds: 2),
          Duration(seconds: 4),
        ],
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
      case 405:
        return 'Bu HTTP metodu desteklenmiyor.';
      case 408:
        return 'İstek zaman aşımına uğradı. Lütfen tekrar deneyin.';
      case 429:
        return 'Çok fazla istek gönderildi. Lütfen biraz bekleyip tekrar deneyin.';
      case 500:
        return 'Sunucu hatası. Lütfen daha sonra tekrar deneyin.';
      case 502:
        return 'Sunucu geçici olarak kullanılamıyor. Lütfen daha sonra tekrar deneyin.';
      case 503:
        return 'Servis geçici olarak kullanılamıyor. Bakım çalışması olabilir.';
      case 504:
        return 'Gateway zaman aşımı. Lütfen daha sonra tekrar deneyin.';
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

  Future<List<Map<String, dynamic>>> fetchProducts() async {
    try {
      final response = await _dio.get('/products');

      if (response.statusCode == 200) {
        final List<dynamic> data = response.data;
        print('📦 ${data.length} ürün başarıyla yüklendi');
        return data.map((item) => item as Map<String, dynamic>).toList();
      } else {
        throw DioException(
          requestOptions: response.requestOptions,
          response: response,
          message: 'Ürünler yüklenemedi. Status: ${response.statusCode}',
        );
      }
    } on DioException catch (e) {
      final errorMessage = _getErrorMessage(e);
      print('❌ Ürün yükleme hatası: $errorMessage');
      throw Exception(errorMessage);
    } catch (e) {
      print('💥 Beklenmeyen hata: $e');
      throw Exception('Beklenmeyen bir hata oluştu: $e');
    }
  }

  Future<List<String>> fetchCategories() async {
    try {
      final response = await _dio.get('/products/categories');

      if (response.statusCode == 200) {
        final List<dynamic> data = response.data;
        print('🏷️ ${data.length} kategori başarıyla yüklendi');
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
      print('❌ Kategori yükleme hatası: $errorMessage');
      throw Exception(errorMessage);
    } catch (e) {
      print('💥 Beklenmeyen hata: $e');
      throw Exception('Beklenmeyen bir hata oluştu: $e');
    }
  }

  Future<Map<String, dynamic>> fetchProductById(int id) async {
    try {
      final response = await _dio.get('/products/$id');

      if (response.statusCode == 200) {
        final data = response.data;
        print('📦 Ürün detayı başarıyla yüklendi: ID $id');
        return data as Map<String, dynamic>;
      } else {
        throw DioException(
          requestOptions: response.requestOptions,
          response: response,
          message: 'Ürün detayı yüklenemedi. Status: ${response.statusCode}',
        );
      }
    } on DioException catch (e) {
      final errorMessage = _getErrorMessage(e);
      print('❌ Ürün detayı yükleme hatası: $errorMessage');
      throw Exception(errorMessage);
    } catch (e) {
      print('💥 Beklenmeyen hata: $e');
      throw Exception('Beklenmeyen bir hata oluştu: $e');
    }
  }
}

class RetryInterceptor extends Interceptor {
  final Dio dio;
  final Function(String) logPrint;
  final int retries;
  final List<Duration> retryDelays;

  RetryInterceptor({
    required this.dio,
    required this.logPrint,
    this.retries = 3,
    this.retryDelays = const [
      Duration(seconds: 1),
      Duration(seconds: 2),
      Duration(seconds: 4),
    ],
  });

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    var extra = err.requestOptions.extra;
    var retryCount = extra['retryCount'] ?? 0;

    if (_shouldRetry(err) && retryCount < retries) {
      logPrint(
        '🔄 Retry ${retryCount + 1}/$retries: ${err.requestOptions.path}',
      );

      await Future.delayed(retryDelays[retryCount]);

      extra['retryCount'] = retryCount + 1;

      try {
        final response = await dio.fetch(err.requestOptions);
        handler.resolve(response);
        return;
      } catch (e) {
        logPrint('❌ Retry başarısız: $e');
      }
    }

    handler.next(err);
  }

  bool _shouldRetry(DioException err) {
    return err.type == DioExceptionType.connectionTimeout ||
        err.type == DioExceptionType.receiveTimeout ||
        err.type == DioExceptionType.connectionError ||
        err.response?.statusCode == 500 ||
        err.response?.statusCode == 502 ||
        err.response?.statusCode == 503 ||
        err.response?.statusCode == 504;
  }
}
