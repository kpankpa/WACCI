import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../services/firebase_service.dart';
import '../../services/data_migration_service.dart';
import '../../providers/auth_provider.dart';
import '../../config/theme.dart';

// Global function for admin logout dialog
Future<void> _showAdminLogoutDialog(BuildContext context, WidgetRef ref) async {
  return showDialog(
    context: context,
    builder: (context) => AlertDialog(
      title: const Row(
        children: [
          Icon(Icons.logout, color: Colors.red),
          SizedBox(width: 8),
          Text('Logout'),
        ],
      ),
      content: const Text('Are you sure you want to logout from admin panel?'),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: () async {
            Navigator.of(context).pop();
            try {
              await ref.read(authNotifierProvider.notifier).signOut();
              if (context.mounted) {
                Navigator.of(context).pushReplacementNamed('/');
              }
            } catch (e) {
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Error logging out: $e'),
                    backgroundColor: Colors.red,
                  ),
                );
              }
            }
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.red,
            foregroundColor: Colors.white,
          ),
          child: const Text('Logout'),
        ),
      ],
    ),
  );
}

// Provider for real-time admin statistics
final adminStatsProvider = StreamProvider<Map<String, dynamic>>((ref) {
  final firebase = FirebaseService();
  return Stream.periodic(const Duration(seconds: 30)).asyncExpand((_) async* {
    try {
      // Get collections data with error handling
      final List<Future> futures = [
        firebase.products.get(),
        firebase.users.get(),
        firebase.firestore.collection('orders').get(),
        firebase.categories.get(),
      ];
      
      final results = await Future.wait(futures);
      final products = results[0].docs;
      final users = results[1].docs;
      final orders = results[2].docs;
      final categories = results[3].docs;

      // Calculate metrics safely
      double totalRevenue = 0;
      int pendingOrders = 0;
      int completedOrders = 0;
      
      for (var order in orders) {
        try {
          final data = order.data() as Map<String, dynamic>;
          final status = data['status'] ?? '';
          final total = data['grandTotal'];
          
          if (total != null) {
            totalRevenue += (total as num).toDouble();
          }
          
          if (status == 'processing' || status == 'pending') {
            pendingOrders++;
          } else if (status == 'delivered' || status == 'completed') {
            completedOrders++;
          }
        } catch (e) {
          // Skip invalid order data
          continue;
        }
      }

      // Calculate product metrics
      int availableProducts = 0;
      int lowStockProducts = 0;
      int outOfStockProducts = 0;
      
      for (var product in products) {
        try {
          final data = product.data() as Map<String, dynamic>;
          final isAvailable = data['isAvailable'] ?? false;
          final stock = data['stockQuantity'] ?? 0;
          
          if (isAvailable && stock > 0) {
            availableProducts++;
          }
          if (stock <= 5 && stock > 0) {
            lowStockProducts++;
          }
          if (stock == 0) {
            outOfStockProducts++;
          }
        } catch (e) {
          continue;
        }
      }

      // Calculate user metrics
      int customersCount = 0;
      int adminsCount = 0;
      int activeUsers = 0;
      
      for (var user in users) {
        try {
          final data = user.data() as Map<String, dynamic>;
          final role = data['role'] ?? 'customer';
          final isActive = data['isActive'] ?? true;
          
          if (role == 'customer') {
            customersCount++;
          } else if (role == 'admin') {
            adminsCount++;
          }
          
          if (isActive) {
            activeUsers++;
          }
        } catch (e) {
          continue;
        }
      }

      yield {
        'totalProducts': products.length,
        'availableProducts': availableProducts,
        'lowStockProducts': lowStockProducts,
        'outOfStockProducts': outOfStockProducts,
        'totalUsers': users.length,
        'customersCount': customersCount,
        'adminsCount': adminsCount,
        'activeUsers': activeUsers,
        'totalOrders': orders.length,
        'pendingOrders': pendingOrders,
        'completedOrders': completedOrders,
        'totalCategories': categories.length,
        'totalRevenue': totalRevenue,
        'averageOrderValue': orders.isNotEmpty ? totalRevenue / orders.length : 0.0,
        'lastUpdated': DateTime.now(),
      };
    } catch (e) {
      yield {
        'error': e.toString(),
        'totalProducts': 0,
        'availableProducts': 0,
        'lowStockProducts': 0,
        'outOfStockProducts': 0,
        'totalUsers': 0,
        'customersCount': 0,
        'adminsCount': 0,
        'activeUsers': 0,
        'totalOrders': 0,
        'pendingOrders': 0,
        'completedOrders': 0,
        'totalCategories': 0,
        'totalRevenue': 0.0,
        'averageOrderValue': 0.0,
        'lastUpdated': DateTime.now(),
      };
    }
  });
});

