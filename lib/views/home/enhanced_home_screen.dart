import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iconly/iconly.dart';
import '../../config/theme.dart';
import '../../providers/product_provider.dart';
import '../../widgets/app_logo.dart';
import '../../widgets/product_card.dart';
import '../../widgets/loading_spinner.dart';
import '../../widgets/enhanced_ui_components.dart';
import '../product/product_detail_screen.dart';

class EnhancedHomeScreen extends ConsumerStatefulWidget {
  const EnhancedHomeScreen({super.key});

  @override
  ConsumerState<EnhancedHomeScreen> createState() => _EnhancedHomeScreenState();
}

class _EnhancedHomeScreenState extends ConsumerState<EnhancedHomeScreen> {
  String _selectedCategory = 'All';

  @override
  Widget build(BuildContext context) {
    final productsAsync = ref.watch(productsProvider(const ProductFilters()));

    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      body: CustomScrollView(
        slivers: [
          // Enhanced App Bar with Visual Hierarchy
          SliverAppBar(
            expandedHeight: 160,
            floating: false,
            pinned: true,
            backgroundColor: Colors.white,
            elevation: 0,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      AppTheme.primaryGreen.withValues(alpha: 0.1),
                      AppTheme.lightGreen.withValues(alpha: 0.05),
                    ],
                  ),
                ),
                child: SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Top Row: Logo and Actions
                        Row(
                          children: [
                            const AppLogo(size: 36, showText: true),
                            const Spacer(),
                            _buildHeaderAction(IconlyBold.notification, () {}),
                            const SizedBox(width: 8),
                            _buildHeaderAction(IconlyBold.profile, () {}),
                          ],
                        ),
                        
                        const SizedBox(height: 16),
                        
                        // Welcome Message with Visual Hierarchy
                        Text(
                          'WACCI Agricultural Hub',
                          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: AppTheme.textPrimary,
                          ),
                        ),
                        Text(
                          'Premium agricultural seeds & grains from West Africa',
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: AppTheme.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            bottom: PreferredSize(
              preferredSize: const Size.fromHeight(60),
              child: Container(
                color: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                child: _buildSearchBar(),
              ),
            ),
          ),

          // Quick Actions - Introduction Stage (Sales Funnel)
          SliverToBoxAdapter(
            child: QuickActionsBar(
              onSearchTap: _navigateToSearch,
              onScanTap: _showScanFeature,
              onFavoritesTap: _navigateToFavorites,
              onCategoriesTap: _showCategories,
            ),
          ),

          // Categories - Education Stage
          SliverToBoxAdapter(
            child: _buildCategoriesSection(),
          ),

          // Featured Products - Analysis Stage
          SliverToBoxAdapter(
            child: _buildFeaturedSection(productsAsync),
          ),

          // Trust Indicators - Engagement Stage
          SliverToBoxAdapter(
            child: TrustIndicators(showLogo: false),
          ),

          // Product Grid - Purchase Stage
          SliverToBoxAdapter(
            child: _buildProductsGrid(productsAsync),
          ),

