import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/product_provider.dart';
import '../utils/constants.dart';
import '../widgets/product_card.dart';
import 'product_details_screen.dart';


class CategoryScreen extends StatelessWidget {
  const CategoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('ক্যাটাগরি'),
        automaticallyImplyLeading: false,
      ),
      body: DefaultTabController(
        length: AppConstants.categories.length,
        child: Column(
          children: [
            TabBar(
              isScrollable: true,
              labelColor: AppConstants.primaryColor,
              unselectedLabelColor: Colors.grey,
              indicatorColor: AppConstants.primaryColor,
              tabs: List.generate(
                AppConstants.categories.length,
                    (i) => Tab(
                  text:
                  '${AppConstants.categoryIcons[i]} ${AppConstants.categories[i]}',
                ),
              ),
              onTap: (i) {
                Provider.of<ProductProvider>(context, listen: false)
                    .filterByCategory(AppConstants.categories[i]);
              },
            ),
            Expanded(
              child: Consumer<ProductProvider>(
                builder: (ctx, provider, _) {
                  if (provider.isLoading && provider.products.isEmpty) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (provider.products.isEmpty) {
                    return const Center(
                      child: Text('কোনো প্রোডাক্ট পাওয়া যায়নি'),
                    );
                  }
                  return GridView.builder(
                    padding: const EdgeInsets.all(12),
                    gridDelegate:
                    const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      childAspectRatio: 0.65,
                      crossAxisSpacing: 8,
                      mainAxisSpacing: 8,
                    ),
                    itemCount: provider.products.length,
                    itemBuilder: (ctx, i) => ProductCard(
                      product: provider.products[i],
                      onTap: () => Navigator.push(
                        ctx,
                        MaterialPageRoute(
                          builder: (_) => ProductDetailsScreen(
                              product: provider.products[i]),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}