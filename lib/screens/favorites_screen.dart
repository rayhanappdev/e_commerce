import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/product_provider.dart';
import '../widgets/product_card.dart';
import 'product_details_screen.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);
    final productProvider = Provider.of<ProductProvider>(context);

    final favorites = productProvider.products
        .where((p) => auth.favoriteIds.contains(p.id))
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('ফেবারিট'),
        automaticallyImplyLeading: false,
      ),
      body: favorites.isEmpty
          ? Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.favorite_outline,
                size: 80, color: Colors.grey.shade300),
            const SizedBox(height: 16),
            const Text('কোনো ফেবারিট নেই',
                style: TextStyle(fontSize: 20, color: Colors.grey)),
            const SizedBox(height: 8),
            const Text('প্রোডাক্টে হার্ট আইকনে ক্লিক করুন',
                style: TextStyle(color: Colors.grey)),
          ],
        ),
      )
          : GridView.builder(
        padding: const EdgeInsets.all(12),
        gridDelegate:
        const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          childAspectRatio: 0.65,
          crossAxisSpacing: 8,
          mainAxisSpacing: 8,
        ),
        itemCount: favorites.length,
        itemBuilder: (ctx, i) => ProductCard(
          product: favorites[i],
          onTap: () => Navigator.push(
            ctx,
            MaterialPageRoute(
              builder: (_) =>
                  ProductDetailsScreen(product: favorites[i]),
            ),
          ),
        ),
      ),
    );
  }
}