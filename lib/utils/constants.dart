import 'package:flutter/material.dart';


class AppConstants {
  static const Color primaryColor = Color(0xFF4CAF50);
  static const Color secondaryColor = Color(0xFFFF9800);
  static const Color errorColor = Color(0xFFE53935);

  // Change this to your backend URL
  static const String baseUrl = 'http://localhost:5000/api';

  static const List<String> categories = [
    'Electronics',
    'Fashion',
    'Books',
    'Home & Kitchen',
    'Sports',
    'Beauty',
  ];

  static const List<String> categoryIcons = [
    '📱',
    '👗',
    '📚',
    '🏠',
    '⚽',
    '💄',
  ];

  static const List<String> bannerImages = [
    'https://picsum.photos/800/300?random=1',
    'https://picsum.photos/800/300?random=2',
    'https://picsum.photos/800/300?random=3',
  ];

  static const double deliveryCharge = 60.0;
  static const double freeDeliveryAbove = 1000.0;

  static const List<String> paymentMethods = [
    'Cash on Delivery',
    'bKash',
    'Nagad',
    'SSLCommerz',
  ];

  static const List<String> districts = [
    'Dhaka',
    'Chittagong',
    'Sylhet',
    'Rajshahi',
    'Khulna',
    'Barisal',
    'Rangpur',
    'Mymensingh',
    'Comilla',
    'Gazipur',
    'Narayanganj',
    'Cox\'s Bazar',
  ];
}