class AdminDashboardScreen extends ConsumerWidget {
  const AdminDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final statsAsync = ref.watch(adminStatsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Dashboard'),
        backgroundColor: AppTheme.primaryGreen,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.account_circle),
            onSelected: (value) async {
              if (value == 'logout') {
                await _showAdminLogoutDialog(context, ref);
              }
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'logout',
                child: Row(
                  children: [
                    Icon(Icons.logout, color: Colors.red),
                    SizedBox(width: 8),
                    Text('Logout'),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: statsAsync.when(
        data: (stats) => _buildDashboardContent(context, stats),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error, size: 64, color: Colors.red),
              const SizedBox(height: 16),
              Text('Error loading dashboard: $error'),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () => ref.refresh(adminStatsProvider),
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDashboardContent(BuildContext context, Map<String, dynamic> stats) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Welcome Header
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Theme.of(context).primaryColor,
                  Theme.of(context).primaryColor.withValues(alpha: 0.8),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'WACCI Admin Dashboard',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                Text(
                  'Monitor WACCI agricultural marketplace performance',
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.white.withValues(alpha: 0.9),
                  ),
                ),
              ],
            ),
          ),
          
          const SizedBox(height: 24),
          
          // Stats Grid
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 2,
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
            childAspectRatio: 1.1,
            children: [
              _buildStatCard(
                context,
                'Total Products',
                '${stats['totalProducts'] ?? 0}',
                Icons.inventory,
                Colors.blue,
                subtitle: '${stats['availableProducts'] ?? 0} available',
              ),
              _buildStatCard(
                context,
                'Low Stock Alert',
                '${stats['lowStockProducts'] ?? 0}',
                Icons.warning,
                Colors.orange,
                subtitle: '${stats['outOfStockProducts'] ?? 0} out of stock',
              ),
              _buildStatCard(
                context,
                'Total Orders',
                '${stats['totalOrders'] ?? 0}',
                Icons.shopping_bag,
                Colors.green,
                subtitle: '${stats['pendingOrders'] ?? 0} pending',
              ),
              _buildStatCard(
                context,
                'Active Users',
                '${stats['activeUsers'] ?? 0}',
                Icons.people,
                Colors.purple,
                subtitle: '${stats['customersCount'] ?? 0} customers',
              ),
            ],
          ),
          
          const SizedBox(height: 24),
          
          // Revenue and Performance Cards
          Row(
            children: [
              Expanded(
                child: _buildRevenueCard(context, stats['totalRevenue'] ?? 0.0, stats['averageOrderValue'] ?? 0.0),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _buildPerformanceCard(context, stats),
              ),
            ],
          ),
          
          const SizedBox(height: 24),
          
          // Quick Actions
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Quick Actions',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: [
                      _buildQuickActionButton(
                        context,
                        'Manage Products',
                        Icons.inventory,
                        Colors.blue,
                        () {
                          // Navigate to products screen via bottom nav (index 1)
                          Navigator.of(context).popUntil((route) => route.isFirst);
                        },
                      ),
                      _buildQuickActionButton(
                        context,
                        'View Orders',
                        Icons.list_alt,
                        Colors.orange,
                        () {
                          // Navigate to orders screen via bottom nav (index 2)
                          Navigator.of(context).popUntil((route) => route.isFirst);
                        },
                      ),
                      _buildQuickActionButton(
                        context,
                        'Manage Users',
                        Icons.people_alt,
                        Colors.green,
                        () {
                          // Navigate to users screen via bottom nav (index 3)
                          Navigator.of(context).popUntil((route) => route.isFirst);
                        },
                      ),
                      _buildQuickActionButton(
                        context,
                        'Migrate Data',
                        Icons.cloud_upload,
                        Colors.purple,
                        () => _showMigrationDialog(context),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(
    BuildContext context,
    String title,
    String value,
    IconData icon,
    Color color, {
    String? subtitle,
  }) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, size: 32, color: color),
            ),
            const SizedBox(height: 12),
            Text(
              value,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              title,
              style: TextStyle(
                color: Colors.grey[600],
                fontSize: 14,
              ),
              textAlign: TextAlign.center,
            ),
            if (subtitle != null) ...[
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: TextStyle(
                  color: Colors.grey[500],
                  fontSize: 12,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildRevenueCard(BuildContext context, double revenue, double averageOrderValue) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.green.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: const Icon(Icons.attach_money, color: Colors.green),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Revenue Stats',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              '\$${revenue.toStringAsFixed(2)}',
              style: const TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: Colors.green,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Total Revenue',
              style: TextStyle(
                color: Colors.grey[600],
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              '\$${averageOrderValue.toStringAsFixed(2)}',
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: Colors.blue,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              'Average Order Value',
              style: TextStyle(
                color: Colors.grey[600],
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAlertCard(BuildContext context, Map<String, dynamic> stats) {
    final pendingOrders = stats['pendingOrders'] ?? 0;
    final totalProducts = stats['totalProducts'] ?? 0;
    final availableProducts = stats['availableProducts'] ?? 0;
    final unavailableProducts = totalProducts - availableProducts;
    
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.orange.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: const Icon(Icons.warning, color: Colors.orange),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Alerts',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (pendingOrders > 0) ...[
              Text(
                '$pendingOrders pending orders',
                style: const TextStyle(
                  fontSize: 14,
                  color: Colors.orange,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 4),
            ],
            if (unavailableProducts > 0) ...[
              Text(
                '$unavailableProducts unavailable products',
                style: const TextStyle(
                  fontSize: 14,
                  color: Colors.red,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 4),
            ],
            if (pendingOrders == 0 && unavailableProducts == 0)
              Text(
                'All good! No alerts',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey[600],
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildPerformanceCard(BuildContext context, Map<String, dynamic> stats) {
    final totalUsers = stats['totalUsers'] ?? 0;
    final activeUsers = stats['activeUsers'] ?? 0;
    final customerActivityRate = totalUsers > 0 ? (activeUsers / totalUsers * 100) : 0.0;
    final totalOrders = stats['totalOrders'] ?? 0;
    final completedOrders = stats['completedOrders'] ?? 0;
    final orderCompletionRate = totalOrders > 0 ? (completedOrders / totalOrders * 100) : 0.0;
    
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.blue.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: const Icon(Icons.trending_up, color: Colors.blue),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Performance Metrics',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${customerActivityRate.toStringAsFixed(1)}%',
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Colors.blue,
                        ),
                      ),
                      Text(
                        'User Activity',
                        style: TextStyle(
                          color: Colors.grey[600],
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${orderCompletionRate.toStringAsFixed(1)}%',
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Colors.green,
                        ),
                      ),
                      Text(
                        'Order Success',
                        style: TextStyle(
                          color: Colors.grey[600],
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickActionButton(
    BuildContext context,
    String label,
    IconData icon,
    Color color,
    VoidCallback onTap,
  ) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
        decoration: BoxDecoration(
          border: Border.all(color: color.withValues(alpha: 0.3)),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 20, color: color),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                label,
                style: TextStyle(
                  color: color,
                  fontWeight: FontWeight.w500,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showMigrationDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => const MigrationDialog(),
    );
  }
}

class MigrationDialog extends StatefulWidget {
  const MigrationDialog({super.key});

  @override
  State<MigrationDialog> createState() => _MigrationDialogState();
}

class _MigrationDialogState extends State<MigrationDialog> {
  bool _isLoading = false;
  bool _forceMode = false;
  String _statusMessage = '';
  final DataMigrationService _migrationService = DataMigrationService();

  Future<void> _runMigration() async {
    setState(() {
      _isLoading = true;
      _statusMessage = _forceMode 
          ? 'Starting force migration (will overwrite existing data)...'
          : 'Starting migration...';
    });

    try {
      setState(() {
        _statusMessage = 'Checking existing data...';
      });

      final success = await _migrationService.runCompleteMigration(force: _forceMode);

      setState(() {
        _isLoading = false;
        _statusMessage = success 
            ? 'Migration completed successfully! 🎉'
            : 'Migration completed with some errors. Check console for details.';
      });

      // Close dialog after 3 seconds if successful
      if (success) {
        await Future.delayed(const Duration(seconds: 3));
        if (mounted) {
          Navigator.of(context).pop();
        }
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
        _statusMessage = 'Migration failed: $e';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Migrate WACCI Data to Firebase'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'This will migrate all WACCI products and categories to Firebase with optimized images.',
          ),
          const SizedBox(height: 16),
          // Force migration checkbox
          CheckboxListTile(
            value: _forceMode,
            onChanged: _isLoading ? null : (value) {
              setState(() {
                _forceMode = value ?? false;
              });
            },
            title: const Text('Force Migration'),
            subtitle: Text(
              'Overwrite existing data in Firebase',
              style: TextStyle(
                fontSize: 12,
                color: _forceMode ? Colors.red : Colors.grey,
              ),
            ),
            dense: true,
            contentPadding: EdgeInsets.zero,
          ),
          const SizedBox(height: 16),
          if (_statusMessage.isNotEmpty) ...[
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppTheme.primaryGreen.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                _statusMessage,
                style: const TextStyle(fontWeight: FontWeight.w500),
              ),
            ),
            const SizedBox(height: 16),
          ],
          if (_isLoading) ...[
            const LinearProgressIndicator(),
            const SizedBox(height: 16),
          ],
        ],
      ),
      actions: [
        TextButton(
          onPressed: _isLoading ? null : () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: _isLoading ? null : _runMigration,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppTheme.primaryGreen,
            foregroundColor: Colors.white,
          ),
          child: _isLoading
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
              : const Text('Start Migration'),
        ),
      ],
    );
  }

}
