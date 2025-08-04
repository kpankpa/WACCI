import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iconly/iconly.dart';
import '../../config/theme.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/loading_spinner.dart';

class ProfileScreen extends ConsumerWidget {
  final bool isInTabView;
  
  const ProfileScreen({
    super.key, 
    this.isInTabView = false,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userAsync = ref.watch(currentUserProvider);
    final authState = ref.watch(currentUserModelProvider);

    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        // Only show back button if not in tab view
        leading: isInTabView ? null : IconButton(
          icon: const Icon(IconlyLight.arrow_left, color: AppTheme.textPrimary),
          onPressed: () {
            print('🔙 [PROFILE] Back button pressed');
            if (Navigator.canPop(context)) {
              Navigator.pop(context);
            } else {
              print('❌ [PROFILE] Cannot pop, no previous route');
              // If we can't pop, it means we're likely in a tab view
              // Show a message or handle differently
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Use the bottom navigation to switch screens'),
                  duration: Duration(seconds: 2),
                ),
              );
            }
          },
        ),
        title: Text(
          'Profile',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w600,
            color: AppTheme.textPrimary,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(IconlyLight.setting, color: AppTheme.textPrimary),
            onPressed: () => Navigator.pushNamed(context, '/settings'),
          ),
        ],
      ),
      body: userAsync == null
          ? _buildGuestView(context, ref)
          : authState.isLoading
              ? const Center(child: LoadingSpinner())
              : _buildUserProfile(context, ref, userAsync),
    );
  }

  Widget _buildGuestView(BuildContext context, WidgetRef ref) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(32),
              decoration: BoxDecoration(
                color: AppTheme.lightGreen.withValues(alpha: 0.2),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                IconlyBold.profile,
                size: 64,
                color: AppTheme.primaryGreen,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'Welcome to WACCI',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Sign in to access your profile, orders, and personalized recommendations',
              style: const TextStyle(
                color: AppTheme.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),
            CustomButton(
              text: 'Sign In',
              onPressed: () => Navigator.pushNamed(context, '/login'),
              width: double.infinity,
            ),
            const SizedBox(height: 12),
            TextButton(
              onPressed: () => Navigator.pushNamed(context, '/register'),
              child: const Text(
                'Create Account',
                style: TextStyle(
                  color: AppTheme.primaryGreen,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildUserProfile(BuildContext context, WidgetRef ref, user) {
    print(' [PROFILE] Building user profile...');
    print(' [PROFILE] User type: ${user.runtimeType}');
    print('[PROFILE] User email: ${user?.email}');
    print('[PROFILE] User fullName: ${user?.fullName}');
    print('[PROFILE] User profileImageUrl: ${user?.profileImageUrl}');
    print('[PROFILE] User isEmailVerified: ${user?.isEmailVerified}');
    
    return SingleChildScrollView(
      child: Column(
        children: [
          // Profile Header
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(24),
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(bottom: Radius.circular(20)),
            ),
            child: Column(
              children: [
                // Profile Image
                Container(
                  width: 100,
                  height: 100,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppTheme.primaryGreen,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.1),
                        blurRadius: 8,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  // Profile Image - handles cases where user has no photo
                  child: user.profileImageUrl != null && user.profileImageUrl!.isNotEmpty
                      ? ClipOval(
                          child: Image.network(
                            user.profileImageUrl!,
                            width: 100,
                            height: 100,
                            fit: BoxFit.cover,
                            loadingBuilder: (context, child, loadingProgress) {
                              if (loadingProgress == null) return child;
                              return _buildInitialAvatar(user.fullName.isNotEmpty ? user.fullName : 'User Name');
                            },
                            errorBuilder: (context, error, stackTrace) {
                              print('🖼️ [PROFILE] Profile image failed to load: $error');
                              return _buildInitialAvatar(user.fullName.isNotEmpty ? user.fullName : 'User Name');
                            },
                          ),
                        )
                      : _buildInitialAvatar(user.fullName.isNotEmpty ? user.fullName : 'User Name'),
                ),
                const SizedBox(height: 16),
                Text(
                  user.fullName.isNotEmpty ? user.fullName : 'User Name',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  user.email,
                  style: const TextStyle(
                    color: AppTheme.textSecondary,
                  ),
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: user.isEmailVerified 
                        ? AppTheme.successColor.withValues(alpha: 0.2)
                        : AppTheme.warningColor.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(
                    user.isEmailVerified ? 'Verified' : 'Unverified',
                    style: TextStyle(
                      color: user.isEmailVerified 
                          ? AppTheme.successColor
                          : AppTheme.warningColor,
                      fontWeight: FontWeight.w500,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          // Menu Options
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              children: [
                _buildMenuSection(
                  context,
                  'Account',
                  [
                    _MenuOption(
                      icon: IconlyBold.profile,
                      title: 'Edit Profile',
                      subtitle: 'Update your personal information',
                      onTap: () => Navigator.pushNamed(context, '/edit-profile'),
                    ),
                    _MenuOption(
                      icon: IconlyBold.location,
                      title: 'Addresses',
                      subtitle: 'Manage delivery addresses',
                      onTap: () => Navigator.pushNamed(context, '/addresses'),
                    ),
                    _MenuOption(
                      icon: IconlyBold.wallet,
                      title: 'Payment Methods',
                      subtitle: 'Manage payment options',
                      onTap: () => Navigator.pushNamed(context, '/payment-methods'),
                    ),
                  ],
                ),

                const SizedBox(height: 24),

                _buildMenuSection(
                  context,
                  'Orders',
                  [
                    _MenuOption(
                      icon: IconlyBold.bag_2,
                      title: 'Order History',
                      subtitle: 'View your past orders',
                      onTap: () => Navigator.pushNamed(context, '/order-history'),
                    ),
                    _MenuOption(
                      icon: IconlyBold.heart,
                      title: 'Wishlist',
                      subtitle: 'Your saved products',
                      onTap: () => Navigator.pushNamed(context, '/wishlist'),
                    ),
                  ],
                ),

                const SizedBox(height: 24),

                _buildMenuSection(
                  context,
                  'Support',
                  [
                    _MenuOption(
                      icon: IconlyBold.chat,
                      title: 'Help & Support',
                      subtitle: 'Get help with your orders',
                      onTap: () => Navigator.pushNamed(context, '/support'),
                    ),
                    _MenuOption(
                      icon: IconlyBold.document,
                      title: 'Terms & Privacy',
                      subtitle: 'Read our policies',
                      onTap: () => Navigator.pushNamed(context, '/terms'),
                    ),
                    _MenuOption(
                      icon: IconlyBold.star,
                      title: 'Rate App',
                      subtitle: 'Help us improve',
                      onTap: () => _rateApp(context),
                    ),
                  ],
                ),

                const SizedBox(height: 24),

                // Sign Out
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.1),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: InkWell(
                    onTap: () => _showSignOutDialog(context, ref),
                    borderRadius: BorderRadius.circular(12),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: AppTheme.errorColor.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Icon(
                              IconlyBold.logout,
                              color: AppTheme.errorColor,
                              size: 20,
                            ),
                          ),
                          const SizedBox(width: 16),
                          const Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Sign Out',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w600,
                                    color: AppTheme.errorColor,
                                  ),
                                ),
                                Text(
                                  'Sign out of your account',
                                  style: TextStyle(
                                    color: AppTheme.textSecondary,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const Icon(
                            IconlyLight.arrow_right_2,
                            color: AppTheme.errorColor,
                            size: 16,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 32),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInitialAvatar(String name) {
    // Get initials from full name
    String initials = 'U';
    if (name.isNotEmpty) {
      final nameParts = name.trim().split(' ');
      if (nameParts.length >= 2) {
        initials = '${nameParts[0][0]}${nameParts[1][0]}'.toUpperCase();
      } else {
        initials = nameParts[0][0].toUpperCase();
      }
    }

    return Container(
      width: 100,
      height: 100,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppTheme.primaryGreen,
            AppTheme.primaryGreen.withValues(alpha: 0.8),
          ],
        ),
      ),
      child: Center(
        child: Text(
          initials,
          style: const TextStyle(
            fontSize: 32,
            fontWeight: FontWeight.bold,
            color: Colors.white,
            letterSpacing: 2,
          ),
        ),
      ),
    );
  }

  Widget _buildMenuSection(BuildContext context, String title, List<_MenuOption> options) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 12),
          child: Text(
            title,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: AppTheme.textPrimary,
            ),
          ),
        ),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.1),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            children: options.asMap().entries.map((entry) {
              final index = entry.key;
              final option = entry.value;
              final isLast = index == options.length - 1;

              return Column(
                children: [
                  InkWell(
                    onTap: option.onTap,
                    borderRadius: BorderRadius.vertical(
                      top: index == 0 ? const Radius.circular(12) : Radius.zero,
                      bottom: isLast ? const Radius.circular(12) : Radius.zero,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: AppTheme.primaryGreen.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Icon(
                              option.icon,
                              color: AppTheme.primaryGreen,
                              size: 20,
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  option.title,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                if (option.subtitle != null)
                                  Text(
                                    option.subtitle!,
                                    style: const TextStyle(
                                      color: AppTheme.textSecondary,
                                      fontSize: 12,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          const Icon(
                            IconlyLight.arrow_right_2,
                            color: AppTheme.textSecondary,
                            size: 16,
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (!isLast)
                    const Divider(
                      height: 1,
                      indent: 60,
                      endIndent: 16,
                    ),
                ],
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  Future<void> _showSignOutDialog(BuildContext context, WidgetRef ref) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Sign Out'),
          content: const Text('Are you sure you want to sign out?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(true),
              style: TextButton.styleFrom(
                foregroundColor: AppTheme.errorColor,
              ),
              child: const Text('Sign Out'),
            ),
          ],
        );
      },
    );

    if (result == true) {
      await ref.read(authNotifierProvider.notifier).signOut();
      // AuthWrapper will automatically handle navigation to login screen
      // No need to manually navigate
    }
  }

  void _rateApp(BuildContext context) {
    // Implement app rating logic
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Thank you for your feedback!'),
        backgroundColor: AppTheme.successColor,
      ),
    );
  }
}

class _MenuOption {
  final IconData icon;
  final String title;
  final String? subtitle;
  final VoidCallback onTap;

  const _MenuOption({
    required this.icon,
    required this.title,
    this.subtitle,
    required this.onTap,
  });
}
