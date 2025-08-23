import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iconly/iconly.dart';
import '../../config/theme.dart';
import '../../config/routes.dart';
import '../../providers/product_provider.dart';
import '../../providers/admin_product_provider.dart';
import '../../widgets/loading_spinner.dart';
import '../../models/product_model.dart';
import '../../services/admin_product_service.dart';
import 'admin_add_product_screen.dart';
import 'admin_edit_product_screen.dart';

class AdminProductsScreen extends ConsumerStatefulWidget {
  const AdminProductsScreen({super.key});

  @override
  ConsumerState<AdminProductsScreen> createState() => _AdminProductsScreenState();
}

class _AdminProductsScreenState extends ConsumerState<AdminProductsScreen> {
  String _selectedCategory = 'All';
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final categoriesAsync = ref.watch(categoriesProvider);
    final filters = ProductFilters(
      category: _selectedCategory == 'All' ? null : _selectedCategory,
      searchQuery: _searchQuery.isEmpty ? null : _searchQuery,
    );
    final productsAsync = ref.watch(productsProvider(filters));

    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Text(
          'Product Management',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w600,
            color: AppTheme.textPrimary,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(IconlyLight.search, color: AppTheme.textPrimary),
            onPressed: () {
              _showSearchDialog();
            },
          ),
          IconButton(
            icon: const Icon(IconlyLight.plus, color: AppTheme.primaryGreen),
            onPressed: () {
              Navigator.pushNamed(context, AppRoutes.adminAddProduct);
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Category Filter
          Container(
            color: Colors.white,
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (_searchQuery.isNotEmpty)
                  Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: AppTheme.primaryGreen.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          IconlyLight.search,
                          size: 16,
                          color: AppTheme.primaryGreen,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Searching: "$_searchQuery"',
                          style: const TextStyle(
                            color: AppTheme.primaryGreen,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const Spacer(),
                        GestureDetector(
                          onTap: () {
                            setState(() {
                              _searchQuery = '';
                              _searchController.clear();
                            });
                          },
                          child: const Icon(
                            Icons.close,
                            size: 16,
                            color: AppTheme.primaryGreen,
                          ),
                        ),
                      ],
                    ),
                  ),
                categoriesAsync.when(
                  loading: () => const SizedBox(
                    height: 40,
                    child: Center(child: CircularProgressIndicator()),
                  ),
                  error: (_, __) => const SizedBox.shrink(),
                  data: (categories) {
                    // Ensure we have a proper List<String>
                    final List<String> categoryList = List<String>.from(categories);
                    // Filter out 'All' from categories to avoid duplicates
                    final filteredCategories = categoryList.where((cat) => cat.toLowerCase() != 'all').toList();
                    final allCategories = <String>['All', ...filteredCategories];
                    
                    return SizedBox(
                      height: 40,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: allCategories.length,
                        separatorBuilder: (context, index) => const SizedBox(width: 8),
                        itemBuilder: (context, index) {
                          final category = allCategories[index];
                          final isSelected = _selectedCategory == category;
                        
                        return GestureDetector(
                          onTap: () {
                            setState(() {
                              _selectedCategory = category;
                            });
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                            decoration: BoxDecoration(
                              color: isSelected ? AppTheme.primaryGreen : Colors.transparent,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: isSelected ? AppTheme.primaryGreen : Colors.grey.shade300,
                              ),
                            ),
                            child: Text(
                              category,
                              style: TextStyle(
                                color: isSelected ? Colors.white : AppTheme.textPrimary,
                                fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  );
                  },
                ),
              ],
            ),
          ),

          // Products List
          Expanded(
            child: productsAsync.when(
              loading: () => const Center(child: LoadingSpinner()),
              error: (error, stack) => _buildErrorState(error.toString()),
              data: (products) => _buildProductsList(products),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final result = await Navigator.of(context).push<bool>(
            MaterialPageRoute(
              builder: (context) => const AdminAddProductScreen(),
            ),
          );
          
          // Refresh products list if a product was added
          if (result == true) {
            ref.invalidate(productsProvider);
          }
        },
        backgroundColor: AppTheme.primaryGreen,
        child: const Icon(IconlyBold.plus, color: Colors.white),
      ),
    );
  }

