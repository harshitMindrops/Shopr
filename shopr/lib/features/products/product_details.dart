import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shopr/core/utils/models/product_model.dart';
import 'package:shopr/core/utils/provider/cart_provider.dart';  

class ProductDetailScreen extends ConsumerStatefulWidget {
  final Product product;

  const ProductDetailScreen({
    super.key,
    required this.product,
  });

  @override
  ConsumerState<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends ConsumerState<ProductDetailScreen> {
  int _selectedColor = 0;
  int _selectedSize = 0;
  int _quantity = 0;
  bool _liked = false;
  bool _specsExpanded = true;
  bool _reviewsExpanded = false;
  int _currentImage = 0;

  final List<Color> _colors = [
    const Color(0xFF1A1A2E),
    const Color(0xFF666680),
    const Color(0xFFAAAAAF),
    const Color(0xFFFFBBBB),
  ];

  final List<String> _sizes = ['41mm', '45mm'];

  final List<Map<String, String>> _specs = [
    {'key': 'Display', 'value': '1.9" Retina OLED'},
    {'key': 'Battery', 'value': 'Up to 36 hours'},
    {'key': 'Water Resistance', 'value': 'WR50 (50 meters)'},
    {'key': 'Sensors', 'value': 'ECG, SpO2, Heart Rate'},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF5050D8)),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          widget.product.title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            color: Color(0xFF5050D8),
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.shopping_bag_outlined, color: Color(0xFF333355)),
            onPressed: () {},
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildImageSection(),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildTitleSection(),
                        const SizedBox(height: 16),
                        _buildDescription(),
                        const SizedBox(height: 20),
                        _buildColorPicker(),
                        const SizedBox(height: 20),
                        _buildSizePicker(),
                        const SizedBox(height: 20),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          _buildBottomBar(),
        ],
      ),
    );
  }

  Widget _buildImageSection() {
    return Container(
      height: 280,
      color: const Color(0xFFF5F5FA),
      child: Stack(
        children: [
          Center(
            child: Image.network(
              widget.product.thumbnail,
              height: 220,
              fit: BoxFit.contain,
            ),
          ),
          // Dots
          Positioned(
            bottom: 16,
            left: 0,
            right: 0,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(3, (i) => Container(
                margin: const EdgeInsets.symmetric(horizontal: 3),
                width: i == _currentImage ? 18 : 6,
                height: 6,
                decoration: BoxDecoration(
                  color: i == _currentImage ? const Color(0xFF5050D8) : const Color(0xFFCCCCDD),
                  borderRadius: BorderRadius.circular(3),
                ),
              )),
            ),
          ),
          // Like
          Positioned(
            bottom: 12,
            right: 16,
            child: GestureDetector(
              onTap: () => setState(() => _liked = !_liked),
              child: Container(
                width: 40,
                height: 40,
                decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                child: Icon(
                  _liked ? Icons.favorite : Icons.favorite_border,
                  color: _liked ? Colors.red : const Color(0xFF9090B0),
                  size: 20,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTitleSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
          Text(
          widget.product.title,
          style: const TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w800,
            color: Color(0xFF0D0D1A),
          ),
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            const Icon(Icons.star, color: Color(0xFFFFBB00), size: 16),
            const SizedBox(width: 4),
            const Text('4.9', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
            const SizedBox(width: 4),
            Text('(1,248 Reviews)', style: TextStyle(color: Colors.grey.shade500, fontSize: 13)),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Text(
              '\$${widget.product.price}',
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: Color(0xFF5050D8),
              ),
            ),
            const SizedBox(width: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: const Color(0xFFFFEEEE),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Text(
                'Save 20%',
                style: TextStyle(color: Color(0xFFEE5555), fontSize: 12, fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildDescription() {
    return Text(
      widget.product.description,
      style: const TextStyle(
        fontSize: 14,
        color: Color(0xFF666680),
        height: 1.6,
      ),
    );
  }

  Widget _buildColorPicker() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Color', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: Color(0xFF0D0D1A))),
        const SizedBox(height: 10),
        Row(
          children: List.generate(_colors.length, (i) {
            final selected = i == _selectedColor;
            return GestureDetector(
              onTap: () => setState(() => _selectedColor = i),
              child: Container(
                margin: const EdgeInsets.only(right: 10),
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: _colors[i],
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: selected ? const Color(0xFF5050D8) : Colors.transparent,
                    width: 2.5,
                  ),
                  boxShadow: selected
                      ? [BoxShadow(color: const Color(0xFF5050D8).withOpacity(0.3), blurRadius: 6)]
                      : [],
                ),
              ),
            );
          }),
        ),
      ],
    );
  }

  Widget _buildSizePicker() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('Case Size', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: Color(0xFF0D0D1A))),
            GestureDetector(
              onTap: () {},
              child: const Text('Size Guide', style: TextStyle(fontSize: 13, color: Color(0xFF5050D8), fontWeight: FontWeight.w600)),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: List.generate(_sizes.length, (i) {
            final selected = i == _selectedSize;
            return GestureDetector(
              onTap: () => setState(() => _selectedSize = i),
              child: Container(
                margin: const EdgeInsets.only(right: 10),
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: selected ? const Color(0xFF5050D8) : const Color(0xFFDDDDEE),
                    width: selected ? 2 : 1,
                  ),
                ),
                child: Text(
                  _sizes[i],
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: selected ? const Color(0xFF5050D8) : const Color(0xFF555570),
                  ),
                ),
              ),
            );
          }),
        ),
      ],
    );
  }

  Widget _buildBottomBar() {
    final quantity = ref.watch(
      cartProvider.select(
        (cart) =>
            cart[widget.product.id]?.quantity ?? 0,
      ),
    );
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Color(0xFFEEEEF5))),
      ),
      child: Row(
        children: [
          Expanded(
            child: quantity == 0
                ? OutlinedButton(
                    onPressed: () {
                      ref
                          .read(cartProvider.notifier)
                          .addToCart(widget.product);
                    },
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        vertical: 14,
                      ),
                      side: const BorderSide(
                        color: Color(0xFF5050D8),
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius:
                            BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text(
                      'ADD TO CART',
                    ),
                  )
                : Container(
                    height: 52,
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: const Color(0xFF5050D8),
                      ),
                      borderRadius:
                          BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: IconButton(
                            onPressed: () {
                              ref
                                  .read(
                                    cartProvider.notifier,
                                  )
                                  .decrement(
                                    widget.product.id,
                                  );
                            },
                            icon: const Icon(
                              Icons.remove,
                            ),
                          ),
                        ),
                        Text(
                          '$quantity',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Expanded(
                          child: IconButton(
                            onPressed: () {
                              ref
                                  .read(
                                    cartProvider.notifier,
                                  )
                                  .increment(
                                    widget.product.id,
                                  );
                            },
                            icon: const Icon(
                              Icons.add,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: ElevatedButton(
              onPressed: () {},
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF5050D8),
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                elevation: 0,
              ),
              child: const Text(
                'BUY NOW',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                  letterSpacing: 0.8,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}