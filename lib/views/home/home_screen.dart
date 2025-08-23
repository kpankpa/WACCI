import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iconly/iconly.dart';
import '../../providers/product_provider.dart' as product_provider;
import '../../providers/category_provider.dart' as category_provider;
import '../../config/theme.dart';
import '../../config/routes.dart';
import '../../widgets/loading_spinner.dart';
import '../../widgets/product_card.dart';
import '../../widgets/app_logo.dart';
import '../product/product_detail_screen.dart';
import '../product/products_list_screen.dart';
import '../cart/cart_screen.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  IconData getCategoryIcon(String category) {
    switch (category.toLowerCase()) {
      case 'electronics':
        return IconlyBold.game;
      case 'clothing':
        return IconlyBold.bag;
      case 'books':
        return IconlyBold.document;
      case 'food':
        return IconlyBold.bag_2;
      case 'furniture':
        return IconlyBold.home;
      default:
        return IconlyBold.category;
    }
  }

  @override
  Widget build(BuildContext context) {
    final categories = ref.watch(category_provider.categoriesProvider);
    final products = ref.watch(product_provider.featuredProductsProvider);

    return SafeArea(
      child: CustomScrollView(
        controller: _scrollController,
        slivers: [
          SliverAppBar(
            expandedHeight: 80,
            floating: true,
            snap: true,
            automaticallyImplyLeading: false,
            backgroundColor: Colors.white,
            surfaceTintColor: Colors.white,
            elevation: 0,
            shadowColor: Colors.transparent,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  border: Border(
                    bottom: BorderSide(
                      color: AppTheme.borderLight,
                      width: 1,
                    ),
                  ),
                ),
                child: SafeArea(
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: AppTheme.spacing20,
                      vertical: AppTheme.spacing8,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            AppLogo(size: 32, showText: false),
                          ],
                        ),
                        Row(
                          children: [
                            Container(
                              decoration: BoxDecoration(
                                color: AppTheme.surface,
                                borderRadius: BorderRadius.circular(AppTheme.radiusLarge),
                                border: Border.all(color: AppTheme.borderLight),
                              ),
                              child: IconButton(
                                onPressed: () {
                                  Navigator.pushNamed(context, AppRoutes.search);
                                },
                                icon: Icon(
                                  IconlyLight.search,
                                  color: AppTheme.textSecondary,
                                  size: 20,
                                ),
                                padding: EdgeInsets.all(AppTheme.spacing8),
                                constraints: const BoxConstraints(
                                  minWidth: 40,
                                  minHeight: 40,
                                ),
                              ),
                            ),
                            SizedBox(width: AppTheme.spacing8),
                            Container(
                              decoration: BoxDecoration(
                                color: AppTheme.surface,
                                borderRadius: BorderRadius.circular(AppTheme.radiusLarge),
                                border: Border.all(color: AppTheme.borderLight),
                              ),
                              child: IconButton(
                                onPressed: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => const CartScreen(),
                                    ),
                                  );
                                },
                                icon: Icon(
                                  IconlyLight.buy,
                                  color: AppTheme.textSecondary,
                                  size: 20,
                                ),
                                padding: EdgeInsets.all(AppTheme.spacing8),
                                constraints: const BoxConstraints(
                                  minWidth: 40,
                                  minHeight: 40,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          SliverList(
            delegate: SliverChildListDelegate([
              // Categories Section
              Padding(
                padding: EdgeInsets.fromLTRB(
                  AppTheme.spacing20,
                  AppTheme.spacing24,
                  AppTheme.spacing20,
                  AppTheme.spacing8,
                ),
                child: Text(
                  'Browse Categories',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textPrimary,
                    letterSpacing: -0.3,
                  ),
                ),
              ),
              // Categories Grid
              Padding(
                padding: EdgeInsets.symmetric(horizontal: AppTheme.spacing20),
                child: categories.when(
                  data: (categoryList) {
                    final filteredList = categoryList.where((c) => c.name != 'All').take(6).toList();
                    if (filteredList.isEmpty) {
                      return Container(
                        padding: EdgeInsets.all(AppTheme.spacing32),
                        decoration: AppTheme.cardDecoration,
                        child: Center(
                          child: Text(
                            'No categories available',
                            style: TextStyle(
                              color: AppTheme.textSecondary,
                              fontSize: 16,
                            ),
                          ),
                        ),
                      );
                    }
                    return GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        childAspectRatio: 1.6,
                        mainAxisSpacing: AppTheme.spacing12,
                        crossAxisSpacing: AppTheme.spacing12,
                      ),
                      itemCount: filteredList.length,
                      itemBuilder: (context, index) {
                        final category = filteredList[index];
                        return Material(
                          color: Colors.transparent,
                          child: InkWell(
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => ProductsListScreen(
                                    category: category.name,
                                  ),
                                ),
                              );
                            },
                            borderRadius: BorderRadius.circular(AppTheme.radiusLarge),
                            child: Container(
                              decoration: BoxDecoration(
                                color: AppTheme.cardColor,
                                borderRadius: BorderRadius.circular(AppTheme.radiusLarge),
                                border: Border.all(
                                  color: AppTheme.borderLight,
                                  width: 1,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: AppTheme.textPrimary.withOpacity(0.04),
                                    blurRadius: 8,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Container(
                                    padding: EdgeInsets.all(AppTheme.spacing12),
                                    decoration: BoxDecoration(
                                      color: AppTheme.primaryGreen.withOpacity(0.1),
                                      borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
                                    ),
                                    child: Icon(
                                      getCategoryIcon(category.name),
                                      size: 24,
                                      color: AppTheme.primaryGreen,
                                    ),
                                  ),
                                  SizedBox(height: AppTheme.spacing8),
                                  Padding(
                                    padding: EdgeInsets.symmetric(horizontal: AppTheme.spacing8),
                                    child: Text(
                                      category.name,
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w500,
                                        color: AppTheme.textPrimary,
                                        letterSpacing: -0.1,
                                      ),
                                      textAlign: TextAlign.center,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    );
                  },
                  loading: () => const Center(child: LoadingSpinner()),
                  error: (error, stack) => Container(
                    padding: EdgeInsets.all(AppTheme.spacing32),
                    decoration: AppTheme.cardDecoration,
                    child: Center(
                      child: Text(
                        'Error loading categories',
                        style: TextStyle(
                          color: AppTheme.errorColor,
                          fontSize: 16,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              // Products Section
              Padding(
                padding: EdgeInsets.fromLTRB(
                  AppTheme.spacing20,
                  AppTheme.spacing32,
                  AppTheme.spacing20,
                  AppTheme.spacing16,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Featured Products',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.textPrimary,
                        letterSpacing: -0.3,
                      ),
                    ),
                    TextButton(
                      onPressed: () {
                        // Navigate to all products
                      },
                      style: TextButton.styleFrom(
                        padding: EdgeInsets.symmetric(
                          horizontal: AppTheme.spacing12,
                          vertical: AppTheme.spacing8,
                        ),
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      child: Text(
                        'See all',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: AppTheme.primaryGreen,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              products.when(
                data: (productList) {
                  return productList.isEmpty 
                    ? Container(
                        margin: EdgeInsets.symmetric(horizontal: AppTheme.spacing20),
                        padding: EdgeInsets.all(AppTheme.spacing32),
                        decoration: AppTheme.cardDecoration,
                        child: Center(
                          child: Column(
                            children: [
                              Icon(
                                IconlyLight.bag,
                                size: 48,
                                color: AppTheme.textTertiary,
                              ),
                              SizedBox(height: AppTheme.spacing12),
                              Text(
                                'No products available',
                                style: TextStyle(
                                  color: AppTheme.textSecondary,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                      )
                    : GridView.builder(
                        padding: EdgeInsets.symmetric(horizontal: AppTheme.spacing20),
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          childAspectRatio: 0.75,
                          mainAxisSpacing: AppTheme.spacing16,
                          crossAxisSpacing: AppTheme.spacing16,
                        ),
                        itemCount: productList.length,
                        itemBuilder: (context, index) {
                          final product = productList[index];
                          return ProductCard(
                            product: product,
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => ProductDetailScreen(
                                    product: product,
                                  ),
                                ),
                              );
                            },
                          );
                        },
                      );
                },
                loading: () => Container(
                  margin: EdgeInsets.symmetric(horizontal: AppTheme.spacing20),
                  padding: EdgeInsets.all(AppTheme.spacing32),
                  decoration: AppTheme.cardDecoration,
                  child: const Center(child: LoadingSpinner()),
                ),
                error: (error, stack) => Container(
                  margin: EdgeInsets.symmetric(horizontal: AppTheme.spacing20),
                  padding: EdgeInsets.all(AppTheme.spacing32),
                  decoration: AppTheme.cardDecoration,
                  child: Center(
                    child: Column(
                      children: [
                        Icon(
                          IconlyLight.danger,
                          size: 48,
                          color: AppTheme.errorColor,
                        ),
                        SizedBox(height: AppTheme.spacing12),
                        Text(
                          'Error loading products',
                          style: TextStyle(
                            color: AppTheme.errorColor,
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              SizedBox(height: AppTheme.spacing32),
            ]),
          ),
        ],
      ),
    );
  }
}
