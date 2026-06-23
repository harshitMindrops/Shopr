import 'package:flutter/material.dart';

// ─── Data Model ────────────────────────────────────────────────────────────────

class CartItem {
  final String imageUrl;
  final String productName;
  final String description;
  final double price;
  int quantity;

  CartItem({
    required this.imageUrl,
    required this.productName,
    required this.description,
    required this.price,
    this.quantity = 1,
  });
}

// ─── Cart Screen ───────────────────────────────────────────────────────────────

class CartScreen extends StatefulWidget {
  /// Pass the list of CartItems from the previous (product listing) screen.
  final List<CartItem> cartItems;

  const CartScreen({super.key, required this.cartItems});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  // ── Constants ──────────────────────────────────────────────────────────────
  static const Color kPrimary = Color(0xFF4B35D6); // vivid indigo
  static const Color kBg = Color(0xFFF2F2F8); // soft lavender-grey bg
  static const Color kCard = Colors.white;
  static const Color kPriceBlue = Color(0xFF3A25C9);
  static const Color kFreeGreen = Color(0xFF3A25C9); // same brand blue as design
  static const double kTaxRate = 0.08; // 8 % tax

  final TextEditingController _couponCtrl = TextEditingController();
  late List<CartItem> _items;

  @override
  void initState() {
    super.initState();
    // Work on a mutable copy so the previous screen list isn't mutated.
    _items = List<CartItem>.from(widget.cartItems);
  }

  @override
  void dispose() {
    _couponCtrl.dispose();
    super.dispose();
  }

  // ── Computed totals ────────────────────────────────────────────────────────
  double get _subtotal =>
      _items.fold(0, (sum, item) => sum + item.price * item.quantity);

  double get _tax => _subtotal * kTaxRate;

  double get _total => _subtotal + _tax; // delivery is free

  // ── Quantity helpers ───────────────────────────────────────────────────────
  void _increment(int index) => setState(() => _items[index].quantity++);

  void _decrement(int index) {
    if (_items[index].quantity > 1) {
      setState(() => _items[index].quantity--);
    }
  }

  void _remove(int index) => setState(() => _items.removeAt(index));

