import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/cart_provider.dart';
import '../providers/auth_provider.dart';
import '../services/api_service.dart';
import '../utils/constants.dart';
import '../utils/helpers.dart';
import 'my_orders_screen.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _addressCtrl = TextEditingController();
  String _selectedDistrict = AppConstants.districts[0];
  String _selectedPayment = AppConstants.paymentMethods[0];
  bool _isPlacingOrder = false;

  @override
  void initState() {
    super.initState();
    final auth = Provider.of<AuthProvider>(context, listen: false);
    if (auth.user != null) {
      _nameCtrl.text = auth.user!.name;
      _phoneCtrl.text = auth.user?.phone ?? '';
      _addressCtrl.text = auth.user?.address ?? '';
      if (auth.user?.district != null) {
        _selectedDistrict = auth.user!.district!;
      }
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _addressCtrl.dispose();
    super.dispose();
  }

  Future<void> _placeOrder() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isPlacingOrder = true);

    final cart = Provider.of<CartProvider>(context, listen: false);
    final auth = Provider.of<AuthProvider>(context, listen: false);

    final orderData = {
      'userId': auth.user?.id ?? '',
      'items': cart.items
          .map((item) => {
        'product': item.product.toJson(),
        'quantity': item.quantity,
      })
          .toList(),
      'deliveryName': _nameCtrl.text.trim(),
      'deliveryPhone': _phoneCtrl.text.trim(),
      'deliveryDistrict': _selectedDistrict,
      'deliveryAddress': _addressCtrl.text.trim(),
      'subtotal': cart.subtotal,
      'deliveryCharge': cart.deliveryCharge,
      'discount': 0,
      'total': cart.total,
      'paymentMethod': _selectedPayment,
      'status': 'Pending',
    };

    try {
      await ApiService.placeOrder(orderData);
    } catch (_) {
      // Continue even without backend for demo
    }

    cart.clearCart();
    setState(() => _isPlacingOrder = false);

    if (!mounted) return;
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        icon: const Icon(Icons.check_circle, color: Colors.green, size: 60),
        title: const Text('অর্ডার সফল!'),
        content: const Text(
            'আপনার অর্ডার সফলভাবে প্লেস হয়েছে। শীঘ্রই আমরা যোগাযোগ করব।'),
        actions: [
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(builder: (_) => const MyOrdersScreen()),
                    (route) => route.isFirst,
              );
            },
            style: ElevatedButton.styleFrom(
                backgroundColor: AppConstants.primaryColor),
            child:
            const Text('আমার অর্ডার', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cart = Provider.of<CartProvider>(context);

    return Scaffold(
      appBar: AppBar(title: const Text('চেকআউট')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Delivery Address
              Card(
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Row(
                        children: [
                          Icon(Icons.location_on, color: Color(0xFF4CAF50)),
                          SizedBox(width: 8),
                          Text('ডেলিভারি ঠিকানা',
                              style: TextStyle(
                                  fontSize: 16, fontWeight: FontWeight.bold)),
                        ],
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _nameCtrl,
                        decoration: const InputDecoration(
                          labelText: 'পূর্ণ নাম *',
                          border: OutlineInputBorder(),
                        ),
                        validator: (v) =>
                        v == null || v.isEmpty ? 'নাম দিন' : null,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _phoneCtrl,
                        keyboardType: TextInputType.phone,
                        decoration: const InputDecoration(
                          labelText: 'ফোন নম্বর *',
                          border: OutlineInputBorder(),
                        ),
                        validator: (v) =>
                        v == null || v.isEmpty ? 'ফোন নম্বর দিন' : null,
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String>(
                        value: _selectedDistrict,
                        decoration: const InputDecoration(
                          labelText: 'জেলা *',
                          border: OutlineInputBorder(),
                        ),
                        items: AppConstants.districts
                            .map((d) =>
                            DropdownMenuItem(value: d, child: Text(d)))
                            .toList(),
                        onChanged: (v) =>
                            setState(() => _selectedDistrict = v!),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _addressCtrl,
                        maxLines: 3,
                        decoration: const InputDecoration(
                          labelText: 'বিস্তারিত ঠিকানা *',
                          border: OutlineInputBorder(),
                          hintText: 'বাড়ি/রোড/এলাকার নাম',
                        ),
                        validator: (v) =>
                        v == null || v.isEmpty ? 'ঠিকানা দিন' : null,
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // Payment method
              Card(
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Row(
                        children: [
                          Icon(Icons.payment, color: Color(0xFF4CAF50)),
                          SizedBox(width: 8),
                          Text('পেমেন্ট পদ্ধতি',
                              style: TextStyle(
                                  fontSize: 16, fontWeight: FontWeight.bold)),
                        ],
                      ),
                      const SizedBox(height: 12),
                      ...AppConstants.paymentMethods.map((method) =>
                          RadioListTile<String>(
                            title: Text(method),
                            value: method,
                            groupValue: _selectedPayment,
                            onChanged: (v) =>
                                setState(() => _selectedPayment = v!),
                            contentPadding: EdgeInsets.zero,
                            activeColor: AppConstants.primaryColor,
                          )),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // Order summary
              Card(
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Row(
                        children: [
                          Icon(Icons.receipt, color: Color(0xFF4CAF50)),
                          SizedBox(width: 8),
                          Text('অর্ডার সামারি',
                              style: TextStyle(
                                  fontSize: 16, fontWeight: FontWeight.bold)),
                        ],
                      ),
                      const SizedBox(height: 12),
                      ...cart.items.map((item) => Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Row(
                          mainAxisAlignment:
                          MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                '${item.product.name} × ${item.quantity}',
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            Text(Helpers.formatPrice(item.totalPrice)),
                          ],
                        ),
                      )),
                      const Divider(),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('সাবটোটাল'),
                          Text(Helpers.formatPrice(cart.subtotal)),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('ডেলিভারি'),
                          Text(
                            cart.deliveryCharge == 0
                                ? 'ফ্রি'
                                : Helpers.formatPrice(cart.deliveryCharge),
                            style: TextStyle(
                                color: cart.deliveryCharge == 0
                                    ? Colors.green
                                    : null),
                          ),
                        ],
                      ),
                      const Divider(),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('মোট',
                              style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16)),
                          Text(
                            Helpers.formatPrice(cart.total),
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                              color: Color(0xFF4CAF50),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 24),

              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: _isPlacingOrder ? null : _placeOrder,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppConstants.primaryColor,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                  child: _isPlacingOrder
                      ? const SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(
                        color: Colors.white, strokeWidth: 2),
                  )
                      : const Text('অর্ডার করুন',
                      style: TextStyle(fontSize: 18)),
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}