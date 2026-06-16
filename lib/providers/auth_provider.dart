import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user.dart';
import '../services/api_service.dart';

class AuthProvider extends ChangeNotifier {
  final SharedPreferences prefs;
  UserModel? _user;
  String? _token;
  bool _isLoading = false;
  String? _error;
  List<String> _favoriteIds = [];

  AuthProvider(this.prefs) {
    _loadFromPrefs();
  }

  UserModel? get user => _user;
  String? get token => _token;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isLoggedIn => _token != null && _user != null;
  List<String> get favoriteIds => _favoriteIds;

  void _loadFromPrefs() {
    _token = prefs.getString('token');
    final userJson = prefs.getString('user');
    if (userJson != null) {
      try {
        _user = UserModel.fromJson(jsonDecode(userJson));
      } catch (_) {}
    }
    _favoriteIds = prefs.getStringList('favorites') ?? [];
  }

  Future<bool> login(String email, String password) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      // Demo mode without backend
      if (email == 'test@example.com' && password == 'test123') {
        _user = UserModel(
          id: 'demo_user',
          name: 'Demo User',
          email: email,
          phone: '01700000000',
          address: 'Dhaka, Bangladesh',
          district: 'Dhaka',
        );
        _token = 'demo_token_123';
        await _saveToPrefs();
        _isLoading = false;
        notifyListeners();
        return true;
      }

      final response = await ApiService.login(email, password);
      if (response['success'] == true) {
        _token = response['token'];
        _user = UserModel.fromJson(response['user']);
        await _saveToPrefs();
        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        _error = response['message'] ?? 'Login failed';
        _isLoading = false;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _error = 'Connection error. Use test@example.com / test123 for demo.';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> register(String name, String email, String password) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      final response = await ApiService.register(name, email, password);
      if (response['success'] == true) {
        _token = response['token'];
        _user = UserModel.fromJson(response['user']);
        await _saveToPrefs();
        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        _error = response['message'] ?? 'Registration failed';
        _isLoading = false;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _error = 'Connection error. Please try again.';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> forgotPassword(String email) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      final response = await ApiService.forgotPassword(email);
      _isLoading = false;
      notifyListeners();
      return response['success'] == true;
    } catch (e) {
      _error = 'Connection error.';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateProfile(Map<String, dynamic> data) async {
    _isLoading = true;
    notifyListeners();
    try {
      final response = await ApiService.updateProfile(data);
      if (response['success'] == true) {
        _user = UserModel.fromJson(response['user']);
        await _saveToPrefs();
        _isLoading = false;
        notifyListeners();
        return true;
      }
      // Update locally for demo
      if (_user != null) {
        _user = _user!.copyWith(
          name: data['name'] ?? _user!.name,
          phone: data['phone'] ?? _user!.phone,
          address: data['address'] ?? _user!.address,
          district: data['district'] ?? _user!.district,
        );
        await _saveToPrefs();
      }
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      if (_user != null) {
        _user = _user!.copyWith(
          name: data['name'] ?? _user!.name,
          phone: data['phone'] ?? _user!.phone,
          address: data['address'] ?? _user!.address,
          district: data['district'] ?? _user!.district,
        );
        await _saveToPrefs();
      }
      _isLoading = false;
      notifyListeners();
      return true;
    }
  }

  void toggleFavorite(String productId) {
    if (_favoriteIds.contains(productId)) {
      _favoriteIds.remove(productId);
    } else {
      _favoriteIds.add(productId);
    }
    prefs.setStringList('favorites', _favoriteIds);
    notifyListeners();
  }

  bool isFavorite(String productId) => _favoriteIds.contains(productId);

  void logout() {
    _user = null;
    _token = null;
    prefs.remove('token');
    prefs.remove('user');
    notifyListeners();
  }

  Future<void> _saveToPrefs() async {
    if (_token != null) prefs.setString('token', _token!);
    if (_user != null) {
      prefs.setString('user', jsonEncode(_user!.toJson()));
    }
  }
}
