import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iconly/iconly.dart';
import '../../config/theme.dart';
import '../../providers/cart_provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/order_providers.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/app_logo.dart';
import '../../models/cart_model.dart';
import '../../models/order_model.dart';
import '../../models/user_model.dart';

class CheckoutScreen extends ConsumerStatefulWidget {
  const CheckoutScreen({super.key});

  @override
  ConsumerState<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends ConsumerState<CheckoutScreen> {
  final _formKey = GlobalKey<FormState>();
  final PageController _pageController = PageController();
  int _currentStep = 0;

  // Selected items from cart (implementing Jumia's "Let User Decide" principle)
  Set<String> _selectedItemIds = <String>{};
  bool _selectAllItems = true;

  // Form controllers
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _addressController = TextEditingController();
  final _cityController = TextEditingController();
  
  String _selectedDeliveryOption = 'standard';
  String _selectedPaymentMethod = 'mobile_money';

  @override
  void initState() {
    super.initState();
    // Initialize with user data
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initializeUserData();
      _initializeSelectedItems();
    });
  }

  void _initializeUserData() {
    final user = ref.read(currentUserProvider);
    if (user != null) {
      _nameController.text = user.fullName;
      _phoneController.text = user.phoneNumber ?? '';
    }
  }

  void _initializeSelectedItems() {
    final cart = ref.read(cartProvider);
    // Initially select all items (can be changed by user)
    _selectedItemIds = cart.items.map((item) => item.product.id).toSet();
  }

  @override
  void dispose() {
    _pageController.dispose();
    _nameController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    _cityController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cart = ref.watch(cartProvider);
    final selectedItems = cart.items.where((item) => _selectedItemIds.contains(item.product.id)).toList();
    final selectedTotal = selectedItems.fold<double>(0, (sum, item) => sum + (item.product.price * item.quantity));

    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: _buildAppBar(),
      body: Column(
        children: [
          // Progress indicator
          _buildProgressIndicator(),
          
          // Main content
          Expanded(
            child: PageView(
              controller: _pageController,
              onPageChanged: (index) {
                setState(() {
                  _currentStep = index;
                });
              },
              children: [
                _buildItemSelectionStep(cart, selectedItems),
                _buildDeliveryStep(),
                _buildPaymentStep(selectedTotal),
                _buildSummaryStep(selectedItems, selectedTotal),
              ],
            ),
          ),

          // Bottom action bar
          _buildBottomActionBar(selectedItems, selectedTotal),
        ],
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 0,
      leading: IconButton(
        icon: const Icon(IconlyLight.arrow_left, color: AppTheme.textPrimary),
        onPressed: () => Navigator.pop(context),
      ),
      title: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const AppLogo(size: 24),
          const SizedBox(width: 8),
          Text(
            'Checkout',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w600,
              color: AppTheme.textPrimary,
            ),
          ),
        ],
      ),
      centerTitle: false,
    );
  }

  Widget _buildProgressIndicator() {
    final steps = ['Items', 'Delivery', 'Payment', 'Summary'];
    
    return Container(
      padding: const EdgeInsets.all(20),
      color: Colors.white,
      child: Row(
        children: List.generate(steps.length, (index) {
          final isActive = index <= _currentStep;
          final isCompleted = index < _currentStep;
          
          return Expanded(
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    children: [
                      Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          color: isActive ? AppTheme.primaryGreen : AppTheme.backgroundColor,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: isActive ? AppTheme.primaryGreen : AppTheme.borderColor,
                            width: 2,
                          ),
                        ),
                        child: isCompleted
                            ? const Icon(Icons.check, color: Colors.white, size: 18)
                            : Center(
                                child: Text(
                                  '${index + 1}',
                                  style: TextStyle(
                                    color: isActive ? Colors.white : AppTheme.textSecondary,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14,
                                  ),
                                ),
                              ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        steps[index],
                        style: TextStyle(
                          color: isActive ? AppTheme.primaryGreen : AppTheme.textSecondary,
                          fontSize: 12,
                          fontWeight: isActive ? FontWeight.w600 : FontWeight.normal,
                        ),
                      ),
                    ],
                  ),
                ),
                if (index < steps.length - 1)
                  Container(
                    height: 2,
                    width: 20,
                    color: isCompleted ? AppTheme.primaryGreen : AppTheme.borderColor,
                  ),
              ],
            ),
          );
        }),
      ),
    );
  }

  // Step 1: Item Selection (Implementing Jumia's "Let User Decide")
  Widget _buildItemSelectionStep(Cart cart, List<CartItem> selectedItems) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header with select all option
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 10,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const AppLogo(size: 20),
                    const SizedBox(width: 8),
                    Text(
                      'Select Items to Purchase',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  'Choose which items you want to checkout with. You have full control!',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppTheme.textSecondary,
                  ),
                ),
                const SizedBox(height: 16),
                
                // Select All Toggle
                InkWell(
                  onTap: () {
                    setState(() {
                      _selectAllItems = !_selectAllItems;
                      if (_selectAllItems) {
                        _selectedItemIds = cart.items.map((item) => item.product.id).toSet();
                      } else {
                        _selectedItemIds.clear();
                      }
                    });
                  },
                  child: Row(
                    children: [
                      Container(
                        width: 24,
                        height: 24,
                        decoration: BoxDecoration(
                          color: _selectAllItems ? AppTheme.primaryGreen : Colors.transparent,
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(
                            color: _selectAllItems ? AppTheme.primaryGreen : AppTheme.borderColor,
                            width: 2,
                          ),
                        ),
                        child: _selectAllItems
                            ? const Icon(Icons.check, color: Colors.white, size: 16)
                            : null,
                      ),
                      const SizedBox(width: 12),
                      Text(
                        'Select All Items (${cart.items.length})',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // Cart Items with individual selection
          ...cart.items.map((item) => _buildSelectableCartItem(item)),

          const SizedBox(height: 20),

          // Selection Summary
          if (selectedItems.isNotEmpty) _buildSelectionSummary(selectedItems),
        ],
      ),
    );
  }

  Widget _buildSelectableCartItem(CartItem item) {
    final isSelected = _selectedItemIds.contains(item.product.id);
    
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isSelected ? AppTheme.primaryGreen : AppTheme.borderColor,
          width: isSelected ? 2 : 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: InkWell(
        onTap: () {
          setState(() {
            if (isSelected) {
              _selectedItemIds.remove(item.product.id);
              _selectAllItems = false;
            } else {
              _selectedItemIds.add(item.product.id);
              _selectAllItems = _selectedItemIds.length == ref.read(cartProvider).items.length;
            }
          });
        },
        child: Row(
          children: [
            // Selection checkbox
            Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                color: isSelected ? AppTheme.primaryGreen : Colors.transparent,
                borderRadius: BorderRadius.circular(6),
                border: Border.all(
                  color: isSelected ? AppTheme.primaryGreen : AppTheme.borderColor,
                  width: 2,
                ),
              ),
              child: isSelected
                  ? const Icon(Icons.check, color: Colors.white, size: 16)
                  : null,
            ),

            const SizedBox(width: 16),

            // Product Image
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Container(
                width: 60,
                height: 60,
                color: AppTheme.backgroundColor,
                child: item.product.imageUrls.isNotEmpty
                    ? Image.network(
                        item.product.imageUrls.first,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return const Icon(IconlyLight.image, color: AppTheme.textSecondary);
                        },
                      )
                    : const Icon(IconlyLight.image, color: AppTheme.textSecondary),
              ),
            ),

            const SizedBox(width: 16),

            // Product Details
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.product.name,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: isSelected ? AppTheme.textPrimary : AppTheme.textSecondary,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Qty: ${item.quantity}',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppTheme.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'GH₵${(item.product.price * item.quantity).toStringAsFixed(2)}',
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: isSelected ? AppTheme.primaryGreen : AppTheme.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSelectionSummary(List<CartItem> selectedItems) {
    final selectedTotal = selectedItems.fold<double>(0, (sum, item) => sum + (item.product.price * item.quantity));
    
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppTheme.primaryGreen.withValues(alpha: 0.1),
            AppTheme.lightGreen.withValues(alpha: 0.1),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.primaryGreen.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: AppTheme.primaryGreen,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Icons.check_circle, color: Colors.white, size: 16),
              ),
              const SizedBox(width: 8),
              Text(
                'Selected for Checkout',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: AppTheme.primaryGreen,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${selectedItems.length} items selected',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppTheme.textPrimary,
                ),
              ),
              Text(
                'GH₵${selectedTotal.toStringAsFixed(2)}',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: AppTheme.primaryGreen,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // Step 2: Delivery Information
  Widget _buildDeliveryStep() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 10,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppTheme.primaryGreen.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(IconlyBold.location, color: AppTheme.primaryGreen, size: 20),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    'Delivery Information',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // Contact Information
            _buildFormSection(
              title: 'Contact Information',
              icon: IconlyBold.profile,
              children: [
                _buildFormField(
                  controller: _nameController,
                  label: 'Full Name',
                  hint: 'Enter your full name',
                  validator: (value) => value?.isEmpty == true ? 'Name is required' : null,
                ),
                const SizedBox(height: 16),
                _buildFormField(
                  controller: _phoneController,
                  label: 'Phone Number',
                  hint: 'Enter your phone number',
                  keyboardType: TextInputType.phone,
                  validator: (value) => value?.isEmpty == true ? 'Phone number is required' : null,
                ),
              ],
            ),

            const SizedBox(height: 20),

            // Delivery Address
            _buildFormSection(
              title: 'Delivery Address',
              icon: IconlyBold.home,
              children: [
                _buildFormField(
                  controller: _addressController,
                  label: 'Street Address',
                  hint: 'Enter your full address',
                  maxLines: 2,
                  validator: (value) => value?.isEmpty == true ? 'Address is required' : null,
                ),
                const SizedBox(height: 16),
                _buildFormField(
                  controller: _cityController,
                  label: 'City',
                  hint: 'Enter your city',
                  validator: (value) => value?.isEmpty == true ? 'City is required' : null,
                ),
              ],
            ),

            const SizedBox(height: 20),

            // Delivery Options
            _buildFormSection(
              title: 'Delivery Options',
              icon: IconlyBold.buy,
              children: [
                _buildDeliveryOption(
                  value: 'standard',
                  title: 'Standard Delivery',
                  subtitle: '3-5 business days • Free',
                  price: 'Free',
                ),
                const SizedBox(height: 12),
                _buildDeliveryOption(
                  value: 'express',
                  title: 'Express Delivery',
                  subtitle: '1-2 business days',
                  price: 'GH₵15.00',
                ),
                const SizedBox(height: 12),
                _buildDeliveryOption(
                  value: 'same_day',
                  title: 'Same Day Delivery',
                  subtitle: 'Within 6 hours (Accra only)',
                  price: 'GH₵25.00',
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFormSection({
    required String title,
    required IconData icon,
    required List<Widget> children,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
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
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: AppTheme.accentOrange.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Icon(icon, color: AppTheme.accentOrange, size: 16),
              ),
              const SizedBox(width: 8),
              Text(
                title,
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: AppTheme.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ...children,
        ],
      ),
    );
  }

  Widget _buildFormField({
    required TextEditingController controller,
    required String label,
    required String hint,
    TextInputType keyboardType = TextInputType.text,
    int maxLines = 1,
    String? Function(String?)? validator,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.w600,
            color: AppTheme.textPrimary,
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          maxLines: maxLines,
          validator: validator,
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: TextStyle(color: AppTheme.textSecondary),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: AppTheme.borderColor),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: AppTheme.borderColor),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: AppTheme.primaryGreen, width: 2),
            ),
            filled: true,
            fillColor: AppTheme.backgroundColor,
          ),
        ),
      ],
    );
  }

  Widget _buildDeliveryOption({
    required String value,
    required String title,
    required String subtitle,
    required String price,
  }) {
    final isSelected = _selectedDeliveryOption == value;
    
    return InkWell(
      onTap: () {
        setState(() {
          _selectedDeliveryOption = value;
        });
      },
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isSelected ? AppTheme.primaryGreen.withValues(alpha: 0.1) : AppTheme.backgroundColor,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isSelected ? AppTheme.primaryGreen : AppTheme.borderColor,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 20,
              height: 20,
              decoration: BoxDecoration(
                color: isSelected ? AppTheme.primaryGreen : Colors.transparent,
                shape: BoxShape.circle,
                border: Border.all(
                  color: isSelected ? AppTheme.primaryGreen : AppTheme.borderColor,
                  width: 2,
                ),
              ),
              child: isSelected
                  ? const Icon(Icons.check, color: Colors.white, size: 12)
                  : null,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: isSelected ? AppTheme.primaryGreen : AppTheme.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppTheme.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            Text(
              price,
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.bold,
                color: isSelected ? AppTheme.primaryGreen : AppTheme.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Step 3: Payment Method
  Widget _buildPaymentStep(double total) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 10,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppTheme.accentOrange.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(IconlyBold.wallet, color: AppTheme.accentOrange, size: 20),
                ),
                const SizedBox(width: 12),
                Text(
                  'Payment Method',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: AppTheme.textPrimary,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // Payment Options
          _buildPaymentOption(
            value: 'mobile_money',
            title: 'Mobile Money',
            subtitle: 'Pay with MTN, Vodafone, or AirtelTigo',
            icon: IconlyBold.call,
          ),
          const SizedBox(height: 12),
          _buildPaymentOption(
            value: 'card',
            title: 'Credit/Debit Card',
            subtitle: 'Visa, Mastercard, and other cards',
            icon: IconlyBold.wallet,
          ),
          const SizedBox(height: 12),
          _buildPaymentOption(
            value: 'cash_on_delivery',
            title: 'Cash on Delivery',
            subtitle: 'Pay when your order arrives',
            icon: IconlyBold.buy,
          ),

          const SizedBox(height: 20),

          // Order Total
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  AppTheme.primaryGreen.withValues(alpha: 0.1),
                  AppTheme.lightGreen.withValues(alpha: 0.1),
                ],
              ),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Subtotal:',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    Text(
                      'GH₵${total.toStringAsFixed(2)}',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Delivery:',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    Text(
                      _getDeliveryPrice(),
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ],
                ),
                const Divider(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Total:',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      'GH₵${(total + _getDeliveryFee()).toStringAsFixed(2)}',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: AppTheme.primaryGreen,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentOption({
    required String value,
    required String title,
    required String subtitle,
    required IconData icon,
  }) {
    final isSelected = _selectedPaymentMethod == value;
    
    return InkWell(
      onTap: () {
        setState(() {
          _selectedPaymentMethod = value;
        });
      },
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? AppTheme.primaryGreen : AppTheme.borderColor,
            width: isSelected ? 2 : 1,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 20,
              height: 20,
              decoration: BoxDecoration(
                color: isSelected ? AppTheme.primaryGreen : Colors.transparent,
                shape: BoxShape.circle,
                border: Border.all(
                  color: isSelected ? AppTheme.primaryGreen : AppTheme.borderColor,
                  width: 2,
                ),
              ),
              child: isSelected
                  ? const Icon(Icons.check, color: Colors.white, size: 12)
                  : null,
            ),
            const SizedBox(width: 16),
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppTheme.backgroundColor,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, color: AppTheme.textPrimary, size: 20),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: isSelected ? AppTheme.primaryGreen : AppTheme.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppTheme.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Step 4: Order Summary
  Widget _buildSummaryStep(List<CartItem> selectedItems, double total) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header with WACCI Logo
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 10,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              children: [
                const AppLogo(size: 40, showText: true),
                const SizedBox(height: 16),
                Text(
                  'Order Summary',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: AppTheme.textPrimary,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Review your order before completing payment',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppTheme.textSecondary,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // Selected Items
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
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
                Text(
                  'Items (${selectedItems.length})',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16),
                ...selectedItems.map((item) => _buildSummaryItem(item)),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // Delivery Information
          _buildSummarySection(
            title: 'Delivery Information',
            icon: IconlyBold.location,
            children: [
              _buildSummaryRow('Name', _nameController.text),
              _buildSummaryRow('Phone', _phoneController.text),
              _buildSummaryRow('Address', _addressController.text),
              _buildSummaryRow('City', _cityController.text),
              _buildSummaryRow('Delivery Option', _getDeliveryOptionName()),
            ],
          ),

          const SizedBox(height: 20),

          // Payment Information
          _buildSummarySection(
            title: 'Payment Method',
            icon: IconlyBold.wallet,
            children: [
              _buildSummaryRow('Method', _getPaymentMethodName()),
            ],
          ),

          const SizedBox(height: 20),

          // Order Total
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  AppTheme.primaryGreen.withValues(alpha: 0.1),
                  AppTheme.lightGreen.withValues(alpha: 0.1),
                ],
              ),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppTheme.primaryGreen.withValues(alpha: 0.3)),
            ),
            child: Column(
              children: [
                _buildSummaryRow('Subtotal', 'GH₵${total.toStringAsFixed(2)}'),
                _buildSummaryRow('Delivery', _getDeliveryPrice()),
                const Divider(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Total Amount',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      'GH₵${(total + _getDeliveryFee()).toStringAsFixed(2)}',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: AppTheme.primaryGreen,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummarySection({
    required String title,
    required IconData icon,
    required List<Widget> children,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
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
              Icon(icon, color: AppTheme.primaryGreen, size: 20),
              const SizedBox(width: 8),
              Text(
                title,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ...children,
        ],
      ),
    );
  }

  Widget _buildSummaryItem(CartItem item) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: Container(
              width: 40,
              height: 40,
              color: AppTheme.backgroundColor,
              child: item.product.imageUrls.isNotEmpty
                  ? Image.network(
                      item.product.imageUrls.first,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return const Icon(IconlyLight.image, color: AppTheme.textSecondary, size: 20);
                      },
                    )
                  : const Icon(IconlyLight.image, color: AppTheme.textSecondary, size: 20),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.product.name,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  'Qty: ${item.quantity}',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppTheme.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          Text(
            'GH₵${(item.product.price * item.quantity).toStringAsFixed(2)}',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: AppTheme.primaryGreen,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: AppTheme.textSecondary,
            ),
          ),
          Text(
            value,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomActionBar(List<CartItem> selectedItems, double total) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: const BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 10,
            offset: Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        child: Row(
          children: [
            // Back button
            if (_currentStep > 0)
              Expanded(
                child: OutlinedButton(
                  onPressed: () {
                    _pageController.previousPage(
                      duration: const Duration(milliseconds: 300),
                      curve: Curves.easeInOut,
                    );
                  },
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    side: BorderSide(color: AppTheme.primaryGreen),
                  ),
                  child: const Text('Back'),
                ),
              ),
            
            if (_currentStep > 0) const SizedBox(width: 16),
            
            // Continue/Complete button
            Expanded(
              flex: _currentStep == 0 ? 1 : 2,
              child: CustomButton(
                text: _getButtonText(),
                onPressed: selectedItems.isEmpty ? null : () => _handleContinue(selectedItems, total),
                width: double.infinity,
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _getButtonText() {
    switch (_currentStep) {
      case 0:
        return 'Continue';
      case 1:
        return 'Continue';
      case 2:
        return 'Review Order';
      case 3:
        return 'Complete Order';
      default:
        return 'Continue';
    }
  }

  Future<void> _handleContinue(List<CartItem> selectedItems, double total) async {
    if (_currentStep < 3) {
      if (_currentStep == 1 && !_formKey.currentState!.validate()) {
        return;
      }
      
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    } else {
      await _completeOrder(selectedItems, total);
    }
  }

  Future<void> _completeOrder(List<CartItem> selectedItems, double total) async {
    print('🛒 [CHECKOUT] Starting order completion...');
    print('🛒 [CHECKOUT] Selected items: ${selectedItems.length}');
    print('🛒 [CHECKOUT] Total amount: \$${total.toStringAsFixed(2)}');
    print('🛒 [CHECKOUT] Delivery option: $_selectedDeliveryOption');
    print('🛒 [CHECKOUT] Payment method: $_selectedPaymentMethod');
    
    try {
      // Create order items
      final orderItems = selectedItems.map((cartItem) => OrderItem(
        productId: cartItem.product.id,
        productName: cartItem.product.name,
        productImage: cartItem.product.imageUrls.isNotEmpty ? cartItem.product.imageUrls.first : '',
        quantity: cartItem.quantity,
        unitPrice: cartItem.product.price,
        unit: cartItem.product.unit,
        totalPrice: cartItem.totalPrice,
      )).toList();

      // Create delivery address
      final deliveryAddress = Address(
        id: DateTime.now().millisecondsSinceEpoch.toString(), // Generate temporary ID
        title: 'Delivery Address',
        street: _addressController.text.trim(),
        city: _cityController.text.trim(),
        region: 'Ghana', // Default region
        country: 'Ghana',
        isDefault: false,
      );

      // Map payment method
      PaymentMethod paymentMethod;
      switch (_selectedPaymentMethod) {
        case 'mobile_money':
          paymentMethod = PaymentMethod.mobileMoney;
          break;
        case 'card':
          paymentMethod = PaymentMethod.creditCard;
          break;
        case 'cash_on_delivery':
          paymentMethod = PaymentMethod.cashOnDelivery;
          break;
        default:
          paymentMethod = PaymentMethod.mobileMoney;
      }

      // Map delivery option
      DeliveryOption deliveryOption;
      switch (_selectedDeliveryOption) {
        case 'standard':
          deliveryOption = DeliveryOption.standard;
          break;
        case 'express':
          deliveryOption = DeliveryOption.express;
          break;
        case 'same_day':
          deliveryOption = DeliveryOption.sameDay;
          break;
        default:
          deliveryOption = DeliveryOption.standard;
      }

      // Create the order using the order service
      final orderService = ref.read(orderServiceProvider);
      final orderId = await orderService.createOrder(
        items: orderItems,
        deliveryAddress: deliveryAddress,
        paymentMethod: paymentMethod,
        deliveryOption: deliveryOption,
        notes: 'Order placed from WACCI mobile app',
      );

      print('✅ [CHECKOUT] Order created successfully with ID: $orderId');

      // Clear the cart after successful order creation
      await ref.read(cartProvider.notifier).clearCart();
      print('✅ [CHECKOUT] Cart cleared successfully');

      // Show success dialog
      if (mounted) {
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: Row(
              children: [
                const AppLogo(size: 24),
                const SizedBox(width: 8),
                const Text('Order Placed!'),
              ],
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppTheme.primaryGreen.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.check_circle,
                    color: AppTheme.primaryGreen,
                    size: 48,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Your order has been placed successfully!',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
                const SizedBox(height: 8),
                Text(
                  'Order ID: $orderId',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppTheme.textSecondary,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Total: GH₵${(total + _getDeliveryFee()).toStringAsFixed(2)}',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: AppTheme.primaryGreen,
                  ),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.of(context).pop(); // Close dialog
                  Navigator.of(context).pop(); // Close checkout screen
                  Navigator.of(context).pop(); // Close cart screen if open
                },
                child: const Text('Continue Shopping'),
              ),
            ],
          ),
        );
      }
    } catch (e) {
      print('❌ [CHECKOUT] Error creating order: $e');
      
      if (mounted) {
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Order Failed'),
            content: Text(
              'Failed to place your order. Please try again.\n\nError: $e',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('OK'),
              ),
            ],
          ),
        );
      }
    }
  }

  String _getDeliveryOptionName() {
    switch (_selectedDeliveryOption) {
      case 'standard':
        return 'Standard Delivery (3-5 days)';
      case 'express':
        return 'Express Delivery (1-2 days)';
      case 'same_day':
        return 'Same Day Delivery';
      default:
        return 'Standard Delivery';
    }
  }

  String _getPaymentMethodName() {
    switch (_selectedPaymentMethod) {
      case 'mobile_money':
        return 'Mobile Money';
      case 'card':
        return 'Credit/Debit Card';
      case 'cash_on_delivery':
        return 'Cash on Delivery';
      default:
        return 'Mobile Money';
    }
  }

  String _getDeliveryPrice() {
    switch (_selectedDeliveryOption) {
      case 'standard':
        return 'Free';
      case 'express':
        return 'GH₵15.00';
      case 'same_day':
        return 'GH₵25.00';
      default:
        return 'Free';
    }
  }

  double _getDeliveryFee() {
    switch (_selectedDeliveryOption) {
      case 'standard':
        return 0.0;
      case 'express':
        return 15.0;
      case 'same_day':
        return 25.0;
      default:
        return 0.0;
    }
  }
}
