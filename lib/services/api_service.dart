import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../utils/constants.dart';

class ApiService {
  static String get baseUrl => AppConstants.baseUrl;

  static Future<Map<String, String>> _getHeaders({bool auth = false}) async {
    final headers = {'Content-Type': 'application/json'};
    if (auth) {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token');
      if (token != null) {
        headers['Authorization'] = 'Bearer $token';
      }
    }
    return headers;
  }

  // Auth APIs
  static Future<Map<String, dynamic>> register(
      String name, String email, String password) async {
    final response = await http.post(
      Uri.parse('$baseUrl/auth/register'),
      headers: await _getHeaders(),
      body: jsonEncode({'name': name, 'email': email, 'password': password}),
    );
    return jsonDecode(response.body);
  }

  static Future<Map<String, dynamic>> login(
      String email, String password) async {
    final response = await http.post(
      Uri.parse('$baseUrl/auth/login'),
      headers: await _getHeaders(),
      body: jsonEncode({'email': email, 'password': password}),
    );
    return jsonDecode(response.body);
  }

  static Future<Map<String, dynamic>> forgotPassword(String email) async {
    final response = await http.post(
      Uri.parse('$baseUrl/auth/forgot-password'),
      headers: await _getHeaders(),
      body: jsonEncode({'email': email}),
    );
    return jsonDecode(response.body);
  }

  static Future<Map<String, dynamic>> getProfile() async {
    final response = await http.get(
      Uri.parse('$baseUrl/auth/me'),
      headers: await _getHeaders(auth: true),
    );
    return jsonDecode(response.body);
  }

  static Future<Map<String, dynamic>> updateProfile(
      Map<String, dynamic> data) async {
    final response = await http.put(
      Uri.parse('$baseUrl/auth/profile'),
      headers: await _getHeaders(auth: true),
      body: jsonEncode(data),
    );
    return jsonDecode(response.body);
  }

  // Product APIs
  static Future<Map<String, dynamic>> getProducts({
    int page = 1,
    int limit = 10,
    String? search,
    String? category,
  }) async {
    var queryParams = 'page=$page&limit=$limit';
    if (search != null && search.isNotEmpty) queryParams += '&search=$search';
    if (category != null && category.isNotEmpty) {
      queryParams += '&category=$category';
    }
    final response = await http.get(
      Uri.parse('$baseUrl/products?$queryParams'),
      headers: await _getHeaders(),
    );
    return jsonDecode(response.body);
  }

  static Future<Map<String, dynamic>> getProductById(String id) async {
    final response = await http.get(
      Uri.parse('$baseUrl/products/$id'),
      headers: await _getHeaders(),
    );
    return jsonDecode(response.body);
  }

  // Order APIs
  static Future<Map<String, dynamic>> placeOrder(
      Map<String, dynamic> orderData) async {
    final response = await http.post(
      Uri.parse('$baseUrl/orders'),
      headers: await _getHeaders(auth: true),
      body: jsonEncode(orderData),
    );
    return jsonDecode(response.body);
  }

  static Future<Map<String, dynamic>> getMyOrders() async {
    final response = await http.get(
      Uri.parse('$baseUrl/orders/my-orders'),
      headers: await _getHeaders(auth: true),
    );
    return jsonDecode(response.body);
  }

  // Coupon API
  static Future<Map<String, dynamic>> verifyCoupon(String code) async {
    final response = await http.get(
      Uri.parse('$baseUrl/coupons/verify?code=$code'),
      headers: await _getHeaders(auth: true),
    );
    return jsonDecode(response.body);
  }
}