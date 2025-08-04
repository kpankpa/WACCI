import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iconly/iconly.dart';
import '../../config/theme.dart';
import '../../widgets/app_logo.dart';
import '../../widgets/wacci_error_screen.dart';

class EnhancedSearchScreen extends ConsumerStatefulWidget {
  const EnhancedSearchScreen({super.key});

  @override
  ConsumerState<EnhancedSearchScreen> createState() => _EnhancedSearchScreenState();
}

class _EnhancedSearchScreenState extends ConsumerState<EnhancedSearchScreen> 
    with SingleTickerProviderStateMixin {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  List<String> _recentSearches = ['Premium Rice', 'Organic Seeds', 'Maize'];
  final List<String> _popularSearches = [
    'Rice Seeds',
    'Maize Grain', 
    'Soya Beans',
    'Groundnuts',
    'Millet',
    'Cassava',
  ];

  String _searchQuery = '';
  bool _isSearching = false;
  String _selectedFilter = 'All';

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );
    
    // Auto-focus search when screen opens
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _searchFocusNode.requestFocus();
      _animationController.forward();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocusNode.dispose();
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            // Enhanced Search Header with Visual Hierarchy
            _buildSearchHeader(),
            
            // Search Content
            Expanded(
              child: FadeTransition(
                opacity: _fadeAnimation,
                child: _searchQuery.isEmpty 
                    ? _buildSearchSuggestions()
                    : _buildSearchResults(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchHeader() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          // Top Row: Back button, Logo, Clear
          Row(
            children: [
              _buildHeaderButton(
                icon: IconlyBold.arrow_left,
                onTap: () => Navigator.pop(context),
              ),
              const SizedBox(width: 12),
              const AppLogo(size: 28),
              const Spacer(),
              if (_searchQuery.isNotEmpty)
                _buildHeaderButton(
                  icon: IconlyBold.delete,
                  onTap: _clearSearch,
                ),
            ],
          ),
          
          const SizedBox(height: 16),
          
          // Enhanced Search Bar
          Container(
            height: 48,
            decoration: BoxDecoration(
              color: AppTheme.backgroundColor,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: _searchFocusNode.hasFocus 
                    ? AppTheme.primaryGreen 
                    : AppTheme.borderColor,
                width: _searchFocusNode.hasFocus ? 2 : 1,
              ),
            ),
            child: TextField(
              controller: _searchController,
              focusNode: _searchFocusNode,
              decoration: InputDecoration(
                hintText: 'Search for seeds, grains & more...',
                hintStyle: TextStyle(
                  color: AppTheme.textSecondary,
                  fontSize: 15,
                ),
                prefixIcon: _isSearching
                    ? Padding(
                        padding: const EdgeInsets.all(12),
                        child: SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation(AppTheme.primaryGreen),
                          ),
                        ),
                      )
                    : Icon(
                        IconlyBold.search,
                        color: AppTheme.primaryGreen,
                        size: 20,
                      ),
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(
                        icon: Icon(
                          IconlyBold.close_square,
                          color: AppTheme.textSecondary,
                          size: 20,
                        ),
                        onPressed: _clearSearch,
                      )
                    : IconButton(
                        icon: Icon(
                          IconlyBold.filter,
                          color: AppTheme.primaryGreen,
                          size: 20,
                        ),
                        onPressed: _showFilters,
                      ),
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
              ),
              onChanged: _onSearchChanged,
              onSubmitted: _onSearchSubmitted,
              textInputAction: TextInputAction.search,
            ),
          ),

          // Filter Pills (when search is active)
          if (_searchQuery.isNotEmpty) ...[
            const SizedBox(height: 12),
            _buildFilterPills(),
          ],
        ],
      ),
    );
  }

  Widget _buildHeaderButton({
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: AppTheme.backgroundColor,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppTheme.borderColor),
        ),
        child: Icon(
          icon,
          color: AppTheme.textPrimary,
          size: 18,
        ),
      ),
    );
  }

  Widget _buildFilterPills() {
    final filters = ['All', 'Seeds', 'Grains', 'Organic', 'Premium'];
    
    return SizedBox(
      height: 32,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: filters.length,
        itemBuilder: (context, index) {
          final filter = filters[index];
          final isSelected = _selectedFilter == filter;
          
          return Padding(
            padding: EdgeInsets.only(right: index < filters.length - 1 ? 8 : 0),
            child: FilterChip(
              label: Text(
                filter,
                style: TextStyle(
                  color: isSelected ? Colors.white : AppTheme.textPrimary,
                  fontSize: 12,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                ),
              ),
              selected: isSelected,
              onSelected: (selected) {
                setState(() {
                  _selectedFilter = filter;
                });
                _performSearch();
              },
              backgroundColor: AppTheme.backgroundColor,
              selectedColor: AppTheme.primaryGreen,
              side: BorderSide(
                color: isSelected ? AppTheme.primaryGreen : AppTheme.borderColor,
              ),
              showCheckmark: false,
              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
              visualDensity: VisualDensity.compact,
            ),
          );
        },
      ),
    );
  }

  Widget _buildSearchSuggestions() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Recent Searches
          if (_recentSearches.isNotEmpty) ...[
            _buildSectionTitle('Recent Searches', IconlyBold.time_circle),
            const SizedBox(height: 12),
            _buildSearchChips(_recentSearches, isRecent: true),
            const SizedBox(height: 24),
          ],

          // Popular Searches
          _buildSectionTitle('Popular Searches', IconlyBold.star),
          const SizedBox(height: 12),
          _buildSearchChips(_popularSearches),
          const SizedBox(height: 24),

          // Categories for Quick Access
          _buildSectionTitle('Shop by Category', IconlyBold.category),
          const SizedBox(height: 12),
          _buildCategoryGrid(),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title, IconData icon) {
    return Row(
      children: [
        Icon(
          icon,
          color: AppTheme.primaryGreen,
          size: 20,
        ),
        const SizedBox(width: 8),
        Text(
          title,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
            color: AppTheme.textPrimary,
          ),
        ),
      ],
    );
  }

  Widget _buildSearchChips(List<String> searches, {bool isRecent = false}) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: searches.map((search) {
        return InkWell(
          onTap: () => _selectSearchSuggestion(search),
          borderRadius: BorderRadius.circular(20),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppTheme.borderColor),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  isRecent ? IconlyBold.time_circle : IconlyBold.search,
                  color: AppTheme.textSecondary,
                  size: 14,
                ),
                const SizedBox(width: 6),
                Text(
                  search,
                  style: TextStyle(
                    color: AppTheme.textPrimary,
                    fontSize: 14,
                  ),
                ),
                if (isRecent) ...[
                  const SizedBox(width: 6),
                  InkWell(
                    onTap: () => _removeRecentSearch(search),
                    child: Icon(
                      Icons.close,
                      color: AppTheme.textSecondary,
                      size: 14,
                    ),
                  ),
                ],
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildCategoryGrid() {
    final categories = [
      {'name': 'Seeds', 'icon': IconlyBold.bookmark, 'color': AppTheme.primaryGreen},
      {'name': 'Grains', 'icon': IconlyBold.category, 'color': AppTheme.accentOrange},
      {'name': 'Organic', 'icon': IconlyBold.star, 'color': Colors.green},
      {'name': 'Premium', 'icon': Icons.star, 'color': Colors.amber},
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 3,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
      ),
      itemCount: categories.length,
      itemBuilder: (context, index) {
        final category = categories[index];
        return InkWell(
          onTap: () => _selectCategory(category['name'] as String),
          borderRadius: BorderRadius.circular(12),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppTheme.borderColor),
            ),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  margin: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: (category['color'] as Color).withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    category['icon'] as IconData,
                    color: category['color'] as Color,
                    size: 20,
                  ),
                ),
                Expanded(
                  child: Text(
                    category['name'] as String,
                    style: TextStyle(
                      color: AppTheme.textPrimary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildSearchResults() {
    // Mock search results - replace with actual search logic
    if (_isSearching) {
      return const Center(child: CircularProgressIndicator());
    }

    // Mock empty results
    if (_searchQuery.isNotEmpty && _searchQuery.length > 2) {
      return const WacciEmptyState(
        icon: IconlyBold.search,
        title: 'No products found',
        message: 'Try adjusting your search or browse our categories',
      );
    }

    return const Center(
      child: Text('Start typing to search...'),
    );
  }

  // Search Methods
  void _onSearchChanged(String value) {
    setState(() {
      _searchQuery = value;
    });
    
    // Debounce search
    if (value.isNotEmpty && value.length > 2) {
      Future.delayed(const Duration(milliseconds: 500), () {
        if (_searchQuery == value) {
          _performSearch();
        }
      });
    }
  }

  void _onSearchSubmitted(String value) {
    if (value.isNotEmpty) {
      _addToRecentSearches(value);
      _performSearch();
    }
  }

  void _performSearch() {
    setState(() {
      _isSearching = true;
    });

    // Simulate search delay
    Future.delayed(const Duration(seconds: 1), () {
      if (mounted) {
        setState(() {
          _isSearching = false;
        });
      }
    });
  }

  void _clearSearch() {
    setState(() {
      _searchQuery = '';
      _searchController.clear();
    });
    _searchFocusNode.requestFocus();
  }

  void _selectSearchSuggestion(String suggestion) {
    setState(() {
      _searchQuery = suggestion;
      _searchController.text = suggestion;
    });
    _addToRecentSearches(suggestion);
    _performSearch();
  }

  void _selectCategory(String category) {
    setState(() {
      _searchQuery = category;
      _searchController.text = category;
      _selectedFilter = category;
    });
    _performSearch();
  }

  void _addToRecentSearches(String search) {
    setState(() {
      _recentSearches.remove(search);
      _recentSearches.insert(0, search);
      if (_recentSearches.length > 5) {
        _recentSearches = _recentSearches.take(5).toList();
      }
    });
  }

  void _removeRecentSearch(String search) {
    setState(() {
      _recentSearches.remove(search);
    });
  }

  void _showFilters() {
    // Show filter bottom sheet
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _buildFilterBottomSheet(),
    );
  }

  Widget _buildFilterBottomSheet() {
    return Container(
      height: MediaQuery.of(context).size.height * 0.6,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        children: [
          // Handle
          Container(
            width: 40,
            height: 4,
            margin: const EdgeInsets.only(top: 12),
            decoration: BoxDecoration(
              color: AppTheme.borderColor,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          
          // Header
          Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Text(
                  'Filters',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Spacer(),
                TextButton(
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  child: const Text('Reset'),
                ),
              ],
            ),
          ),
          
          // Filter content
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Price Range, Category, Brand filters would go here
                  const Text('Advanced filters coming soon...'),
                ],
              ),
            ),
          ),
          
          // Apply Button
          Padding(
            padding: const EdgeInsets.all(20),
            child: SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.pop(context);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primaryGreen,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text(
                  'Apply Filters',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
