import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shopr/core/utils/provider/cart_provider.dart';
import 'package:shopr/core/utils/provider/products_provider.dart';
import 'package:shopr/core/utils/widgets/product_widget.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  int _selectedCategory = 0;
  final List<String> _categories = ['Trending', 'Makeup', 'Fashion', 'Home', 'Beauty'];

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Column(
          children: [
            _buildHeader(),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.only(bottom: 90),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildSearchBar(),
                    _buildCategories(),
                    _buildTrendingSection(),
                  ],
                ),
              ),
            ),
          ],
        ),
        Positioned(
          bottom: 20, // Relative to safe area body now
          right: 20,
          child: FloatingActionButton(
            onPressed: () {
              context.go('/dashboard/cart');
            },
            backgroundColor: const Color(0xFF5050D8),
            child: const Icon(Icons.shopping_cart_outlined, color: Colors.white),
          ),
        ),
      ],
    );
  }

  Widget _buildHeader() {
    final cart = ref.watch(cartProvider);
    final totalItems = cart.values.fold(0, (sum, item) => sum + item.quantity);

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
      child: Row(
        children: [

          const Image(image: AssetImage('assets/images/logo.png'), height: 30, width: 30),
          const SizedBox(width: 4),
          const Text(
            'Shopr',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: Color(0xFF5050D8)),
          ),
          const Spacer(),
          _buildIconButton(
            Icons.shopping_bag_outlined,
            badgeCount: totalItems,
            onPressed: () => context.go('/dashboard/cart'),
          ),
        ],
      ),
    );
  }

  Widget _buildIconButton(IconData icon, {bool hasBadge = false, int badgeCount = 0, required VoidCallback onPressed}) {
    return Stack(
      children: [
        IconButton(
          icon: Icon(icon, size: 26, color: const Color(0xFF333355)),
          onPressed: onPressed,
        ),
        if (hasBadge || badgeCount > 0)
          Positioned(
            right: 6,
            top: 6,
            child: Container(
              padding: EdgeInsets.all(badgeCount > 0 ? 4 : 4),
              constraints: const BoxConstraints(minWidth: 8, minHeight: 8),
              decoration: const BoxDecoration(color: Colors.red, shape: BoxShape.circle),
              child: badgeCount > 0
                  ? Text(
                      '$badgeCount',
                      style: const TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.bold),
                      textAlign: TextAlign.center,
                    )
                  : null,
            ),
          ),
      ],
    );
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
      child: GestureDetector(
        onTap: () {
          context.go('/dashboard/search'); 
        },
        child: Container(
          height: 50,
          width: double.infinity, 
          decoration: BoxDecoration(
            color: Colors.white, 
            borderRadius: BorderRadius.circular(14),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.03),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: const Row(
            children: [
              SizedBox(width: 14),
              Icon(Icons.search, color: Color(0xFF9090B0)),
              SizedBox(width: 10),
              Text(
                'Search products...', 
                style: TextStyle(color: Color(0xFFAAAAAA), fontSize: 15),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCategories() {
    return SizedBox(
      height: 40,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.only(left: 20),
        itemCount: _categories.length,
        itemBuilder: (context, i) {
          final selected = i == _selectedCategory;
          return GestureDetector(
            onTap: () => setState(() => _selectedCategory = i),
            child: Container(
              margin: const EdgeInsets.only(right: 10),
              padding: const EdgeInsets.symmetric(horizontal: 18),
              decoration: BoxDecoration(
                color: selected ? const Color(0xFF5050D8) : Colors.white,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Center(
                child: Text(
                  _categories[i],
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: selected ? Colors.white : const Color(0xFF555570),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildTrendingSection() {
    final productsAsync = ref.watch(productsProvider);

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Trending Now',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: Color(0xFF0D0D1A)),
              ),
              GestureDetector(
                onTap: () {},
                child: const Text(
                  'View All',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Color(0xFF5050D8)),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          productsAsync.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (error, _) => Center(child: Text(error.toString())),
            data: (products) => GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: products.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 14,
                mainAxisSpacing: 14,
                childAspectRatio: 0.75,
              ),
              itemBuilder: (context, index) => ProductCard(product: products[index]),
            ),
          ),
        ],
      ),
    );
  }
}