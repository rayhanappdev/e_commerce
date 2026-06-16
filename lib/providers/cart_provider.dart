import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/cart_item.dart';
import '../models/product.dart';
import '../utils/constants.dart';

class CartProvider extends ChangeNotifier {
  final SharedPreferences prefs;
  List<CartItem> _items = [];

  CartProvider(this.prefs) {
    _loadCart();
  }

  List<CartItem> get items => _items;
  int get itemCount => _items.length;
  int get totalQuantity =>
      _items.fold(0, (sum, item) => sum + item.quantity);

  double get subtotal =>
      _items.fold(0, (sum, item) => sum + item.totalPrice);

  double get deliveryCharge {
    if (subtotal >= AppConstants.freeDeliveryAbove) return 0;
    return subtotal > 0 ? AppConstants.deliveryCharge : 0;
  }

  double get total => subtotal + deliveryCharge;

  void _loadCart() {
    final cartJson = prefs.getString('cart');
    if (cartJson != null) {
      try {
        final List<dynamic> list = jsonDecode(cartJson);
        _items = list.map((e) => CartItem.fromJson(e)).toList();
      } catch (_) {}
    }
  }

  void _saveCart() {
    prefs.setString('cart', jsonEncode(_items.map((e) => e.toJson()).toList()));
  }

  void addItem(Product product, {int quantity = 1}) {
    final existingIndex =
    _items.indexWhere((item) => item.product.id == product.id);
    if (existingIndex >= 0) {
      _items[existingIndex].quantity += quantity;
    } else {
      _items.add(CartItem(product: product, quantity: quantity));
    }
    _saveCart();
    notifyListeners();
  }

  void removeItem(String productId) {
    _items.removeWhere((item) => item.product.id == productId);
    _saveCart();
    notifyListeners();
  }

  void incrementQuantity(String productId) {
    final index = _items.indexWhere((item) => item.product.id == productId);
    if (index >= 0) {
      if (_items[index].quantity < _items[index].product.stock) {
        _items[index].quantity++;
        _saveCart();
        notifyListeners();
      }
    }
  }

  void decrementQuantity(String productId) {
    final index = _items.indexWhere((item) => item.product.id == productId);
    if (index >= 0) {
      if (_items[index].quantity > 1) {
        _items[index].quantity--;
      } else {
        _items.removeAt(index);
      }
      _saveCart();
      notifyListeners();
    }
  }

  bool isInCart(String productId) =>
      _items.any((item) => item.product.id == productId);

  int getQuantity(String productId) {
    final index = _items.indexWhere((item) => item.product.id == productId);
    if (index >= 0) return _items[index].quantity;
    return 0;
  }

  void clearCart() {
    _items.clear();
    _saveCart();
    notifyListeners();
  }
}