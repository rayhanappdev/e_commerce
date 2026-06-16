import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/order.dart';
import '../models/cart_item.dart';
import '../models/product.dart';
import '../providers/auth_provider.dart';
import '../services/api_service.dart';
import '../utils/helpers.dart';
import '../utils/constants.dart';

class MyOrdersScreen extends StatefulWidget {
  const MyOrdersScreen({super.key});

  @override
  State<MyOrdersScreen> createState() => _MyOrdersScreenState();
}

class _MyOrdersScreenState extends State<MyOrdersScreen> {
  List<Order> _orders = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadOrders();
  }

  Future<void> _loadOrders() async {
    setState(() => _isLoading = true);
    try {
      final response = await ApiService.getMyOrders();
      if (response['success'] == true) {
        setState(() {
          _orders = (response['orders'] as List)
              .map((e) => Order.fromJson(e))
              .toList();
        });
      }
    } catch (_) {
      // Show demo orders when API unavailable
      setState(() {
        _orders = _getDemoOrders();
      });
    }
    setState(() => _isLoading = false);
  }

  List<Order> _getDemoOrders() {
    return [
      Order(
        id: 'ORD-001',
        userId: 'demo_user',
        items: [
          CartItem(
            product: Product.getDummyProducts()[0],
            quantity: 1,
          ),
        ],
        deliveryName: 'Demo User',
        deliveryPhone: '01700000000',
        deliveryDistrict: 'Dhaka',
        deliveryAddress: 'Mirpur, Dhaka',
        subtotal: 42000,
        deliveryCharge: 0,
        total: 42000,
        paymentMethod: 'Cash on Delivery',
        status: 'Delivered',
        createdAt: DateTime.now().subtract(const Duration(days: 5)),
      ),
      Order(
        id: 'ORD-002',
        userId: 'demo_user',
        items: [
          CartItem(
            product: Product.getDummyProducts()[1],
            quantity: 2,
          ),
          CartItem(
            product: Product.getDummyProducts()[5],
            quantity: 1,
          ),
        ],
        deliveryName: 'Demo User',
        deliveryPhone: '01700000000',
        deliveryDistrict: 'Dhaka',
        deliveryAddress: 'Mirpur, Dhaka',
        subtotal: 2950,
        deliveryCharge: 60,
        total: 3010,
        paymentMethod: 'bKash',
        status: 'Processing',
        createdAt: DateTime.now().subtract(const Duration(days: 1)),
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('আমার অর্ডার')),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _orders.isEmpty
          ? Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.receipt_long_outlined,
                size: 80, color: Colors.grey.shade300),
            const SizedBox(height: 16),
            const Text('কোনো অর্ডার নেই',
                style:
                TextStyle(fontSize: 20, color: Colors.grey)),
          ],
        ),
      )
          : ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: _orders.length,
        itemBuilder: (ctx, i) {
          final order = _orders[i];
          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12)),
            child: InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: () => _showOrderDetails(order),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment:
                      MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'অর্ডার #${order.id}',
                          style: const TextStyle(
                              fontWeight: FontWeight.bold),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: Order.getStatusColor(
                                order.status)
                                .withOpacity(0.15),
                            borderRadius:
                            BorderRadius.circular(20),
                          ),
                          child: Text(
                            order.status,
                            style: TextStyle(
                              color: Order.getStatusColor(
                                  order.status),
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${order.items.length}টি আইটেম',
                      style:
                      const TextStyle(color: Colors.grey),
                    ),
                    if (order.createdAt != null)
                      Text(
                        Helpers.formatDate(order.createdAt!),
                        style:
                        const TextStyle(color: Colors.grey, fontSize: 12),
                      ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment:
                      MainAxisAlignment.spaceBetween,
                      children: [
                        Text(order.paymentMethod,
                            style: const TextStyle(
                                fontSize: 13)),
                        Text(
                          Helpers.formatPrice(order.total),
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: AppConstants.primaryColor,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  void _showOrderDetails(Order order) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => DraggableScrollableSheet(
        initialChildSize: 0.7,
        maxChildSize: 0.9,
        minChildSize: 0.4,
        expand: false,
        builder: (ctx, scrollCtrl) => SingleChildScrollView(
          controller: scrollCtrl,
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('অর্ডার #${order.id}',
                      style: const TextStyle(
                          fontSize: 18, fontWeight: FontWeight.bold)),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: Order.getStatusColor(order.status)
                          .withOpacity(0.15),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      order.status,
                      style: TextStyle(
                          color: Order.getStatusColor(order.status),
                          fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              const Text('ডেলিভারি ঠিকানা',
                  style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              Text(
                '${order.deliveryName}\n${order.deliveryPhone}\n${order.deliveryAddress}, ${order.deliveryDistrict}',
                style: const TextStyle(color: Colors.grey),
              ),
              const Divider(height: 24),
              const Text('অর্ডার করা আইটেম',
                  style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              ...order.items.map((item) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  mainAxisAlignment:
                  MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                          '${item.product.name} × ${item.quantity}'),
                    ),
                    Text(Helpers.formatPrice(item.totalPrice)),
                  ],
                ),
              )),
              const Divider(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('সাবটোটাল'),
                  Text(Helpers.formatPrice(order.subtotal)),
                ],
              ),
              const SizedBox(height: 4),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('ডেলিভারি'),
                  Text(Helpers.formatPrice(order.deliveryCharge)),
                ],
              ),
              const Divider(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('মোট',
                      style: TextStyle(fontWeight: FontWeight.bold)),
                  Text(
                    Helpers.formatPrice(order.total),
                    style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: AppConstants.primaryColor),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('পেমেন্ট পদ্ধতি'),
                  Text(order.paymentMethod),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}