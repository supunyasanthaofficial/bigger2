import 'package:flutter/material.dart';

import '../models/product_model.dart';
import '../data/product_data.dart';
import 'product_datails_screen.dart';

class MenuScreen extends StatefulWidget {
  final Function(Product)? onAddToCart;

  const MenuScreen({super.key, this.onAddToCart});

  @override
  _MenuScreenState createState() => _MenuScreenState();
}

class _MenuScreenState extends State<MenuScreen> with TickerProviderStateMixin {
  final TextEditingController _searchController = TextEditingController();
  late Future<List<Product>> _allProductsFuture;
  List<Product> _filteredProducts = [];
  bool _isSearching = false;

  // Separate animation controllers for each banner
  late List<AnimationController> _bannerAnimationControllers;
  late List<Animation<double>> _bannerFadeAnimations;
  late List<Animation<Offset>> _bannerSlideAnimations;

  // Banner images URLs
  final List<Map<String, dynamic>> _banners = [
    {
      'title': "Glow Naturally,\nShine Daily\nwith Our\nSkincare.",
      'buttonText': "Shop Now",
      'backgroundColor': Colors.pink[50]!,
      'textColor': Colors.pink[800]!,
      'buttonColor': Colors.pink,
      'imageUrl': 'https://images.unsplash.com/photo-1556228578-8c89e6adf883?w=500&q=80',
      'category': 'Beauty & Health',
    },
    {
      'title': "Power Up Your\nDay with\nInnovation.",
      'buttonText': "Shop Now",
      'backgroundColor': Colors.blue[50]!,
      'textColor': Colors.blue[800]!,
      'buttonColor': Colors.blue,
      'imageUrl': 'https://images.unsplash.com/photo-1498049794561-7780e7231661?w=500&q=80',
      'category': 'Electronics',
    },
    {
      'title': "Style That\nSpeaks,\nComfort That\nStays",
      'buttonText': "Shop Now",
      'backgroundColor': Colors.purple[50]!,
      'textColor': Colors.purple[800]!,
      'buttonColor': Colors.purple,
      'imageUrl': 'https://images.unsplash.com/photo-1441986300917-64674bd600d8?w=500&q=80',
      'category': 'Fashion',
    },
  ];

  @override
  void initState() {
    super.initState();
    _allProductsFuture = ProductData.getAllProducts();
    _initializeAnimations();
  }

  void _initializeAnimations() {
    _bannerAnimationControllers = [];
    _bannerFadeAnimations = [];
    _bannerSlideAnimations = [];

    for (int i = 0; i < _banners.length; i++) {
      final controller = AnimationController(
        vsync: this,
        duration: Duration(milliseconds: 800 + (i * 300)),
      );

      final fadeAnimation = Tween<double>(
        begin: 0.0,
        end: 1.0,
      ).animate(CurvedAnimation(parent: controller, curve: Curves.easeInOut));

      final slideAnimation = Tween<Offset>(
        begin: const Offset(-0.5, 0.0),
        end: Offset.zero,
      ).animate(CurvedAnimation(parent: controller, curve: Curves.easeOut));

      _bannerAnimationControllers.add(controller);
      _bannerFadeAnimations.add(fadeAnimation);
      _bannerSlideAnimations.add(slideAnimation);

      Future.delayed(Duration(milliseconds: 400 + (i * 200)), () {
        if (mounted) {
          controller.forward();
        }
      });
    }
  }

  void _searchProducts(String query) {
    setState(() {
      _isSearching = query.isNotEmpty;

      if (query.isEmpty) {
        _filteredProducts = [];
      } else {
        // We'll filter when we have the products
        _allProductsFuture.then((allProducts) {
          setState(() {
            _filteredProducts = allProducts.where((product) {
              return product.name.toLowerCase().contains(query.toLowerCase()) ||
                  product.category.toLowerCase().contains(
                    query.toLowerCase(),
                  ) ||
                  product.description.toLowerCase().contains(
                    query.toLowerCase(),
                  );
            }).toList();
          });
        });
      }
    });
  }

  void _clearSearch() {
    setState(() {
      _searchController.clear();
      _isSearching = false;
      _filteredProducts = [];
    });
  }

