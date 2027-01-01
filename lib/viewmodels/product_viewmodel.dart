import 'package:flutter/foundation.dart';
import '../models/product.dart';
import '../services/product_service.dart';

class ProductViewModel extends ChangeNotifier {
  final ProductService _productService;
  bool _disposed = false;
  List<Product> _products = [];
  List<Product> _filteredProducts = [];
  Product? _selectedProduct;
  bool _isLoading = false;
  String? _error;
  String _searchQuery = '';
  String _selectedCategory = '';

  List<Product> get products => List.unmodifiable(_products);
  List<Product> get filteredProducts => List.unmodifiable(_filteredProducts);
  Product? get selectedProduct => _selectedProduct;
  bool get isLoading => _isLoading;
  String? get error => _error;
  String get searchQuery => _searchQuery;
  String get selectedCategory => _selectedCategory;

  ProductViewModel({ProductService? service})
    : _productService = service ?? ProductService() {
    loadProducts();
  }

  Future<void> loadProducts() async {
    if (_isLoading || _disposed) return;
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      _products = await _productService.getProducts();
      _applyFilters();
    } catch (_) {
      _error = 'Ürünler yüklenemedi. Bağlantınızı kontrol edip tekrar deneyin.';
    } finally {
      _isLoading = false;
      if (!_disposed) notifyListeners();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }

  void setSelectedProduct(Product product) {
    _selectedProduct = product;
    notifyListeners();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    _applyFilters();
  }

  void setSelectedCategory(String category) {
    _selectedCategory = category;
    _applyFilters();
  }

  void _applyFilters() {
    _filteredProducts =
        _products.where((product) {
          bool matchesSearch =
              _searchQuery.isEmpty ||
              product.title.toLowerCase().contains(
                _searchQuery.toLowerCase(),
              ) ||
              product.description.toLowerCase().contains(
                _searchQuery.toLowerCase(),
              );

          bool matchesCategory =
              _selectedCategory.isEmpty ||
              product.category.toLowerCase() == _selectedCategory.toLowerCase();

          return matchesSearch && matchesCategory;
        }).toList();
    if (!_isLoading && !_disposed) notifyListeners();
  }

  List<String> get categories {
    final categories =
        _products.map((product) => product.category).toSet().toList();
    categories.sort();
    return categories;
  }

  List<Product> getProductsByCategory(String category) {
    return _products.where((product) => product.category == category).toList();
  }

  Future<void> refreshProducts() async {
    await loadProducts();
  }
}
