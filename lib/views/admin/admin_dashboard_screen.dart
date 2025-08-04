import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../services/firebase_service.dart';

// Provider for real-time admin statistics
final adminStatsProvider = StreamProvider<Map<String, dynamic>>((ref) {
  final firebase = FirebaseService();
  return Stream.periodic(const Duration(seconds: 30)).asyncExpand((_) async* {
    try {
      // Get products count
      final productsSnapshot = await firebase.products.get();
      final products = productsSnapshot.docs;
      
      final usersSnapshot = await firebase.users.get();
      final users = usersSnapshot.docs;
      
      final ordersSnapshot = await firebase.firestore.collection('orders').get();
      final orders = ordersSnapshot.docs;
      
      final categoriesSnapshot = await firebase.categories.get();
      final categories = categoriesSnapshot.docs;

      // Calculate total revenue
      double totalRevenue = 0;
      for (var order in orders) {
        final data = order.data();
        if (data['grandTotal'] != null) {
          totalRevenue += (data['grandTotal'] as num).toDouble();
        }
      }

      // Calculate pending orders
      int pendingOrders = orders.where((order) {
        final data = order.data();
        return data['status'] == 'processing' || data['status'] == 'pending';
      }).length;

      // Calculate available products
      int availableProducts = products.where((product) {
        final data = product.data() as Map<String, dynamic>;
        return (data['isAvailable'] == true) && ((data['stockQuantity'] ?? 0) > 0);
      }).length;

      // Calculate customers count
      int customersCount = users.where((user) {
        final data = user.data() as Map<String, dynamic>;
        return data['role'] == 'customer';
      }).length;

      yield {
        'totalProducts': products.length,
        'availableProducts': availableProducts,
        'totalUsers': users.length,
        'customersCount': customersCount,
        'totalOrders': orders.length,
        'pendingOrders': pendingOrders,
        'totalCategories': categories.length,
        'totalRevenue': totalRevenue,
        'lastUpdated': DateTime.now(),
      };
    } catch (e) {
      yield {
        'error': e.toString(),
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
                const Text(
                  'Welcome to Admin Dashboard',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Monitor your business performance in real-time',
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
              ),
              _buildStatCard(
                context,
                'Available Products',
                '${stats['availableProducts'] ?? 0}',
                Icons.check_circle,
                Colors.green,
              ),
              _buildStatCard(
                context,
                'Total Orders',
                '${stats['totalOrders'] ?? 0}',
                Icons.shopping_bag,
                Colors.orange,
              ),
              _buildStatCard(
                context,
                'Customers',
                '${stats['customersCount'] ?? 0}',
                Icons.people,
                Colors.purple,
              ),
            ],
          ),
          
          const SizedBox(height: 24),
          
          // Revenue and Alert Cards
          Row(
            children: [
              Expanded(
                child: _buildRevenueCard(context, stats['totalRevenue'] ?? 0.0),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _buildAlertCard(context, stats),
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
                        'Seed Data',
                        Icons.cloud_download,
                        Colors.purple,
                        () => Navigator.pushNamed(context, '/admin-data-seeder'),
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
    Color color,
  ) {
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
          ],
        ),
      ),
    );
  }

  Widget _buildRevenueCard(BuildContext context, double revenue) {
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
                const Text(
                  'Total Revenue',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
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
              'From all orders',
              style: TextStyle(
                color: Colors.grey[600],
                fontSize: 14,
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
                const Text(
                  'Alerts',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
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
            Text(
              label,
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