  void _navigateToCategory(String category) {
    setState(() {
      _searchController.text = category;
      _isSearching = true;
      _allProductsFuture.then((allProducts) {
        setState(() {
          _filteredProducts = allProducts.where((product) {
            return product.category.toLowerCase().contains(
              category.toLowerCase(),
            );
          }).toList();
        });
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Menu'),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
      ),
      body: Column(
        children: [
          // Search Bar
          _buildSearchBar(),
          // Content based on search state
          Expanded(child: _buildContent()),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return Container(
      padding: const EdgeInsets.all(16),
      color: Colors.white,
      child: Row(
        children: [
          Expanded(
            child: Container(
              height: 50,
              decoration: BoxDecoration(
                color: Colors.grey[50],
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey[300]!),
              ),
              child: Row(
                children: [
                  const SizedBox(width: 12),
                  Icon(Icons.search, color: Colors.grey[500]),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: _searchController,
                      decoration: InputDecoration(
                        hintText: 'Search for products, categories...',
                        hintStyle: TextStyle(color: Colors.grey[500]),
                        border: InputBorder.none,
                      ),
                      onChanged: _searchProducts,
                    ),
                  ),
                  if (_isSearching)
                    IconButton(
                      icon: Icon(Icons.clear, color: Colors.grey[500]),
                      onPressed: _clearSearch,
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContent() {
    if (_isSearching) {
      return _buildSearchResults();
    } else {
      return _buildBanners();
    }
  }

  Widget _buildBanners() {
    return SingleChildScrollView(
      child: Column(
        children: _banners.asMap().entries.map((entry) {
          final index = entry.key;
          final banner = entry.value;
          return Padding(
            padding: const EdgeInsets.only(bottom: 16.0),
            child: _buildBanner(
              title: banner['title'],
              buttonText: banner['buttonText'],
              backgroundColor: banner['backgroundColor'],
              textColor: banner['textColor'],
              buttonColor: banner['buttonColor'],
              imageUrl: banner['imageUrl'],
              category: banner['category'],
              index: index,
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildBanner({
    required String title,
    required String buttonText,
    required Color backgroundColor,
    required Color textColor,
    required Color buttonColor,
    required String imageUrl,
    required String category,
    required int index,
  }) {
    return GestureDetector(
      onTap: () => _navigateToCategory(category),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16),
        height: 180,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.3),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Stack(
          children: [
            // Background Image
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Image.network(
                imageUrl,
                width: double.infinity,
                height: double.infinity,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    color: backgroundColor,
                    child: Icon(
                      Icons.shopping_bag,
                      size: 60,
                      color: textColor.withOpacity(0.3),
                    ),
                  );
                },
                loadingBuilder: (context, child, loadingProgress) {
                  if (loadingProgress == null) return child;
                  return Container(
                    color: backgroundColor,
                    child: Center(
                      child: CircularProgressIndicator(
                        valueColor: AlwaysStoppedAnimation<Color>(textColor),
                      ),
                    ),
                  );
                },
              ),
            ),
            // Gradient Overlay
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                gradient: LinearGradient(
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                  colors: [
                    Colors.black.withOpacity(0.6),
                    Colors.black.withOpacity(0.3),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
            // Content
            Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: _buildBannerContent(
                      title: title,
                      buttonText: buttonText,
                      buttonColor: buttonColor,
                      category: category,
                      index: index,
                    ),
                  ),
                  const SizedBox(width: 10),
                  _buildBannerIcon(index),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBannerContent({
    required String title,
    required String buttonText,
    required Color buttonColor,
    required String category,
    required int index,
  }) {
    return AnimatedBuilder(
      animation: _bannerAnimationControllers[index],
      builder: (context, child) {
        return SlideTransition(
          position: _bannerSlideAnimations[index],
          child: FadeTransition(
            opacity: _bannerFadeAnimations[index],
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                // Title Text
                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    height: 1.2,
                    shadows: [
                      Shadow(
                        color: Colors.black,
                        blurRadius: 4,
                        offset: Offset(1, 1),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                // Button with separate animation
                _buildAnimatedButton(
                  buttonText: buttonText,
                  buttonColor: buttonColor,
                  category: category,
                  index: index,
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildAnimatedButton({
    required String buttonText,
    required Color buttonColor,
    required String category,
    required int index,
  }) {
    final buttonDelay = 200;
    final buttonAnimationValue =
        (_bannerAnimationControllers[index].value *
                Duration(milliseconds: 800 + (index * 300) + buttonDelay)
                    .inMilliseconds /
                Duration(milliseconds: 800 + (index * 300)).inMilliseconds)
            .clamp(0.0, 1.0);

    return Transform.translate(
      offset: Offset(-20 + (20 * buttonAnimationValue), 0),
      child: Opacity(
        opacity: buttonAnimationValue,
        child: GestureDetector(
          onTap: () => _navigateToCategory(category),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: buttonColor,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: buttonColor.withOpacity(0.4),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Text(
              buttonText,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 12,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBannerIcon(int index) {
    final iconDelay = 400;
    final iconAnimationValue =
        (_bannerAnimationControllers[index].value *
                Duration(milliseconds: 800 + (index * 300) + iconDelay)
                    .inMilliseconds /
                Duration(milliseconds: 800 + (index * 300)).inMilliseconds)
            .clamp(0.0, 1.0);

    return Transform.scale(
      scale: 0.7 + (0.3 * iconAnimationValue),
      child: Opacity(
        opacity: iconAnimationValue,
        child: Container(
          width: 60,
          height: 60,
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.2),
            shape: BoxShape.circle,
            border: Border.all(
              color: Colors.white.withOpacity(0.5),
              width: 1.5,
            ),
          ),
          child: Icon(
            Icons.shopping_bag_rounded,
            color: Colors.white,
            size: 28,
          ),
        ),
      ),
    );
  }

  Widget _buildSearchResults() {
    return FutureBuilder<List<Product>>(
      future: _allProductsFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError || snapshot.data == null) {
          return _buildNoResults();
        }

        final allProducts = snapshot.data!;
        final filteredProducts = _searchController.text.isEmpty
            ? []
            : allProducts.where((product) {
                final query = _searchController.text.toLowerCase();
                return product.name.toLowerCase().contains(query) ||
                    product.category.toLowerCase().contains(query) ||
                    product.description.toLowerCase().contains(query);
              }).toList();

        if (filteredProducts.isEmpty) {
          return _buildNoResults();
        }

        return GridView.builder(
          padding: const EdgeInsets.all(16),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 0.75,
          ),
          itemCount: filteredProducts.length,
          itemBuilder: (context, index) {
            final product = filteredProducts[index];
            return _buildProductCard(product);
          },
        );
      },
    );
  }

  Widget _buildNoResults() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.search_off, size: 80, color: Colors.grey[400]),
          const SizedBox(height: 20),
          const Text(
            'No products found',
            style: TextStyle(fontSize: 18, color: Colors.grey),
          ),
          const SizedBox(height: 10),
          Text(
            'Try searching with different keywords',
            style: TextStyle(color: Colors.grey[600]),
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: _clearSearch,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color.fromARGB(255, 127, 38, 150),
              padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 12),
            ),
            child: const Text(
              'Clear Search',
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProductCard(Product product) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ProductDetailsScreen(
              product: product,
              onAddToCart: widget.onAddToCart,
            ),
          ),
        );
      },
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.1),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
          border: Border.all(color: Colors.grey[200]!),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                Container(
                  height: 120,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: Colors.grey[100],
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(12),
                      topRight: Radius.circular(12),
                    ),
                  ),
                  child: ClipRRect(
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(12),
                      topRight: Radius.circular(12),
                    ),
                    child: Image.network(
                      product.image,
                      width: double.infinity,
                      height: 120,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return Container(
                          color: Colors.grey[200],
                          child: Icon(
                            Icons.shopping_bag,
                            size: 40,
                            color: Colors.grey[400],
                          ),
                        );
                      },
                      loadingBuilder: (context, child, loadingProgress) {
                        if (loadingProgress == null) return child;
                        return Container(
                          color: Colors.grey[200],
                          child: Center(
                            child: CircularProgressIndicator(
                              value: loadingProgress.expectedTotalBytes != null
                                  ? loadingProgress.cumulativeBytesLoaded /
                                        loadingProgress.expectedTotalBytes!
                                  : null,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
                Positioned(
                  top: 8,
                  left: 8,
                  child: Row(
                    children: [
                      if (product.isHot)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.red,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: const Text(
                            'HOT',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 8,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      if (product.isHot && product.isNew)
                        const SizedBox(width: 4),
                      if (product.isNew)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.green,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: const Text(
                            'NEW',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 8,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.name,
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 12,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    product.category,
                    style: TextStyle(color: Colors.grey[600], fontSize: 10),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          'Rs.${product.discountedPrice.toStringAsFixed(2)}',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.red,
                            fontSize: 14,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          'Rs.${product.originalPrice.toStringAsFixed(2)}',
                          style: TextStyle(
                            decoration: TextDecoration.lineThrough,
                            color: Colors.grey[500],
                            fontSize: 11,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(Icons.star, color: Colors.amber, size: 12),
                      const SizedBox(width: 2),
                      Text(
                        product.rating.toString(),
                        style: TextStyle(color: Colors.grey[600], fontSize: 10),
                      ),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.blue[50],
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          '-${product.discountPercentage.toStringAsFixed(0)}%',
                          style: const TextStyle(
                            color: Colors.blue,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    for (final controller in _bannerAnimationControllers) {
      controller.dispose();
    }
    super.dispose();
  }
}
