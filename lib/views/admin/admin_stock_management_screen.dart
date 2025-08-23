import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iconly/iconly.dart';
import '../../config/theme.dart';
import '../../models/product_model.dart';
import '../../services/admin_stock_service.dart';
import '../../providers/product_provider.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/loading_spinner.dart';

// Stock service provider
final stockServiceProvider = Provider<AdminStockService>((ref) {
  return AdminStockService();
});

// Low stock products provider
final lowStockProductsProvider = FutureProvider<List<ProductModel>>((ref) {
  final stockService = ref.read(stockServiceProvider);
  return stockService.getLowStockProducts(threshold: 20);
});

// Out of stock products provider
final outOfStockProductsProvider = FutureProvider<List<ProductModel>>((ref) {
  final stockService = ref.read(stockServiceProvider);
  return stockService.getOutOfStockProducts();
});

// Stock report provider
final stockReportProvider = FutureProvider<Map<String, dynamic>>((ref) {
  final stockService = ref.read(stockServiceProvider);
  return stockService.generateStockReport();
});

class AdminStockManagementScreen extends ConsumerStatefulWidget {
  const AdminStockManagementScreen({super.key});

  @override
  ConsumerState<AdminStockManagementScreen> createState() => _AdminStockManagementScreenState();
}

class _AdminStockManagementScreenState extends ConsumerState<AdminStockManagementScreen> 
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        title: const Text(
          'WACCI Stock Management',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: AppTheme.primaryGreen,
        foregroundColor: Colors.white,
        elevation: 0,
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          tabs: const [
            Tab(
              icon: Icon(IconlyBold.category),
              text: 'All Products',
            ),
            Tab(
              icon: Icon(IconlyBold.danger),
              text: 'Stock Alerts',
            ),
            Tab(
              icon: Icon(IconlyBold.chart),
              text: 'Reports',
            ),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildAllProductsTab(),
          _buildStockAlertsTab(),
          _buildReportsTab(),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showBulkUpdateDialog,
        backgroundColor: AppTheme.accentOrange,
        icon: const Icon(IconlyBold.edit, color: Colors.white),
        label: const Text('Bulk Update', style: TextStyle(color: Colors.white)),
      ),
    );
  }

  Widget _buildAllProductsTab() {
    final productsAsync = ref.watch(productsProvider(const ProductFilters()));

    return productsAsync.when(
      data: (products) => _buildProductsList(products),
      loading: () => const LoadingSpinner(),
      error: (error, stack) => Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(IconlyBold.danger, size: 64, color: Colors.red),
            const SizedBox(height: 16),
            Text('Error loading products: $error'),
            const SizedBox(height: 16),
            CustomButton(
              text: 'Retry',
              onPressed: () => ref.refresh(productsProvider(const ProductFilters())),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProductsList(List<ProductModel> products) {
    return RefreshIndicator(
      onRefresh: () async {
        ref.refresh(productsProvider(const ProductFilters()));
      },
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: products.length,
        itemBuilder: (context, index) {
          final product = products[index];
          return _buildProductStockCard(product);
        },
      ),
    );
  }

  Widget _buildProductStockCard(ProductModel product) {
    final stockStatus = _getStockStatus(product.stockQuantity);
    
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                // Product Image
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.network(
                    product.imageUrls.isNotEmpty ? product.imageUrls.first : '',
                    width: 60,
                    height: 60,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) => Container(
                      width: 60,
                      height: 60,
                      color: AppTheme.backgroundColor,
                      child: const Icon(IconlyBold.image, color: Colors.grey),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                
                // Product Info
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        product.name,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${product.category} • ${product.unit}',
                        style: TextStyle(
                          color: AppTheme.textSecondary,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'GHS ${product.price.toStringAsFixed(2)}',
                        style: TextStyle(
                          color: AppTheme.primaryGreen,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
                
                // Stock Status
                _buildStockStatusChip(stockStatus, product.stockQuantity),
              ],
            ),
            
            const SizedBox(height: 16),
            
            // Stock Management Controls
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Current Stock: ${product.stockQuantity} ${product.unit}',
                    style: const TextStyle(fontWeight: FontWeight.w500),
                  ),
                ),
                Row(
                  children: [
                    _buildStockButton(
                      icon: Icons.remove,
                      color: Colors.red,
                      onPressed: () => _showStockAdjustmentDialog(product, isAddition: false),
                    ),
                    const SizedBox(width: 8),
                    _buildStockButton(
                      icon: IconlyBold.edit,
                      color: AppTheme.accentOrange,
                      onPressed: () => _showStockEditDialog(product),
                    ),
                    const SizedBox(width: 8),
                    _buildStockButton(
                      icon: IconlyBold.plus,
                      color: AppTheme.primaryGreen,
                      onPressed: () => _showStockAdjustmentDialog(product, isAddition: true),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStockButton({
    required IconData icon,
    required Color color,
    required VoidCallback onPressed,
  }) {
    return Container(
      width: 36,
      height: 36,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: IconButton(
        onPressed: onPressed,
        icon: Icon(icon, size: 18, color: color),
        padding: EdgeInsets.zero,
      ),
    );
  }

  Widget _buildStockStatusChip(String status, int quantity) {
    Color color;
    IconData icon;
    
    switch (status) {
      case 'Out of Stock':
        color = Colors.red;
        icon = IconlyBold.danger;
        break;
      case 'Low Stock':
        color = Colors.orange;
        icon = IconlyBold.info_circle;
        break;
      case 'In Stock':
      default:
        color = AppTheme.primaryGreen;
        icon = IconlyBold.tick_square;
        break;
    }
    
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(width: 4),
          Text(
            status,
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.w600,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStockAlertsTab() {
    final lowStockAsync = ref.watch(lowStockProductsProvider);
    final outOfStockAsync = ref.watch(outOfStockProductsProvider);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Out of Stock Section
          const Text(
            'Out of Stock',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.red,
            ),
          ),
          const SizedBox(height: 12),
          outOfStockAsync.when(
            data: (products) => products.isEmpty
                ? _buildEmptyState('No products out of stock', IconlyBold.tick_square, AppTheme.primaryGreen)
                : ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: products.length,
                    separatorBuilder: (context, index) => const SizedBox(height: 8),
                    itemBuilder: (context, index) => _buildAlertCard(products[index], 'Out of Stock'),
                  ),
            loading: () => const LoadingSpinner(),
            error: (error, stack) => Text('Error: $error'),
          ),
          
          const SizedBox(height: 24),
          
          // Low Stock Section
          const Text(
            'Low Stock Alert',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.orange,
            ),
          ),
          const SizedBox(height: 12),
          lowStockAsync.when(
            data: (products) => products.isEmpty
                ? _buildEmptyState('All products well stocked', IconlyBold.tick_square, AppTheme.primaryGreen)
                : ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: products.length,
                    separatorBuilder: (context, index) => const SizedBox(height: 8),
                    itemBuilder: (context, index) => _buildAlertCard(products[index], 'Low Stock'),
                  ),
            loading: () => const LoadingSpinner(),
            error: (error, stack) => Text('Error: $error'),
          ),
        ],
      ),
    );
  }

  Widget _buildAlertCard(ProductModel product, String alertType) {
    return Card(
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: alertType == 'Out of Stock' ? Colors.red : Colors.orange,
          child: Icon(
            alertType == 'Out of Stock' ? IconlyBold.danger : IconlyBold.info_circle,
            color: Colors.white,
          ),
        ),
        title: Text(product.name),
        subtitle: Text('Stock: ${product.stockQuantity} ${product.unit}'),
        trailing: IconButton(
          icon: const Icon(IconlyBold.plus),
          onPressed: () => _showStockAdjustmentDialog(product, isAddition: true),
        ),
      ),
    );
  }

  Widget _buildReportsTab() {
    final reportAsync = ref.watch(stockReportProvider);

    return reportAsync.when(
      data: (report) => _buildReportContent(report),
      loading: () => const LoadingSpinner(),
      error: (error, stack) => Center(child: Text('Error: $error')),
    );
  }

  Widget _buildReportContent(Map<String, dynamic> report) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'WACCI Stock Report',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 20),
          
          // Summary Cards
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 2,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 1.2,
            children: [
              _buildReportCard(
                'Total Products',
                '${report['totalProducts'] ?? 0}',
                IconlyBold.category,
                AppTheme.primaryGreen,
              ),
              _buildReportCard(
                'In Stock',
                '${report['inStockProducts'] ?? 0}',
                IconlyBold.tick_square,
                Colors.green,
              ),
              _buildReportCard(
                'Low Stock',
                '${report['lowStockProducts'] ?? 0}',
                IconlyBold.info_circle,
                Colors.orange,
              ),
              _buildReportCard(
                'Out of Stock',
                '${report['outOfStockProducts'] ?? 0}',
                IconlyBold.danger,
                Colors.red,
              ),
            ],
          ),
          
          const SizedBox(height: 20),
          
          // Stock Value Card
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(IconlyBold.wallet, color: AppTheme.accentOrange),
                      const SizedBox(width: 8),
                      const Text(
                        'Total Stock Value',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'GHS ${(report['totalStockValue'] ?? 0.0).toStringAsFixed(2)}',
                    style: TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.primaryGreen,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Based on current stock quantities and prices',
                    style: TextStyle(
                      color: AppTheme.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReportCard(String title, String value, IconData icon, Color color) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 32, color: color),
            const SizedBox(height: 8),
            Text(
              value,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              title,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12,
                color: AppTheme.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState(String message, IconData icon, Color color) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Icon(icon, size: 48, color: color),
            const SizedBox(height: 12),
            Text(
              message,
              style: TextStyle(
                fontSize: 16,
                color: color,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Dialog Methods
  
  void _showStockEditDialog(ProductModel product) {
    final controller = TextEditingController(text: product.stockQuantity.toString());
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Edit Stock: ${product.name}'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: controller,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: 'New Stock Quantity (${product.unit})',
                border: const OutlineInputBorder(),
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
            onPressed: () async {
              final newQuantity = int.tryParse(controller.text);
              if (newQuantity != null && newQuantity >= 0) {
                Navigator.pop(context);
                await _updateStock(product.id, newQuantity);
              }
            },
            child: const Text('Update'),
          ),
        ],
      ),
    );
  }

  void _showStockAdjustmentDialog(ProductModel product, {required bool isAddition}) {
    final controller = TextEditingController();
    final reasonController = TextEditingController();
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('${isAddition ? 'Add' : 'Remove'} Stock: ${product.name}'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: controller,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: '${isAddition ? 'Add' : 'Remove'} Quantity (${product.unit})',
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: reasonController,
              decoration: const InputDecoration(
                labelText: 'Reason (optional)',
                border: OutlineInputBorder(),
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
            onPressed: () async {
              final quantity = int.tryParse(controller.text);
              if (quantity != null && quantity > 0) {
                Navigator.pop(context);
                if (isAddition) {
                  await _addStock(product.id, quantity, reasonController.text);
                } else {
                  await _removeStock(product.id, quantity, reasonController.text);
                }
              }
            },
            child: Text(isAddition ? 'Add' : 'Remove'),
          ),
        ],
      ),
    );
  }

  void _showBulkUpdateDialog() {
    // Implementation for bulk update dialog
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Bulk update feature coming soon!'),
      ),
    );
  }

  // Helper Methods
  
  String _getStockStatus(int quantity) {
    if (quantity == 0) return 'Out of Stock';
    if (quantity <= 20) return 'Low Stock';
    return 'In Stock';
  }

  Future<void> _updateStock(String productId, int newQuantity) async {
    setState(() => _isLoading = true);
    
    final stockService = ref.read(stockServiceProvider);
    final success = await stockService.updateProductStock(productId, newQuantity);
    
    setState(() => _isLoading = false);
    
    if (success) {
      _refreshData();
      _showSuccessSnackBar('Stock updated successfully');
    } else {
      _showErrorSnackBar('Failed to update stock');
    }
  }

  Future<void> _addStock(String productId, int quantity, String reason) async {
    setState(() => _isLoading = true);
    
    final stockService = ref.read(stockServiceProvider);
    final success = await stockService.addStock(
      productId, 
      quantity, 
      reason: reason.isNotEmpty ? reason : 'Manual addition'
    );
    
    setState(() => _isLoading = false);
    
    if (success) {
      _refreshData();
      _showSuccessSnackBar('Stock added successfully');
    } else {
      _showErrorSnackBar('Failed to add stock');
    }
  }

  Future<void> _removeStock(String productId, int quantity, String reason) async {
    setState(() => _isLoading = true);
    
    final stockService = ref.read(stockServiceProvider);
    final success = await stockService.removeStock(
      productId, 
      quantity, 
      reason: reason.isNotEmpty ? reason : 'Manual removal'
    );
    
    setState(() => _isLoading = false);
    
    if (success) {
      _refreshData();
      _showSuccessSnackBar('Stock removed successfully');
    } else {
      _showErrorSnackBar('Failed to remove stock');
    }
  }

  void _refreshData() {
    ref.refresh(productsProvider(const ProductFilters()));
    ref.refresh(lowStockProductsProvider);
    ref.refresh(outOfStockProductsProvider);
    ref.refresh(stockReportProvider);
  }

  void _showSuccessSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppTheme.primaryGreen,
      ),
    );
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
      ),
    );
  }
}
