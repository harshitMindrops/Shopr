import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shopr/core/utils/models/cart_item_model.dart';
import 'package:shopr/core/utils/provider/cart_provider.dart';

class CartScreen extends ConsumerStatefulWidget {
  const CartScreen({super.key});

  @override
  ConsumerState<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends ConsumerState<CartScreen> {
  static const Color kPrimary = Color(0xFF4B35D6);
  static const Color kBg = Color(0xFFF2F2F8);
  static const Color kCard = Colors.white;
  static const Color kPriceBlue = Color(0xFF3A25C9);
  static const double kTaxRate = 0.08;

  final TextEditingController _couponCtrl = TextEditingController();

  @override
  void dispose() {
    _couponCtrl.dispose();
    super.dispose();
  }

  // Custom back navigation logic — reusable for both PopScope & leading button
  void _handleBack() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/dashboard/home');
    }
  }

  @override
  Widget build(BuildContext context) {
    final cartMap = ref.watch(cartProvider);
    final items = cartMap.values.toList();

    double subtotal = items.fold(0, (sum, item) => sum + (item.product.price * item.quantity));
    double tax = subtotal * kTaxRate;
    double total = subtotal + tax;

    return PopScope(
      canPop: false, // System default pop disable — custom logic chalega
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        _handleBack();
      },
      child: Scaffold(
        
        backgroundColor: kBg,
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          scrolledUnderElevation: 0,
          leading: IconButton(
            icon: const Icon(
              Icons.arrow_back_ios_new_rounded,
              color: kPrimary,
              size: 20,
            ),
            onPressed: _handleBack,
          ),
          title: const Text(
            'My Cart',
            style: TextStyle(
              color: Colors.black,
              fontWeight: FontWeight.bold,
              fontSize: 18,
            ),
          ),
          centerTitle: true,
        ),
        body: items.isEmpty
            ? _buildEmptyState()
            : ListView(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                children: [
                  const Text('Your Cart',
                      style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold)),
                  Text(
                    '${items.length} ${items.length == 1 ? "item" : "items"} ready for checkout',
                    style: const TextStyle(color: Colors.grey, fontSize: 14),
                  ),
                  const SizedBox(height: 16),
                  ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: items.length,
                    itemBuilder: (context, index) =>
                        _buildCartCard(index, items[index]),
                  ),
                  const SizedBox(height: 20),
                  _buildCouponSection(),
                  const SizedBox(height: 24),
                  _buildPriceSummary(subtotal, tax, total),
                  const SizedBox(height: 24),
                  _buildCheckoutButton(),
                  const SizedBox(height: 24),
                ],
              ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.shopping_cart_outlined, size: 80, color: Colors.grey),
            const SizedBox(height: 16),
            const Text('Your cart is empty',
                style: TextStyle(fontSize: 18, color: Colors.grey)),
            const SizedBox(height: 16),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: kPrimary,
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
              onPressed: () => context.go('/dashboard/home'),
              child: const Text('Continue Shopping',
                  style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCartCard(int index, CartItem item) {
    final product = item.product;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: kCard,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 8,
              offset: const Offset(0, 2)),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.network(
                product.thumbnail,
                width: 85,
                height: 85,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(
                  width: 85,
                  height: 85,
                  color: Colors.grey[200],
                  child: const Icon(Icons.image_not_supported, color: Colors.grey),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          product.title,
                          style: const TextStyle(
                              fontSize: 15, fontWeight: FontWeight.w600),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      GestureDetector(
                        onTap: () =>
                            ref.read(cartProvider.notifier).removeFromCart(product.id),
                        child: const Icon(Icons.delete_outline,
                            color: Colors.grey, size: 20),
                      ),
                    ],
                  ),
                  Text(
                    product.description,
                    style: const TextStyle(color: Colors.grey, fontSize: 12),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '\$${product.price.toStringAsFixed(2)}',
                        style: const TextStyle(
                            color: kPriceBlue,
                            fontSize: 18,
                            fontWeight: FontWeight.bold),
                      ),
                      _buildStepper(product.id, item.quantity),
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

  Widget _buildStepper(int productId, int qty) {
    return Container(
      decoration: BoxDecoration(
          color: const Color(0xFFF0EEFC),
          borderRadius: BorderRadius.circular(20)),
      child: Row(
        children: [
          IconButton(
            constraints: const BoxConstraints(),
            padding: const EdgeInsets.all(6),
            icon: const Icon(Icons.remove, size: 16, color: Colors.black87),
            onPressed: () => ref.read(cartProvider.notifier).decrement(productId),
          ),
          Text('$qty',
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
          IconButton(
            constraints: const BoxConstraints(),
            padding: const EdgeInsets.all(6),
            icon: const Icon(Icons.add, size: 16, color: Colors.black87),
            onPressed: () => ref.read(cartProvider.notifier).increment(productId),
          ),
        ],
      ),
    );
  }

  Widget _buildCouponSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('HAVE A COUPON?',
            style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                letterSpacing: 0.5,
                color: Colors.black54)),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: SizedBox(
                height: 48,
                child: TextField(
                  controller: _couponCtrl,
                  decoration: const InputDecoration(
                    hintText: 'Enter code',
                    hintStyle: TextStyle(color: Colors.grey, fontSize: 14),
                    contentPadding: EdgeInsets.symmetric(horizontal: 16),
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.only(
                          topLeft: Radius.circular(10),
                          bottomLeft: Radius.circular(10)),
                      borderSide: BorderSide(color: Color(0xFFE2E2E8)),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.only(
                          topLeft: Radius.circular(10),
                          bottomLeft: Radius.circular(10)),
                      borderSide: BorderSide(color: Color(0xFFE2E2E8)),
                    ),
                  ),
                ),
              ),
            ),
            SizedBox(
              height: 48,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: kPrimary,
                  elevation: 0,
                  shape: const RoundedRectangleBorder(
                    borderRadius: BorderRadius.only(
                        topRight: Radius.circular(10),
                        bottomRight: Radius.circular(10)),
                  ),
                ),
                onPressed: () {
                  if (_couponCtrl.text.isNotEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                          content:
                              Text('Coupon "${_couponCtrl.text}" is invalid!')),
                    );
                  }
                },
                child: const Text('APPLY',
                    style: TextStyle(
                        color: Colors.white, fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildPriceSummary(double subtotal, double tax, double total) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration:
          BoxDecoration(color: kCard, borderRadius: BorderRadius.circular(16)),
      child: Column(
        children: [
          _summaryRow('Subtotal', '\$${subtotal.toStringAsFixed(2)}'),
          const SizedBox(height: 8),
          _summaryRow('Delivery', 'Free', valueColor: kPrimary),
          const SizedBox(height: 8),
          _summaryRow('Tax', '\$${tax.toStringAsFixed(2)}'),
          const Padding(
              padding: EdgeInsets.symmetric(vertical: 8),
              child: Divider(height: 1, color: Color(0xFFF2F2F8))),
          _summaryRow('Total', '\$${total.toStringAsFixed(2)}',
              labelStyle:
                  const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              valueStyle: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: kPrimary)),
        ],
      ),
    );
  }

  Widget _summaryRow(String label, String value,
      {Color valueColor = Colors.black87,
      TextStyle? labelStyle,
      TextStyle? valueStyle}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label,
            style: labelStyle ??
                const TextStyle(fontSize: 14, color: Colors.black54)),
        Text(value,
            style: valueStyle ??
                TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: valueColor)),
      ],
    );
  }

  Widget _buildCheckoutButton() {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: kPrimary,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          elevation: 0,
        ),
        onPressed: () {
          final String dynamicOrderId =
              '#MS-${100000 + DateTime.now().millisecond}';

          context.push('/order-success', extra: {
            'orderId': dynamicOrderId,
            'estimatedDelivery': '2-3 Days Work',
          });

          ref.read(cartProvider.notifier).clearCart();
        },
        child: const Text(
          'CHECKOUT NOW',
          style: TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.bold,
              letterSpacing: 0.5),
        ),
      ),
    );
  }
}