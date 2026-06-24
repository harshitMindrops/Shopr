import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shopr/core/utils/models/product_model.dart';
import 'package:shopr/core/utils/provider/products_provider.dart';
import 'package:shopr/core/utils/widgets/product_widget.dart';

class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  static const Color kPrimary = Color(0xFF4B35D6);
  static const Color kBg = Color(0xFFF2F2F8);

  final TextEditingController _searchCtrl = TextEditingController();

  String _query = '';

  final List<String> _trendingTags = [
    'Noise Cancelling',
    'Hi-Fi Speakers',
    'Studio Monitors',
    'Vinyl Players',
  ];

  final List<String> _recentSearches = [
    'Sony WH-1000XM5',
    'Bose QuietComfort',
  ];

  @override
  void initState() {
    super.initState();
    _searchCtrl.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    _searchCtrl.removeListener(_onSearchChanged);
    _searchCtrl.dispose();
    super.dispose();
  }

  void _onSearchChanged() {
    setState(() {
      _query = _searchCtrl.text.trim();
    });
  }

  @override
  Widget build(BuildContext context) {
    final productsAsync = ref.watch(productsProvider);
    final isSearching = _query.isNotEmpty;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        context.go('/dashboard/home');
      },
      child: Scaffold(
        backgroundColor: kBg,
        appBar: AppBar(
          backgroundColor: kBg,
          elevation: 0,
          scrolledUnderElevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_new_rounded, color: kPrimary, size: 20),
            onPressed: () => context.go('/dashboard/home'),
          ),
          title: const Text(
            'Search',
            style: TextStyle(color: kPrimary, fontWeight: FontWeight.bold, fontSize: 18),
          ),
          centerTitle: true,
          actions: [
            IconButton(
              icon: const Icon(Icons.shopping_bag_outlined, color: Colors.black87, size: 22),
              onPressed: () => context.go('/cart'),
            ),
          ],
        ),
        body: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                children: [
                  Expanded(
                    child: Container(
                      height: 46,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xFFE2E2E8)),
                      ),
                      child: TextField(
                        controller: _searchCtrl,
                        autofocus: true,
                        decoration: InputDecoration(
                          hintText: 'Search headphones...',
                          hintStyle: const TextStyle(color: Colors.grey, fontSize: 14),
                          prefixIcon: const Icon(Icons.search, color: Colors.grey, size: 20),
                          suffixIcon: _searchCtrl.text.isNotEmpty
                              ? IconButton(
                                  icon: const Icon(Icons.clear_rounded, color: Colors.grey, size: 18),
                                  onPressed: () => _searchCtrl.clear(),
                                )
                              : null,
                          border: InputBorder.none,
                          contentPadding: const EdgeInsets.symmetric(vertical: 11),
                        ),
                      ),
                    ),
                  ),
                  // Filter button removed (as requested)
                  const SizedBox(width: 46, height: 46),
                ],
              ),
            ),
            Expanded(
              child: isSearching
                  ? _buildSearchResults(productsAsync)
                  : _buildDefaultSuggestions(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchResults(AsyncValue<List<Product>> productsAsync) {
    final queryLower = _query.toLowerCase();

    return productsAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text(e.toString())),
      data: (products) {
        final filtered = products
            .where((p) =>
                p.title.toLowerCase().contains(queryLower) ||
                p.description.toLowerCase().contains(queryLower))
            .toList();

        if (filtered.isEmpty) {
          return const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.search_off_rounded, size: 48, color: Colors.grey),
                SizedBox(height: 8),
                Text('No products match your search.', style: TextStyle(color: Colors.grey)),
              ],
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          itemCount: filtered.length,
          itemBuilder: (context, index) {
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: ProductCard(product: filtered[index]),
            );
          },
        );
      },
    );
  }

  Widget _buildDefaultSuggestions() {
    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      children: [
        const Text(
          'Trending Now',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black87),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: _trendingTags.map((tag) {
            return GestureDetector(
              onTap: () => _searchCtrl.text = tag,
              child: _TrendingChip(label: tag),
            );
          }).toList(),
        ),
        const SizedBox(height: 24),
        if (_recentSearches.isNotEmpty) ...[
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Recent Searches',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black87),
              ),
              GestureDetector(
                onTap: () {
                  // Keep UI simple: clear text only by setting query.
                  // If you want real persistence later, implement it.
                  _searchCtrl.clear();
                },
                child: const Text(
                  'Clear all',
                  style: TextStyle(fontSize: 13, color: kPrimary, fontWeight: FontWeight.w500),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ..._recentSearches.map(
            (query) => ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.history_rounded, color: Colors.grey, size: 22),
              title: Text(query, style: const TextStyle(fontSize: 14, color: Colors.black87)),
              onTap: () => _searchCtrl.text = query,
            ),
          ),
        ],
      ],
    );
  }
}

class _TrendingChip extends StatelessWidget {
  final String label;
  const _TrendingChip({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE2E2E8)),
      ),
      child: Text(label, style: const TextStyle(fontSize: 13, color: Colors.black87)),
    );
  }
}

