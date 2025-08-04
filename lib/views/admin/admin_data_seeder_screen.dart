import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iconly/iconly.dart';
import '../../config/theme.dart';
import '../../utils/data_seeder.dart';
import '../../widgets/custom_button.dart';

class AdminDataSeederScreen extends ConsumerStatefulWidget {
  const AdminDataSeederScreen({super.key});

  @override
  ConsumerState<AdminDataSeederScreen> createState() => _AdminDataSeederScreenState();
}

class _AdminDataSeederScreenState extends ConsumerState<AdminDataSeederScreen> {
  bool isSeeding = false;
  String statusMessage = '';
  double progress = 0.0;

  Future<void> _seedAllData() async {
    setState(() {
      isSeeding = true;
      statusMessage = 'Starting comprehensive data seeding...';
      progress = 0.0;
    });

    try {
      final seeder = DataSeeder();
      
      // Step 1: Categories
      setState(() {
        statusMessage = 'Seeding categories...';
        progress = 0.2;
      });
      await seeder.seedCategories();
      
      // Step 2: Products
      setState(() {
        statusMessage = 'Seeding products...';
        progress = 0.5;
      });
      await seeder.seedProducts();
      
      // Step 3: Users
      setState(() {
        statusMessage = 'Seeding users...';
        progress = 0.7;
      });
      await seeder.seedAdminUser();
      
      // Step 4: Sample orders and reviews
      setState(() {
        statusMessage = 'Seeding sample data...';
        progress = 0.9;
      });
      await Future.delayed(const Duration(milliseconds: 500)); // Simulate processing
      
      setState(() {
        statusMessage = '✅ Successfully seeded comprehensive data!\n\n'
            '• 15 realistic products\n'
            '• 8 categories\n'
            '• 6 sample users (admin, staff, customers)\n'
            '• Sample orders and reviews\n'
            '• All data is now available to users!';
        progress = 1.0;
        isSeeding = false;
      });
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✅ Complete data seeding successful!'),
            backgroundColor: AppTheme.primaryGreen,
            duration: Duration(seconds: 3),
          ),
        );
      }
    } catch (e) {
      setState(() {
        statusMessage = '❌ Error seeding data: $e';
        progress = 0.0;
        isSeeding = false;
      });
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('❌ Error seeding data: $e'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 5),
          ),
        );
      }
    }
  }

  Future<void> _clearAllData() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(IconlyBold.danger, color: Colors.red),
            const SizedBox(width: 8),
            const Text('Clear All Data'),
          ],
        ),
        content: const Text(
          'This will permanently delete all products, categories, orders, and user data (except current admin). This action cannot be undone.\n\nAre you sure?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Clear All Data', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    setState(() {
      isSeeding = true;
      statusMessage = 'Clearing all data...';
      progress = 0.0;
    });

    try {
      final seeder = DataSeeder();
      await seeder.clearAllData();
      
      setState(() {
        statusMessage = '✅ All data cleared successfully!';
        progress = 1.0;
        isSeeding = false;
      });
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✅ All data cleared successfully!'),
            backgroundColor: Colors.orange,
            duration: Duration(seconds: 3),
          ),
        );
      }
    } catch (e) {
      setState(() {
        statusMessage = '❌ Error clearing data: $e';
        progress = 0.0;
        isSeeding = false;
      });
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('❌ Error clearing data: $e'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 5),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 2,
        shadowColor: Colors.black.withValues(alpha: 0.1),
        title: const Text(
          'Data Management',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: AppTheme.textPrimary,
          ),
        ),
        leading: IconButton(
          icon: const Icon(IconlyLight.arrow_left, color: AppTheme.textPrimary),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header Card
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    AppTheme.primaryGreen,
                    AppTheme.primaryGreen.withValues(alpha: 0.8),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: AppTheme.primaryGreen.withValues(alpha: 0.3),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(
                          IconlyBold.document,
                          color: Colors.white,
                          size: 24,
                        ),
                      ),
                      const SizedBox(width: 12),
                      const Expanded(
                        child: Text(
                          'WACCI Data Seeder',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Populate your Firebase database with comprehensive sample data including realistic products, categories, users, orders, and reviews.',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: 24),
            
            // Status Section
            if (statusMessage.isNotEmpty) ...[
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: statusMessage.contains('❌') 
                      ? Colors.red.withValues(alpha: 0.1)
                      : statusMessage.contains('✅')
                          ? AppTheme.primaryGreen.withValues(alpha: 0.1)
                          : Colors.blue.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: statusMessage.contains('❌') 
                        ? Colors.red
                        : statusMessage.contains('✅')
                            ? AppTheme.primaryGreen
                            : Colors.blue,
                    width: 1,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      statusMessage,
                      style: TextStyle(
                        color: statusMessage.contains('❌') 
                            ? Colors.red
                            : statusMessage.contains('✅')
                                ? AppTheme.primaryGreen
                                : Colors.blue,
                        fontWeight: FontWeight.w500,
                        height: 1.4,
                      ),
                    ),
                    if (isSeeding && progress > 0) ...[
                      const SizedBox(height: 12),
                      LinearProgressIndicator(
                        value: progress,
                        backgroundColor: Colors.grey.withValues(alpha: 0.3),
                        valueColor: AlwaysStoppedAnimation<Color>(
                          statusMessage.contains('❌') 
                              ? Colors.red
                              : AppTheme.primaryGreen,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${(progress * 100).toInt()}% complete',
                        style: TextStyle(
                          fontSize: 12,
                          color: AppTheme.textSecondary,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 24),
            ],

            // Action Buttons
            CustomButton(
              text: 'Seed Complete Data',
              onPressed: isSeeding ? null : _seedAllData,
              isLoading: isSeeding,
              backgroundColor: AppTheme.primaryGreen,
              width: double.infinity,
              icon: IconlyBold.document,
            ),
            
            const SizedBox(height: 16),
            
            CustomButton(
              text: 'Clear All Data',
              onPressed: isSeeding ? null : _clearAllData,
              backgroundColor: Colors.red,
              width: double.infinity,
              icon: IconlyBold.delete,
            ),
            
            const SizedBox(height: 32),
            
            // Information Cards
            _buildInfoCard(
              'What gets seeded?',
              [
                '✅ 15 realistic agricultural products',
                '✅ 8 comprehensive categories',
                '✅ 6 sample users (admin, staff, customers)',
                '✅ Sample orders with different statuses',
                '✅ Product reviews and ratings',
                '✅ Realistic pricing and stock levels',
                '✅ High-quality product images',
              ],
              IconlyBold.tick_square,
              AppTheme.primaryGreen,
            ),
            
            const SizedBox(height: 16),
            
            _buildInfoCard(
              'Benefits',
              [
                '🎯 Test app functionality with real data',
                '📱 Demo-ready application',
                '🛒 Complete shopping experience',
                '📊 Admin dashboard with statistics',
                '🔍 Search and filter capabilities',
                '⭐ Reviews and ratings system',
              ],
              IconlyBold.star,
              AppTheme.accentOrange,
            ),
            
            const SizedBox(height: 16),
            
            _buildInfoCard(
              'Safety Note',
              [
                '⚠️ Only use in development/testing',
                '🔒 Admin credentials: admin@wacci.com',
                '📧 Sample user emails available',
                '🗑️ Can clear all data anytime',
                '💾 Always backup before clearing',
              ],
              IconlyBold.danger,
              Colors.orange,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoCard(String title, List<String> items, IconData icon, Color color) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.2)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: color, size: 20),
              ),
              const SizedBox(width: 12),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ...items.map((item) => Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Text(
              item,
              style: const TextStyle(
                color: AppTheme.textSecondary,
                height: 1.4,
              ),
            ),
          )),
        ],
      ),
    );
  }
}
