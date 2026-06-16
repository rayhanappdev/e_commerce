import 'package:flutter/foundation.dart';
import '../models/product.dart';
import '../services/api_service.dart';

class ProductProvider extends ChangeNotifier {
  List<Product> _products = [];
  List<Product> _filteredProducts = [];
  bool _isLoading = false;
  bool _hasMore = true;
  int _currentPage = 1;
  String _searchQuery = '';
  String _selectedCategory = '';
  String? _error;

  List<Product> get products => _filteredProducts;
  bool get isLoading => _isLoading;
  bool get hasMore => _hasMore;
  String get searchQuery => _searchQuery;
  String get selectedCategory => _selectedCategory;
  String? get error => _error;

  ProductProvider() {
    loadProducts(refresh: true);
  }

  Future<void> loadProducts({bool refresh = false}) async {
    if (_isLoading) return;
    if (refresh) {
      _currentPage = 1;
      _hasMore = true;
      _products = [];
    }
    if (!_hasMore) return;

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await ApiService.getProducts(
        page: _currentPage,
        limit: 10,
        search: _searchQuery.isNotEmpty ? _searchQuery : null,
        category: _selectedCategory.isNotEmpty ? _selectedCategory : null,
      );

      if (response['success'] == true) {
        final newProducts = (response['products'] as List<dynamic>)
            .map((e) => Product.fromJson(e))
            .toList();
        _products.addAll(newProducts);
        _filteredProducts = _products;
        _hasMore = newProducts.length == 10;
        _currentPage++;
      } else {
        // Fallback to dummy data
        if (_products.isEmpty) {
          _products = Product.getDummyProducts();
          _filteredProducts = _applyFilters(_products);
          _hasMore = false;
        }
      }
    } catch (e) {
      // Use dummy data when API is unavailable
      if (_products.isEmpty) {
        _products = Product.getDummyProducts();
        _filteredProducts = _applyFilters(_products);
        _hasMore = false;
      }
    }

    _isLoading = false;
    notifyListeners();
  }

  List<Product> _applyFilters(List<Product> products) {
    var result = products;
    if (_searchQuery.isNotEmpty) {
      result = result
          .where((p) =>
      p.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          p.category.toLowerCase().contains(_searchQuery.toLowerCase()))
          .toList();
    }
    if (_selectedCategory.isNotEmpty) {
      result =
          result.where((p) => p.category == _selectedCategory).toList();
    }
    return result;
  }

  void search(String query) {
    _searchQuery = query;
    _filteredProducts = _applyFilters(_products);
    if (_products.isNotEmpty) {
      notifyListeners();
    } else {
      loadProducts(refresh: true);
    }
  }

  void filterByCategory(String category) {
    _selectedCategory = category == _selectedCategory ? '' : category;
    _filteredProducts = _applyFilters(_products);
    notifyListeners();
  }

  void clearFilters() {
    _searchQuery = '';
    _selectedCategory = '';
    _filteredProducts = _products;
    notifyListeners();
  }

  Future<Product?> getProductById(String id) async {
    // Check local first
    final local = _products.where((p) => p.id == id).toList();
    if (local.isNotEmpty) return local.first;

    try {
      final response = await ApiService.getProductById(id);
      if (response['success'] == true) {
        return Product.fromJson(response['product']);
      }
    } catch (_) {}
    return null;
  }
}