  // ── UI ─────────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBg,
      // ── AppBar ─────────────────────────────────────────────────────────────
      appBar: AppBar(
        backgroundColor: kBg,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.menu, color: kPrimary),
          onPressed: () {},
        ),
        title: const Text(
          'Mini Shopping App',
          style: TextStyle(
            color: kPrimary,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.shopping_bag_outlined, color: kPrimary),
            onPressed: () {},
          ),
        ],
      ),

      // ── Body ───────────────────────────────────────────────────────────────
      body: _items.isEmpty ? _buildEmpty() : _buildCart(),

      // ── Bottom Nav ─────────────────────────────────────────────────────────
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: 2,
        selectedItemColor: kPrimary,
        unselectedItemColor: Colors.grey,
        backgroundColor: Colors.white,
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home_outlined), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.search), label: 'Search'),
          BottomNavigationBarItem(
              icon: Icon(Icons.shopping_cart_outlined), label: 'Cart'),
          BottomNavigationBarItem(
              icon: Icon(Icons.person_outline), label: 'Profile'),
        ],
        onTap: (_) {},
      ),
    );
  }

  // ── Empty state ────────────────────────────────────────────────────────────
  Widget _buildEmpty() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.shopping_cart_outlined, size: 80, color: Colors.grey),
          const SizedBox(height: 16),
          const Text('Your cart is empty',
              style: TextStyle(fontSize: 18, color: Colors.grey)),
          const SizedBox(height: 12),
          ElevatedButton(
            style:
                ElevatedButton.styleFrom(backgroundColor: kPrimary),
            onPressed: () => Navigator.pop(context),
            child:
                const Text('Continue Shopping', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  // ── Main cart layout ───────────────────────────────────────────────────────
  Widget _buildCart() {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          const Text('Your Cart',
              style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold)),
          Text(
            '${_items.length} ${_items.length == 1 ? "item" : "items"} ready for checkout',
            style: const TextStyle(color: Colors.grey, fontSize: 14),
          ),
          const SizedBox(height: 16),

          // Product cards
          ..._items.asMap().entries.map((entry) =>
              _buildCartCard(entry.key, entry.value)),

          const SizedBox(height: 20),

          // Coupon section
          _buildCouponRow(),

          const SizedBox(height: 24),

          // Price summary
          _buildPriceSummary(),

          const SizedBox(height: 24),

          // Checkout button
          _buildCheckoutButton(),

          const SizedBox(height: 16),
        ],
      ),
    );
  }

  // ── Single product card ────────────────────────────────────────────────────
  Widget _buildCartCard(int index, CartItem item) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: kCard,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 8,
              offset: const Offset(0, 2)),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Row(
          children: [
            // Product image
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.network(
                item.imageUrl,
                width: 90,
                height: 90,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(
                  width: 90,
                  height: 90,
                  color: Colors.grey[200],
                  child:
                      const Icon(Icons.image_not_supported, color: Colors.grey),
                ),
              ),
            ),
            const SizedBox(width: 12),

            // Details
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(item.productName,
                            style: const TextStyle(
                                fontSize: 15, fontWeight: FontWeight.w600)),
                      ),
                      // Delete icon
                      GestureDetector(
                        onTap: () => _remove(index),
                        child: const Icon(Icons.delete_outline,
                            color: Colors.grey, size: 20),
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(item.description,
                      style:
                          const TextStyle(color: Colors.grey, fontSize: 12)),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // Price
                      Text(
                        '\$${item.price.toStringAsFixed(2)}',
                        style: const TextStyle(
                            color: kPriceBlue,
                            fontSize: 20,
                            fontWeight: FontWeight.bold),
                      ),
                      // Quantity stepper
                      _buildStepper(index, item.quantity),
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

  // ── Quantity stepper ───────────────────────────────────────────────────────
  Widget _buildStepper(int index, int qty) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFF0EEFC),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          _stepBtn(Icons.remove, () => _decrement(index)),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Text('$qty',
                style: const TextStyle(
                    fontSize: 15, fontWeight: FontWeight.w600)),
          ),
          _stepBtn(Icons.add, () => _increment(index)),
        ],
      ),
    );
  }

  Widget _stepBtn(IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(6),
        child: Icon(icon, size: 18, color: Colors.black87),
      ),
    );
  }

  // ── Coupon row ─────────────────────────────────────────────────────────────
  Widget _buildCouponRow() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('HAVE A COUPON?',
            style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                letterSpacing: 1,
                color: Colors.black87)),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _couponCtrl,
                decoration: InputDecoration(
                  hintText: 'Enter code',
                  hintStyle: const TextStyle(color: Colors.grey),
                  contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16, vertical: 14),
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 0),
            Container(
              height: 50,
              decoration: const BoxDecoration(
                color: kPrimary,
                borderRadius: BorderRadius.only(
                  topRight: Radius.circular(12),
                  bottomRight: Radius.circular(12),
                ),
              ),
              child: TextButton(
                onPressed: () {
                  // TODO: validate coupon
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                        content: Text(
                            'Coupon "${_couponCtrl.text}" applied!')),
                  );
                },
                child: const Text('APPLY',
                    style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1)),
              ),
            ),
          ],
        ),
      ],
    );
  }

  // ── Price summary ──────────────────────────────────────────────────────────
  Widget _buildPriceSummary() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: kCard,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          _summaryRow('Subtotal', '\$${_subtotal.toStringAsFixed(2)}',
              valueColor: Colors.black87),
          const SizedBox(height: 8),
          _summaryRow('Delivery', 'Free', valueColor: kFreeGreen),
          const SizedBox(height: 8),
          _summaryRow('Tax', '\$${_tax.toStringAsFixed(2)}',
              valueColor: Colors.black87),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 10),
            child: Divider(height: 1),
          ),
          _summaryRow('Total', '\$${_total.toStringAsFixed(2)}',
              labelStyle: const TextStyle(
                  fontSize: 16, fontWeight: FontWeight.bold),
              valueStyle: const TextStyle(
                  fontSize: 18, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _summaryRow(
    String label,
    String value, {
    Color valueColor = Colors.black87,
    TextStyle? labelStyle,
    TextStyle? valueStyle,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label,
            style: labelStyle ??
                const TextStyle(fontSize: 14, color: Colors.black87)),
        Text(value,
            style: valueStyle ??
                TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: valueColor)),
      ],
    );
  }

  // ── Checkout button ────────────────────────────────────────────────────────
  Widget _buildCheckoutButton() {
    return SizedBox(
      width: double.infinity,
      height: 54,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: kPrimary,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          elevation: 0,
        ),
        onPressed: () {
          // TODO: navigate to checkout / payment
        },
        child: const Text(
          'CHECKOUT NOW',
          style: TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.2),
        ),
      ),
    );
  }
}
