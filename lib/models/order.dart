import 'package:flutter/material.dart';
import 'cart_item.dart';

class Order {
  final String id;
  final String userId;
  final List<CartItem> items;
  final String deliveryName;
  final String deliveryPhone;
  final String deliveryDistrict;
  final String deliveryAddress;
  final double subtotal;
  final double deliveryCharge;
  final double discount;
  final double total;
  final String paymentMethod;
  final String status;
  final String? couponCode;
  final DateTime? createdAt;

  Order({
    required this.id,
    required this.userId,
    required this.items,
    required this.deliveryName,
    required this.deliveryPhone,
    required this.deliveryDistrict,
    required this.deliveryAddress,
    required this.subtotal,
    required this.deliveryCharge,
    this.discount = 0,
    required this.total,
    required this.paymentMethod,
    this.status = 'Pending',
    this.couponCode,
    this.createdAt,
  });

  factory Order.fromJson(Map<String, dynamic> json) {
    final itemsList = (json['items'] as List<dynamic>?)
        ?.map((item) => CartItem.fromJson(item))
        .toList() ??
        [];
    return Order(
      id: json['_id']?.toString() ?? json['id']?.toString() ?? '',
      userId: json['userId']?.toString() ?? '',
      items: itemsList,
      deliveryName: json['deliveryName'] ?? '',
      deliveryPhone: json['deliveryPhone'] ?? '',
      deliveryDistrict: json['deliveryDistrict'] ?? '',
      deliveryAddress: json['deliveryAddress'] ?? '',
      subtotal: (json['subtotal'] ?? 0).toDouble(),
      deliveryCharge: (json['deliveryCharge'] ?? 0).toDouble(),
      discount: (json['discount'] ?? 0).toDouble(),
      total: (json['total'] ?? 0).toDouble(),
      paymentMethod: json['paymentMethod'] ?? '',
      status: json['status'] ?? 'Pending',
      couponCode: json['couponCode'],
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'userId': userId,
      'items': items.map((e) => e.toJson()).toList(),
      'deliveryName': deliveryName,
      'deliveryPhone': deliveryPhone,
      'deliveryDistrict': deliveryDistrict,
      'deliveryAddress': deliveryAddress,
      'subtotal': subtotal,
      'deliveryCharge': deliveryCharge,
      'discount': discount,
      'total': total,
      'paymentMethod': paymentMethod,
      'status': status,
      'couponCode': couponCode,
    };
  }

  static Color getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return const Color(0xFFFFA726);
      case 'processing':
        return const Color(0xFF42A5F5);
      case 'shipped':
        return const Color(0xFF7E57C2);
      case 'delivered':
        return const Color(0xFF66BB6A);
      case 'cancelled':
        return const Color(0xFFEF5350);
      default:
        return const Color(0xFF9E9E9E);
    }
  }
}