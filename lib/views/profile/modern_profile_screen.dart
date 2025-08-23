import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/auth_provider.dart';
import '../../models/user_model.dart';
import '../../config/theme.dart';
import '../../config/routes.dart';
import 'profile_navigation_helper.dart';

class ModernProfileScreen extends ConsumerWidget {
  final bool isInTabView;
  
  const ModernProfileScreen({
    super.key, 
    this.isInTabView = false,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authNotifierProvider);
    
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      body: authState.when(
        data: (userData) => userData != null 
          ? _buildUserProfile(context, ref, userData)
          : _buildGuestProfile(context),
        loading: () => const Center(
          child: CircularProgressIndicator(
            valueColor: AlwaysStoppedAnimation<Color>(AppTheme.primaryGreen),
          ),
        ),
        error: (error, stack) => _buildErrorState(context, error.toString()),
      ),
    );
  }

  Widget _buildUserProfile(BuildContext context, WidgetRef ref, UserModel user) {
    return CustomScrollView(
      slivers: [
        // Clean App Bar with Profile Header
        SliverAppBar(
          expandedHeight: 320,
          floating: false,
          pinned: true,
          backgroundColor: AppTheme.cardColor,
          elevation: 0,
          leading: isInTabView ? null : IconButton(
            icon: Icon(Icons.arrow_back_ios, color: AppTheme.textPrimary, size: 20),
            onPressed: () => Navigator.pop(context),
          ),
          flexibleSpace: FlexibleSpaceBar(
            background: _buildProfileHeader(user),
            collapseMode: CollapseMode.parallax,
          ),
        ),
        
        // Profile Content
        SliverToBoxAdapter(
          child: _buildProfileContent(context, ref, user),
        ),
      ],
    );
  }

  Widget _buildProfileHeader(UserModel user) {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.cardColor,
      ),
      child: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(AppTheme.spacing24, AppTheme.spacing40, AppTheme.spacing24, AppTheme.spacing32),
          child: Column(
            children: [
              // Profile Image with clean shadow
              Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  boxShadow: AppTheme.shadowLarge,
                ),
                child: ClipOval(
                  child: user.profileImageUrl != null
                    ? Image.network(
                        user.profileImageUrl!,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) => 
                          _buildAvatarFallback(user),
                      )
                    : _buildAvatarFallback(user),
                ),
              ),
              SizedBox(height: AppTheme.spacing20),
              
              // User Name with modern typography
              Text(
                user.fullName,
                style: TextStyle(
                  color: AppTheme.textPrimary,
                  fontSize: 28,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.5,
                ),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: AppTheme.spacing8),
              
              // Email with subtle styling
              Text(
                user.email,
                style: TextStyle(
                  color: AppTheme.textSecondary,
                  fontSize: 16,
                  fontWeight: FontWeight.w400,
                ),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: AppTheme.spacing16),
              
              // Role badge with Bolt-inspired design
              Container(
                padding: EdgeInsets.symmetric(horizontal: AppTheme.spacing16, vertical: AppTheme.spacing8),
                decoration: BoxDecoration(
                  color: AppTheme.primaryGreen.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(AppTheme.radiusXXLarge),
                  border: Border.all(
                    color: AppTheme.primaryGreen.withOpacity(0.2),
                    width: 1,
                  ),
                ),
                child: Text(
                  _getRoleDisplayName(user.role),
                  style: TextStyle(
                    color: AppTheme.primaryGreen,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAvatarFallback(UserModel user) {
    return Container(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppTheme.primaryGreen,
            AppTheme.darkGreen,
          ],
        ),
      ),
      child: Center(
        child: Text(
          user.firstName.isNotEmpty ? user.firstName[0].toUpperCase() : 'U',
          style: const TextStyle(
            color: Colors.white,
            fontSize: 42,
            fontWeight: FontWeight.w600,
            letterSpacing: 1,
          ),
        ),
      ),
    );
  }

  Widget _buildProfileContent(BuildContext context, WidgetRef ref, UserModel user) {
    return Padding(
      padding: EdgeInsets.all(AppTheme.spacing24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Quick Stats for Admin
          if (user.role == UserRole.admin) ...[
            _buildAdminStats(),
            SizedBox(height: AppTheme.spacing24),
          ],
          
          // Account Section
          _buildSection(
            'Account',
            _getAccountMenuItems(context, user),
          ),
          
          SizedBox(height: AppTheme.spacing24),
          
          // Orders Section (for customers) or Management (for admins)
          _buildSection(
            user.role == UserRole.admin ? 'Management' : 'Orders & Favorites',
            user.role == UserRole.admin 
              ? _getAdminMenuItems(context) 
              : _getCustomerMenuItems(context),
          ),
          
          SizedBox(height: AppTheme.spacing24),
          
          // Settings Section
          _buildSection(
            'Settings',
            _getSettingsMenuItems(context),
          ),
          
          // Logout Button
          _buildLogoutButton(context, ref),
          
          SizedBox(height: AppTheme.spacing40),
        ],
      ),
    );
  }

  Widget _buildAdminStats() {
    return Container(
      margin: EdgeInsets.only(bottom: AppTheme.spacing4),
      decoration: AppTheme.cardDecoration,
      child: Padding(
        padding: AppTheme.paddingLarge,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Overview',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: AppTheme.textPrimary,
                letterSpacing: -0.3,
              ),
            ),
            SizedBox(height: AppTheme.spacing20),
            Row(
              children: [
                Expanded(
                  child: _buildStatCard('Orders', '156', Icons.receipt_long_outlined, AppTheme.successColor),
                ),
                SizedBox(width: AppTheme.spacing16),
                Expanded(
                  child: _buildStatCard('Products', '89', Icons.inventory_2_outlined, AppTheme.accentBlue),
                ),
                SizedBox(width: AppTheme.spacing16),
                Expanded(
                  child: _buildStatCard('Users', '234', Icons.people_outline, AppTheme.infoColor),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return Container(
      padding: EdgeInsets.all(AppTheme.spacing20),
      decoration: BoxDecoration(
        color: color.withOpacity(0.06),
        borderRadius: BorderRadius.circular(AppTheme.radiusLarge),
        border: Border.all(
          color: color.withOpacity(0.1),
          width: 1,
        ),
      ),
      child: Column(
        children: [
          Container(
            padding: EdgeInsets.all(AppTheme.spacing12),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
            ),
            child: Icon(icon, color: color, size: 24),
          ),
          SizedBox(height: AppTheme.spacing12),
          Text(
            value,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w700,
              color: color,
              letterSpacing: -0.5,
            ),
          ),
          SizedBox(height: AppTheme.spacing4),
          Text(
            title,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: AppTheme.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSection(String title, List<_ProfileMenuItem> items) {
    return Container(
      margin: EdgeInsets.only(bottom: AppTheme.spacing4),
      decoration: AppTheme.cardDecoration,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(AppTheme.spacing24, AppTheme.spacing24, AppTheme.spacing24, AppTheme.spacing8),
            child: Text(
              title,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: AppTheme.textPrimary,
                letterSpacing: -0.3,
              ),
            ),
          ),
          ...items.asMap().entries.map((entry) {
            final index = entry.key;
            final item = entry.value;
            final isLast = index == items.length - 1;
            
            return _buildMenuItem(item, isLast);
          }),
        ],
      ),
    );
  }

  Widget _buildMenuItem(_ProfileMenuItem item, [bool isLast = false]) {
    return Container(
      margin: EdgeInsets.only(
        left: AppTheme.spacing24,
        right: AppTheme.spacing24,
        bottom: isLast ? AppTheme.spacing24 : 0,
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: item.onTap,
          borderRadius: BorderRadius.circular(AppTheme.radiusLarge),
          child: Container(
            padding: EdgeInsets.all(AppTheme.spacing20),
            child: Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: item.color.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(AppTheme.radiusMedium + 2),
                  ),
                  child: Icon(
                    item.icon,
                    color: item.color,
                    size: 22,
                  ),
                ),
                SizedBox(width: AppTheme.spacing16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.title,
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 16,
                          color: AppTheme.textPrimary,
                          letterSpacing: -0.2,
                        ),
                      ),
                      if (item.subtitle != null) ...[
                        SizedBox(height: AppTheme.spacing2),
                        Text(
                          item.subtitle!,
                          style: TextStyle(
                            color: AppTheme.textSecondary,
                            fontSize: 14,
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                Container(
                  padding: EdgeInsets.all(AppTheme.spacing8),
                  decoration: BoxDecoration(
                    color: AppTheme.textSecondary.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(AppTheme.radiusSmall),
                  ),
                  child: Icon(
                    Icons.chevron_right,
                    size: 18,
                    color: AppTheme.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLogoutButton(BuildContext context, WidgetRef ref) {
    return Container(
      margin: EdgeInsets.only(top: AppTheme.spacing8),
      decoration: AppTheme.cardDecoration,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => _showLogoutDialog(context, ref),
          borderRadius: BorderRadius.circular(AppTheme.radiusLarge),
          child: Container(
            padding: EdgeInsets.all(AppTheme.spacing24),
            child: Container(
              padding: EdgeInsets.all(AppTheme.spacing20),
              decoration: BoxDecoration(
                color: AppTheme.errorColor.withOpacity(0.06),
                borderRadius: BorderRadius.circular(AppTheme.radiusLarge),
                border: Border.all(
                  color: AppTheme.errorColor.withOpacity(0.2),
                  width: 1,
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: EdgeInsets.all(AppTheme.spacing8),
                    decoration: BoxDecoration(
                      color: AppTheme.errorColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(AppTheme.radiusSmall),
                    ),
                    child: Icon(
                      Icons.logout_outlined,
                      color: AppTheme.errorColor,
                      size: 20,
                    ),
                  ),
                  SizedBox(width: AppTheme.spacing12),
                  Text(
                    'Sign Out',
                    style: TextStyle(
                      color: AppTheme.errorColor,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      letterSpacing: -0.2,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildGuestProfile(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                color: const Color(0xFF2563EB).withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.person_outline,
                size: 60,
                color: Color(0xFF2563EB),
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              'Welcome to WACCI',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Sign in to access your profile, orders, and personalized recommendations',
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey[600],
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => Navigator.pushNamed(context, AppRoutes.login),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF2563EB),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text(
                  'Sign In',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            TextButton(
              onPressed: () => Navigator.pushNamed(context, AppRoutes.register),
              child: const Text(
                'Create Account',
                style: TextStyle(
                  color: Color(0xFF2563EB),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorState(BuildContext context, String error) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline,
              size: 64,
              color: Colors.red[400],
            ),
            const SizedBox(height: 16),
            Text(
              'Something went wrong',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: Colors.grey[800],
              ),
            ),
            const SizedBox(height: 8),
            Text(
              error,
              style: TextStyle(
                color: Colors.grey[600],
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () => Navigator.pushReplacementNamed(context, AppRoutes.main),
              child: const Text('Go Home'),
            ),
          ],
        ),
      ),
    );
  }

  List<_ProfileMenuItem> _getAccountMenuItems(BuildContext context, UserModel user) {
    return [
      _ProfileMenuItem(
        icon: Icons.edit_outlined,
        title: 'Edit Profile',
        subtitle: 'Update your personal information',
        color: const Color(0xFF3B82F6),
        onTap: () => ProfileNavigationHelper.navigateToEditProfile(context),
      ),
      _ProfileMenuItem(
        icon: Icons.location_on_outlined,
        title: 'Addresses',
        subtitle: 'Manage delivery addresses',
        color: const Color(0xFF10B981),
        onTap: () => ProfileNavigationHelper.navigateToAddresses(context),
      ),
      if (user.role == UserRole.customer) 
        _ProfileMenuItem(
          icon: Icons.payment_outlined,
          title: 'Payment Methods',
          subtitle: 'Manage payment options',
          color: const Color(0xFF8B5CF6),
          onTap: () => ProfileNavigationHelper.navigateToPaymentMethods(context),
        ),
    ];
  }

  List<_ProfileMenuItem> _getCustomerMenuItems(BuildContext context) {
    return [
      _ProfileMenuItem(
        icon: Icons.shopping_bag_outlined,
        title: 'Order History',
        subtitle: 'View your past orders',
        color: const Color(0xFF059669),
        onTap: () => ProfileNavigationHelper.navigateToOrderHistory(context),
      ),
      _ProfileMenuItem(
        icon: Icons.favorite_outline,
        title: 'Wishlist',
        subtitle: 'Your saved products',
        color: const Color(0xFFEF4444),
        onTap: () => ProfileNavigationHelper.navigateToWishlist(context),
      ),
      _ProfileMenuItem(
        icon: Icons.track_changes_outlined,
        title: 'Track Orders',
        subtitle: 'Follow your current orders',
        color: const Color(0xFFF59E0B),
        onTap: () => ProfileNavigationHelper.navigateToTrackOrders(context),
      ),
    ];
  }

  List<_ProfileMenuItem> _getAdminMenuItems(BuildContext context) {
    return [
      _ProfileMenuItem(
        icon: Icons.dashboard_outlined,
        title: 'Dashboard',
        subtitle: 'View analytics and overview',
        color: const Color(0xFF3B82F6),
        onTap: () => ProfileNavigationHelper.navigateToAdminDashboard(context),
      ),
      _ProfileMenuItem(
        icon: Icons.inventory_outlined,
        title: 'Products',
        subtitle: 'Manage product catalog',
        color: const Color(0xFF10B981),
        onTap: () => ProfileNavigationHelper.navigateToProductManagement(context),
      ),
      _ProfileMenuItem(
        icon: Icons.shopping_cart_outlined,
        title: 'Orders',
        subtitle: 'Manage customer orders',
        color: const Color(0xFFF59E0B),
        onTap: () => ProfileNavigationHelper.navigateToOrderManagement(context),
      ),
      _ProfileMenuItem(
        icon: Icons.people_outline,
        title: 'Users',
        subtitle: 'Manage user accounts',
        color: const Color(0xFF8B5CF6),
        onTap: () => ProfileNavigationHelper.navigateToUserManagement(context),
      ),
    ];
  }

  List<_ProfileMenuItem> _getSettingsMenuItems(BuildContext context) {
    return [
      _ProfileMenuItem(
        icon: Icons.notifications_outlined,
        title: 'Notifications',
        subtitle: 'Manage your preferences',
        color: const Color(0xFF3B82F6),
        onTap: () => ProfileNavigationHelper.navigateToNotificationSettings(context),
      ),
      _ProfileMenuItem(
        icon: Icons.security_outlined,
        title: 'Privacy & Security',
        subtitle: 'Password and privacy settings',
        color: const Color(0xFF10B981),
        onTap: () => ProfileNavigationHelper.navigateToPrivacySecurity(context),
      ),
      _ProfileMenuItem(
        icon: Icons.help_outline,
        title: 'Help & Support',
        subtitle: 'Get help and contact us',
        color: const Color(0xFF8B5CF6),
        onTap: () => ProfileNavigationHelper.navigateToHelpSupport(context),
      ),
      _ProfileMenuItem(
        icon: Icons.info_outline,
        title: 'About',
        subtitle: 'App version and information',
        color: const Color(0xFF6B7280),
        onTap: () => ProfileNavigationHelper.navigateToAbout(context),
      ),
    ];
  }

  String _getRoleDisplayName(UserRole role) {
    switch (role) {
      case UserRole.admin:
        return 'Administrator';
      case UserRole.staff:
        return 'Staff Member';
      case UserRole.customer:
        return 'Customer';
    }
  }

  void _showLogoutDialog(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        title: const Text('Sign Out'),
        content: const Text('Are you sure you want to sign out?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              ref.read(authServiceProvider).signOut();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
            ),
            child: const Text(
              'Sign Out',
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }
}

class _ProfileMenuItem {
  final IconData icon;
  final String title;
  final String? subtitle;
  final Color color;
  final VoidCallback onTap;

  _ProfileMenuItem({
    required this.icon,
    required this.title,
    this.subtitle,
    required this.color,
    required this.onTap,
  });
}