  Widget _buildErrorState(String error) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            IconlyBold.danger,
            size: 64,
            color: AppTheme.errorColor,
          ),
          const SizedBox(height: 16),
          Text(
            'Failed to load products',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            error,
            style: const TextStyle(color: AppTheme.textSecondary),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: () {
              ref.invalidate(productsProvider);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primaryGreen,
              foregroundColor: Colors.white,
            ),
            child: const Text('Retry'),
          ),
        ],
      ),
    );
  }

  Widget _buildProductsList(List<ProductModel> products) {
    if (products.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              IconlyBold.bag_2,
              size: 64,
              color: AppTheme.textSecondary,
            ),
            const SizedBox(height: 16),
            Text(
              'No products found',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Add some products to get started',
              style: TextStyle(color: AppTheme.textSecondary),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () {
                Navigator.pushNamed(context, AppRoutes.adminAddProduct);
              },
              icon: const Icon(IconlyBold.plus),
              label: const Text('Add Product'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primaryGreen,
                foregroundColor: Colors.white,
              ),
            ),
          ],
        ),
      );
    }

    return Column(
      children: [
        // Products count and sort
        Container(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Text(
                '${products.length} products',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const Spacer(),
              PopupMenuButton<String>(
                icon: const Icon(IconlyLight.filter),
                onSelected: (value) {
                  // Handle sort selection
                },
                itemBuilder: (context) => [
                  const PopupMenuItem(value: 'name', child: Text('Sort by Name')),
                  const PopupMenuItem(value: 'price', child: Text('Sort by Price')),
                  const PopupMenuItem(value: 'stock', child: Text('Sort by Stock')),
                  const PopupMenuItem(value: 'date', child: Text('Sort by Date')),
                ],
              ),
            ],
          ),
        ),

        // Products Grid
        Expanded(
          child: GridView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              childAspectRatio: 0.7,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
            ),
            itemCount: products.length,
            itemBuilder: (context, index) {
              final product = products[index];
              return _buildAdminProductCard(product);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildAdminProductCard(ProductModel product) {
    return GestureDetector(
      onTap: () async {
        // Navigate to edit product screen when card is tapped
        final result = await Navigator.pushNamed(
          context,
          AppRoutes.adminEditProduct,
          arguments: product,
        );
        
        // Refresh products list if product was updated
        if (result == true) {
          ref.invalidate(productsProvider);
        }
      },
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Product Image with status indicators
            Expanded(
              flex: 3,
              child: Stack(
                children: [
                  ClipRRect(
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
                    child: Container(
                      width: double.infinity,
                      color: AppTheme.backgroundColor,
                      child: product.imageUrls.isNotEmpty
                          ? Image.network(
                              product.imageUrls.first,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) {
                                return const Center(
                                  child: Icon(
                                    IconlyLight.image,
                                    size: 40,
                                    color: AppTheme.textSecondary,
                                  ),
                                );
                              },
                            )
                          : const Center(
                              child: Icon(
                                IconlyLight.image,
                                size: 40,
                                color: AppTheme.textSecondary,
                              ),
                            ),
                    ),
                  ),
                  
                  // Stock status
                  Positioned(
                    top: 8,
                    left: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: product.isInStock 
                            ? AppTheme.successColor 
                            : AppTheme.errorColor,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        product.isInStock ? 'In Stock' : 'Out of Stock',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ),

                  // Actions menu
                  Positioned(
                    top: 8,
                    right: 8,
                    child: PopupMenuButton<String>(
                      icon: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: Colors.black.withOpacity(0.5),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: const Icon(
                          Icons.more_vert,
                          color: Colors.white,
                          size: 16,
                        ),
                      ),
                      onSelected: (value) {
                        _handleProductAction(value, product);
                      },
                      itemBuilder: (context) => [
                        const PopupMenuItem(value: 'edit', child: Text('Edit Product')),
                        const PopupMenuItem(value: 'stock', child: Text('Manage Stock')),
                        const PopupMenuItem(value: 'duplicate', child: Text('Duplicate')),
                        PopupMenuItem(
                          value: product.isAvailable ? 'disable' : 'enable',
                          child: Text(product.isAvailable ? 'Disable' : 'Enable'),
                        ),
                        const PopupMenuItem(
                          value: 'delete',
                          child: Text('Delete', style: TextStyle(color: Colors.red)),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // Product Info
            Expanded(
              flex: 2,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      product.name,
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      product.category,
                      style: const TextStyle(
                        color: AppTheme.textSecondary,
                        fontSize: 12,
                      ),
                    ),
                    const Spacer(),
                    Row(
                      children: [
                        Text(
                          product.displayPrice,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: AppTheme.primaryGreen,
                            fontSize: 14,
                          ),
                        ),
                        const Spacer(),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: product.stockQuantity > 10 
                                ? Colors.green[100] 
                                : product.stockQuantity > 0 
                                  ? Colors.orange[100] 
                                  : Colors.red[100],
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            '${product.stockQuantity}',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: product.stockQuantity > 10 
                                  ? Colors.green[700] 
                                  : product.stockQuantity > 0 
                                    ? Colors.orange[700] 
                                    : Colors.red[700],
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

  void _handleProductAction(String action, ProductModel product) async {
    switch (action) {
      case 'edit':
        final result = await Navigator.pushNamed(
          context,
          AppRoutes.adminEditProduct,
          arguments: product,
        );
        
        // Refresh products list if product was updated
        if (result == true) {
          ref.invalidate(productsProvider);
        }
        break;
      case 'stock':
        _showStockManagementDialog(product);
        break;
      case 'duplicate':
        _duplicateProduct(product);
        break;
      case 'enable':
      case 'disable':
        _toggleProductAvailability(product);
        break;
      case 'delete':
        _showDeleteDialog(product);
        break;
    }
  }

  void _showStockManagementDialog(ProductModel product) {
    final stockController = TextEditingController(text: product.stockQuantity.toString());
    final minStockController = TextEditingController(text: '5'); // Default minimum stock
    bool lowStockAlert = product.stockQuantity <= 10;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            const Icon(Icons.inventory, color: AppTheme.primaryGreen),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                'Manage Stock - ${product.name}',
                style: const TextStyle(fontSize: 16),
              ),
            ),
          ],
        ),
        content: SizedBox(
          width: MediaQuery.of(context).size.width * 0.8,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Current Stock Status
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: lowStockAlert ? Colors.orange[50] : Colors.green[50],
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: lowStockAlert ? Colors.orange[200]! : Colors.green[200]!,
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      lowStockAlert ? Icons.warning : Icons.check_circle,
                      color: lowStockAlert ? Colors.orange[700] : Colors.green[700],
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Current Stock: ${product.stockQuantity} ${product.unit}',
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                          Text(
                            lowStockAlert ? 'Low stock alert!' : 'Stock level is good',
                            style: TextStyle(
                              fontSize: 12,
                              color: lowStockAlert ? Colors.orange[700] : Colors.green[700],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              
              const SizedBox(height: 16),
              
              // Update Stock
              TextField(
                controller: stockController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'New Stock Quantity',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.add_box),
                  helperText: 'Enter the updated stock quantity',
                ),
              ),
              
              const SizedBox(height: 16),
              
              // Quick Stock Actions
              const Text(
                'Quick Actions',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: [
                  _buildQuickStockButton('+10', () {
                    final current = int.tryParse(stockController.text) ?? 0;
                    stockController.text = (current + 10).toString();
                  }),
                  _buildQuickStockButton('+50', () {
                    final current = int.tryParse(stockController.text) ?? 0;
                    stockController.text = (current + 50).toString();
                  }),
                  _buildQuickStockButton('+100', () {
                    final current = int.tryParse(stockController.text) ?? 0;
                    stockController.text = (current + 100).toString();
                  }),
                  _buildQuickStockButton('Reset to 0', () {
                    stockController.text = '0';
                  }),
                ],
              ),
              
              const SizedBox(height: 16),
              
              // Stock Alerts
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.blue[50],
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Stock Alerts',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: minStockController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Low Stock Alert Threshold',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.notification_important),
                        helperText: 'Alert when stock falls below this number',
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              _updateProductStock(
                product,
                int.tryParse(stockController.text) ?? 0,
                int.tryParse(minStockController.text) ?? 5,
              );
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primaryGreen,
              foregroundColor: Colors.white,
            ),
            child: const Text('Update Stock'),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickStockButton(String label, VoidCallback onPressed) {
    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.grey[100],
        foregroundColor: Colors.black87,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        minimumSize: Size.zero,
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
      child: Text(label, style: const TextStyle(fontSize: 12)),
    );
  }

  void _updateProductStock(ProductModel product, int newStock, int minStock) async {
    try {
      // Update product stock using admin service
      await ref.read(adminProductServiceProvider).updateProduct(
        productId: product.id,
        stockQuantity: newStock,
      );
      
      // Refresh the products list
      ref.invalidate(productsProvider);
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Stock updated to $newStock ${product.unit}'),
            backgroundColor: AppTheme.successColor,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to update stock: $e'),
            backgroundColor: AppTheme.errorColor,
          ),
        );
      }
    }
  }

  void _toggleProductAvailability(ProductModel product) async {
    try {
      await ref.read(adminProductServiceProvider).updateProduct(
        productId: product.id,
        isAvailable: !product.isAvailable,
      );
      
      // Refresh the products list
      ref.invalidate(productsProvider);
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              product.isAvailable 
                  ? '${product.name} disabled' 
                  : '${product.name} enabled',
            ),
            backgroundColor: AppTheme.successColor,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to update product: $e'),
            backgroundColor: AppTheme.errorColor,
          ),
        );
      }
    }
  }

  void _duplicateProduct(ProductModel product) async {
    try {
      // Create a copy of the product with "Copy" suffix
      final duplicatedId = await ref.read(adminProductServiceProvider).addProduct(
        name: '${product.name} (Copy)',
        description: product.description,
        price: product.price,
        category: product.category,
        subCategory: product.subCategory,
        stockQuantity: product.stockQuantity,
        unit: product.unit,
        imageUrls: product.imageUrls,
        nutrition: product.nutrition,
        plantingGuide: product.plantingGuide,
      );
      
      // Refresh the products list
      ref.invalidate(productsProvider);
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Product duplicated successfully'),
            backgroundColor: AppTheme.successColor,
            action: SnackBarAction(
              label: 'Edit',
              textColor: Colors.white,
              onPressed: () {
                // Navigate to edit the duplicated product
                Navigator.pushNamed(
                  context,
                  AppRoutes.adminEditProduct,
                  arguments: product.copyWith(id: duplicatedId),
                );
              },
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to duplicate product: $e'),
            backgroundColor: AppTheme.errorColor,
          ),
        );
      }
    }
  }

  void _showDeleteDialog(ProductModel product) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(Icons.warning, color: AppTheme.errorColor),
            const SizedBox(width: 8),
            const Text('Delete Product'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Are you sure you want to delete "${product.name}"?'),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.red[50],
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.red[200]!),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.info_outline, size: 16, color: Colors.red[700]),
                      const SizedBox(width: 4),
                      Text(
                        'This action cannot be undone',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          color: Colors.red[700],
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '• Product will be removed from all customer carts\n'
                    '• Product images will be deleted from storage\n'
                    '• All product data will be permanently lost',
                    style: TextStyle(
                      fontSize: 11,
                      color: Colors.red[600],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _deleteProduct(product);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.errorColor,
              foregroundColor: Colors.white,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  void _deleteProduct(ProductModel product) async {
    try {
      await ref.read(adminProductServiceProvider).deleteProduct(productId: product.id);
      
      // Refresh the products list
      ref.invalidate(productsProvider);
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${product.name} deleted successfully'),
            backgroundColor: AppTheme.successColor,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to delete product: $e'),
            backgroundColor: AppTheme.errorColor,
          ),
        );
      }
    }
  }

  void _showSearchDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Search Products'),
        content: TextField(
          controller: _searchController,
          decoration: const InputDecoration(
            hintText: 'Enter product name...',
            border: OutlineInputBorder(),
          ),
          autofocus: true,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              setState(() {
                _searchQuery = _searchController.text;
              });
              Navigator.pop(context);
            },
            child: const Text('Search'),
          ),
        ],
      ),
    );
  }
}