          // Bottom Padding
          const SliverToBoxAdapter(
            child: SizedBox(height: 100),
          ),
        ],
      ),
      
      // Enhanced FAB for Purchase Intent
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.pushNamed(context, '/cart');
        },
        backgroundColor: AppTheme.primaryGreen,
        icon: const Icon(
          IconlyBold.bag,
          color: Colors.white,
        ),
        label: const Text(
          'Cart',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  Widget _buildHeaderAction(IconData icon, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.08),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Icon(
          icon,
          color: AppTheme.textPrimary,
          size: 20,
        ),
      ),
    );
  }

  Widget _buildSearchBar() {
    return Container(
      height: 44,
      decoration: BoxDecoration(
        color: AppTheme.backgroundColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.borderColor),
      ),
      child: TextField(
        decoration: InputDecoration(
          hintText: 'Search WACCI seeds, grains, legumes...',
          hintStyle: TextStyle(color: AppTheme.textSecondary),
          prefixIcon: Icon(
            IconlyBold.search,
            color: AppTheme.primaryGreen,
            size: 20,
          ),
          suffixIcon: Container(
            margin: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: AppTheme.primaryGreen,
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(
              IconlyBold.filter,
              color: Colors.white,
              size: 18,
            ),
          ),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(vertical: 12),
        ),
        onTap: _navigateToSearch,
        readOnly: true,
      ),
    );
  }

  Widget _buildCategoriesSection() {
    final categories = [
      {'name': 'Cereals', 'icon': IconlyBold.category, 'color': AppTheme.primaryGreen},
      {'name': 'Legumes', 'icon': IconlyBold.category, 'color': AppTheme.accentOrange},
      {'name': 'Vegetables', 'icon': IconlyBold.star, 'color': Colors.green},
      {'name': 'Root Crops', 'icon': Icons.grass, 'color': Colors.brown},
      {'name': 'Improved Seeds', 'icon': IconlyBold.plus, 'color': Colors.blue},
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
          child: Row(
            children: [
              Text(
                'Shop by Category',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: AppTheme.textPrimary,
                ),
              ),
              const Spacer(),
              TextButton(
                onPressed: _showCategories,
                child: const Text('View All'),
              ),
            ],
          ),
        ),
        SizedBox(
          height: 120,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            itemCount: categories.length,
            itemBuilder: (context, index) {
              final category = categories[index];
              return CategoryCard(
                category: category['name'] as String,
                icon: category['icon'] as IconData,
                color: category['color'] as Color,
                isSelected: _selectedCategory == category['name'],
                onTap: () {
                  setState(() {
                    _selectedCategory = category['name'] as String;
                  });
                },
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildFeaturedSection(AsyncValue productsAsync) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.all(20),
          child: Row(
            children: [
              Text(
                'Featured Products',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: AppTheme.textPrimary,
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: AppTheme.accentOrange,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Text(
                  'HOT',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const Spacer(),
              TextButton(
                onPressed: () => _viewAllProducts(),
                child: const Text('View All'),
              ),
            ],
          ),
        ),
        
        SizedBox(
          height: 220,
          child: productsAsync.when(
            data: (products) {
              final featuredProducts = products.take(5).toList();
              return ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                itemCount: featuredProducts.length,
                itemBuilder: (context, index) {
                  final product = featuredProducts[index];
                  return ProductCard(
                    product: product,
                    onTap: () => _viewProductDetails(product),
                  );
                },
              );
            },
            loading: () => const LoadingSpinner(),
            error: (error, stack) => Center(
              child: Text('Error: $error'),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildProductsGrid(AsyncValue productsAsync) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'All Products',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
              color: AppTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 16),
          
          productsAsync.when(
            data: (products) {
              return GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  childAspectRatio: 0.8,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                ),
                itemCount: products.length,
                itemBuilder: (context, index) {
                  final product = products[index];
                  return ProductCard(
                    product: product,
                    onTap: () => _viewProductDetails(product),
                  );
                },
              );
            },
            loading: () => const LoadingSpinner(),
            error: (error, stack) => Center(
              child: Text('Error: $error'),
            ),
          ),
        ],
      ),
    );
  }

  // Navigation Methods
  void _navigateToSearch() {
    // Navigate to search screen
  }

  void _showScanFeature() {
    // Show scan feature
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Scan feature coming soon!'),
        backgroundColor: AppTheme.primaryGreen,
      ),
    );
  }

  void _navigateToFavorites() {
    // Navigate to favorites
  }

  void _showCategories() {
    // Show categories screen
  }

  void _viewAllProducts() {
    // Navigate to all products
  }

  void _viewProductDetails(product) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ProductDetailScreen(product: product),
      ),
    );
  }
}
