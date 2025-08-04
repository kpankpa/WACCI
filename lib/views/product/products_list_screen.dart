import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/product_model.dart';
import '../../theme/app_colors.dart';
import '../product/product_detail_screen.dart';

class ProductsListScreen extends ConsumerWidget {
  final String? category;
  final String? subCategory;
  final String? searchQuery;

  const ProductsListScreen({
    super.key,
    this.category,
    this.subCategory,
    this.searchQuery,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          _getTitle(),
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black87),
      ),
      body: _buildProductGrid(),
    );
  }

  String _getTitle() {
    if (searchQuery != null) return 'Search Results';
    if (subCategory != null) return subCategory!;
    if (category != null) return category!;
    return 'All Products';
  }

  Widget _buildProductGrid() {
    // Mock products data
    final products = _getFilteredProducts();

    if (products.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.search_off,
              size: 64,
              color: Colors.grey,
            ),
            SizedBox(height: 16),
            Text(
              'No products found',
              style: TextStyle(
                fontSize: 18,
                color: Colors.grey,
              ),
            ),
          ],
        ),
      );
    }

    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 0.8,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
      ),
      itemCount: products.length,
      itemBuilder: (context, index) {
        final product = products[index];
        return _buildProductCard(context, product);
      },
    );
  }

  Widget _buildProductCard(BuildContext context, ProductModel product) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => ProductDetailScreen(product: product),
            ),
          );
        },
        borderRadius: BorderRadius.circular(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              flex: 3,
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(12),
                  ),
                  image: DecorationImage(
                    image: NetworkImage(
                      product.imageUrls.isNotEmpty 
                        ? product.imageUrls.first 
                        : 'https://via.placeholder.com/150'
                    ),
                    fit: BoxFit.cover,
                    onError: (exception, stackTrace) {
                      // Handle image load error
                    },
                  ),
                ),
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(12),
                    ),
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.transparent,
                        Colors.black.withOpacity(0.1),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            Expanded(
              flex: 2,
              child: Padding(
                padding: const EdgeInsets.all(8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      product.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      product.category,
                      style: TextStyle(
                        color: Colors.grey[600],
                        fontSize: 12,
                      ),
                    ),
                    const Spacer(),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'GH₵${product.price.toStringAsFixed(2)}',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: AppColors.primary,
                            fontSize: 14,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.primary.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            product.unit,
                            style: const TextStyle(
                              fontSize: 10,
                              color: AppColors.primary,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<ProductModel> _getFilteredProducts() {
    // Mock products data
    final allProducts = [
      ProductModel(
        id: '1',
        name: 'Fresh Tomatoes',
        description: 'Fresh organic tomatoes from local farms',
        price: 12.50,
        category: 'Vegetables',
        subCategory: 'Fresh Vegetables',
        imageUrls: ['https://via.placeholder.com/300x200?text=Tomatoes'],
        stockQuantity: 50,
        unit: 'kg',
        isOrganic: true,
        isAvailable: true,
        isFeatured: true,
        tags: ['fresh', 'organic', 'local'],
        createdAt: DateTime.now().subtract(const Duration(days: 7)),
      ),
      ProductModel(
        id: '2',
        name: 'Sweet Corn',
        description: 'Fresh sweet corn, locally grown',
        price: 8.75,
        category: 'Vegetables',
        subCategory: 'Fresh Vegetables',
        imageUrls: ['https://via.placeholder.com/300x200?text=Corn'],
        stockQuantity: 30,
        unit: 'kg',
        isOrganic: false,
        isAvailable: true,
        isFeatured: false,
        tags: ['fresh', 'sweet', 'local'],
        createdAt: DateTime.now().subtract(const Duration(days: 5)),
      ),
      ProductModel(
        id: '3',
        name: 'Brown Rice',
        description: 'Organic brown rice, premium quality',
        price: 25.00,
        category: 'Grains',
        subCategory: 'Rice',
        imageUrls: ['https://via.placeholder.com/300x200?text=Rice'],
        stockQuantity: 100,
        unit: 'kg',
        isOrganic: true,
        isAvailable: true,
        isFeatured: true,
        tags: ['organic', 'premium', 'healthy'],
        createdAt: DateTime.now().subtract(const Duration(days: 3)),
      ),
      ProductModel(
        id: '4',
        name: 'Fresh Carrots',
        description: 'Crunchy orange carrots, freshly harvested',
        price: 15.25,
        category: 'Vegetables',
        subCategory: 'Root Vegetables',
        imageUrls: ['https://via.placeholder.com/300x200?text=Carrots'],
        stockQuantity: 40,
        unit: 'kg',
        isOrganic: true,
        isAvailable: true,
        isFeatured: false,
        tags: ['fresh', 'organic', 'crunchy'],
        createdAt: DateTime.now().subtract(const Duration(days: 2)),
      ),
      ProductModel(
        id: '5',
        name: 'Bananas',
        description: 'Sweet ripe bananas, perfect for snacking',
        price: 6.50,
        category: 'Fruits',
        subCategory: 'Tropical Fruits',
        imageUrls: ['https://via.placeholder.com/300x200?text=Bananas'],
        stockQuantity: 25,
        unit: 'bunch',
        isOrganic: false,
        isAvailable: true,
        isFeatured: false,
        tags: ['sweet', 'ripe', 'tropical'],
        createdAt: DateTime.now().subtract(const Duration(days: 1)),
      ),
    ];

    List<ProductModel> filteredProducts = allProducts;

    // Filter by category
    if (category != null && category!.isNotEmpty) {
      filteredProducts = filteredProducts
          .where((product) => product.category.toLowerCase() == category!.toLowerCase())
          .toList();
    }

    // Filter by search query
    if (searchQuery != null && searchQuery!.isNotEmpty) {
      filteredProducts = filteredProducts
          .where((product) =>
              product.name.toLowerCase().contains(searchQuery!.toLowerCase()) ||
              product.description.toLowerCase().contains(searchQuery!.toLowerCase()) ||
              product.category.toLowerCase().contains(searchQuery!.toLowerCase()))
          .toList();
    }

    return filteredProducts;
  }
}
