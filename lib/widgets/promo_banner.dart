import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../config/theme.dart';
import '../config/routes.dart';

class PromoBanner extends StatefulWidget {
  const PromoBanner({super.key});

  @override
  State<PromoBanner> createState() => _PromoBannerState();
}

class _PromoBannerState extends State<PromoBanner> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  final List<PromoItem> _promoItems = [
    PromoItem(
      title: 'Fresh Seeds Collection',
      subtitle: 'Get 20% off on all organic seeds',
      imageUrl: 'https://images.unsplash.com/photo-1605000797499-95a51c5269ae?w=800',
      buttonText: 'Shop Now',
      backgroundColor: AppTheme.primaryGreen,
    ),
    PromoItem(
      title: 'Premium Grains',
      subtitle: 'Quality assured grains for your farm',
      imageUrl: 'https://images.unsplash.com/photo-1441986300917-64674bd600d8?w=800',
      buttonText: 'Explore',
      backgroundColor: AppTheme.lightGreen,
    ),
    PromoItem(
      title: 'Free Delivery',
      subtitle: 'On orders above GH₵100',
      imageUrl: 'https://images.unsplash.com/photo-1560472354-b33ff0c44a43?w=800',
      buttonText: 'Order Now',
      backgroundColor: AppTheme.accentOrange,
    ),
  ];

  @override
  void initState() {
    super.initState();
    // Auto-scroll banners
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _startAutoScroll();
    });
  }

  void _startAutoScroll() {
    Future.delayed(const Duration(seconds: 3), () {
      if (mounted && _pageController.hasClients) {
        int nextPage = (_currentPage + 1) % _promoItems.length;
        _pageController.animateToPage(
          nextPage,
          duration: const Duration(milliseconds: 500),
          curve: Curves.easeInOut,
        );
        _startAutoScroll();
      }
    });
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 180,
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Stack(
        children: [
          // Banner PageView
          PageView.builder(
            controller: _pageController,
            onPageChanged: (index) {
              setState(() {
                _currentPage = index;
              });
            },
            itemCount: _promoItems.length,
            itemBuilder: (context, index) {
              final item = _promoItems[index];
              return _buildBannerItem(item);
            },
          ),

          // Page Indicators
          Positioned(
            bottom: 12,
            left: 0,
            right: 0,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: _promoItems.asMap().entries.map((entry) {
                return Container(
                  width: 8,
                  height: 8,
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: _currentPage == entry.key
                        ? Colors.white
                        : Colors.white.withValues(alpha: 0.9),
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBannerItem(PromoItem item) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            item.backgroundColor,
            item.backgroundColor.withValues(alpha: 0.1),
          ],
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Stack(
          children: [
            // Background Image
            Positioned.fill(
              child: CachedNetworkImage(
                imageUrl: item.imageUrl,
                fit: BoxFit.cover,
                colorBlendMode: BlendMode.multiply,
                color: item.backgroundColor.withValues(alpha: 0.1),
                placeholder: (context, url) => Container(
                  color: item.backgroundColor.withValues(alpha: 0.1),
                ),
                errorWidget: (context, url, error) => Container(
                  color: item.backgroundColor.withValues(alpha: 0.1),
                  child: const Icon(
                    Icons.image,
                    color: Colors.white,
                    size: 48,
                  ),
                ),
              ),
            ),

            // Gradient Overlay
            Positioned.fill(
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Colors.black.withValues(alpha: 0.1),
                      Colors.transparent,
                      Colors.black.withValues(alpha: 0.1),
                    ],
                  ),
                ),
              ),
            ),

            // Content
            Positioned.fill(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      item.title,
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        shadows: [
                          Shadow(
                            offset: const Offset(0, 1),
                            blurRadius: 3,
                            color: Colors.black.withValues(alpha: 0.1),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      item.subtitle,
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        color: Colors.white.withValues(alpha: 0.9),
                        shadows: [
                          Shadow(
                            offset: const Offset(0, 1),
                            blurRadius: 3,
                            color: Colors.black.withValues(alpha: 0.1),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () {
                        // Handle button tap
                        _handleBannerTap(item);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: item.backgroundColor,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 8,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                        elevation: 2,
                      ),
                      child: Text(
                        item.buttonText,
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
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

  void _handleBannerTap(PromoItem item) {
    // Navigate based on banner type
    switch (item.title) {
      case 'Fresh Seeds Collection':
        Navigator.pushNamed(
          context,
          '/category',
          arguments: {'category': 'Seeds'},
        );
        break;
      case 'Premium Grains':
        Navigator.pushNamed(
          context,
          '/category',
          arguments: {'category': 'Grains'},
        );
        break;
      case 'Free Delivery':
        Navigator.pushNamed(context, AppRoutes.cart);
        break;
      default:
        Navigator.pushNamed(context, AppRoutes.search);
    }
  }
}

class PromoItem {
  final String title;
  final String subtitle;
  final String imageUrl;
  final String buttonText;
  final Color backgroundColor;

  PromoItem({
    required this.title,
    required this.subtitle,
    required this.imageUrl,
    required this.buttonText,
    required this.backgroundColor,
  });
}
