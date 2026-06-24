import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class OrderSuccessScreen extends StatelessWidget {
  final String orderId;
  final String estimatedDelivery;

  const OrderSuccessScreen({
    super.key,
    this.orderId = '#MS-123456',
    this.estimatedDelivery = 'Oct 24, 2023',
  });

  static const _primary = Color(0xFF4B35D6);
  static const _bg = Color(0xFFF2F2F8);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      appBar: AppBar(
        backgroundColor: _bg,
        elevation: 0,
        iconTheme: const IconThemeData(color: _primary),
        title: const Text(
          'Shopr',
          style: TextStyle(color: _primary, fontWeight: FontWeight.bold, fontSize: 22),
        ),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          children: [
            const SizedBox(height: 16),

            Stack(
              alignment: Alignment.bottomRight,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(24),
                  child: Image.asset(
                    'assets/images/placed.png', 
                    height: 260,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      height: 260,
                      decoration: BoxDecoration(
                        color: const Color(0xFF2B3A5C),
                        borderRadius: BorderRadius.circular(24),
                      ),
                      child: const Icon(Icons.inventory_2_outlined,
                          size: 80, color: Colors.white54),
                    ),
                  ),
                ),
                Container(
                  margin: const EdgeInsets.all(12),
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    color: _primary,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Icon(Icons.check, color: Colors.white, size: 32),
                ),
              ],
            ),

            const SizedBox(height: 28),

            // Title & subtitle
            const Text(
              'Order Placed Successfully!',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            const Text(
              'Your items are on their way to being processed.',
              style: TextStyle(color: Colors.grey, fontSize: 14),
              textAlign: TextAlign.center,
            ),

            const SizedBox(height: 24),

            // Order info card
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: [
                  _infoRow(
                    label: 'ORDER ID',
                    value: orderId,
                    valueColor: _primary,
                    icon: null,
                  ),
                  const Divider(height: 24),
                  _infoRow(
                    label: 'EST. DELIVERY',
                    value: estimatedDelivery,
                    valueColor: Colors.black87,
                    icon: Icons.local_shipping_outlined,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 32),

            // Track Order button
            SizedBox(
              width: double.infinity,
              height: 54,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: _primary,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14)),
                  elevation: 0,
                ),
                onPressed: () {
                  context.go('/dashboard/home');
                },
                icon: const SizedBox.shrink(),
                label: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text('CONTINUE SHOPPING',
                        style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1.2)),
                    SizedBox(width: 8),
                    Icon(Icons.arrow_forward, color: Colors.white, size: 18),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 12),

            // Track Order button inside OrderSuccessScreen
            SizedBox(
              width: double.infinity,
              height: 54,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: _primary,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  elevation: 0,
                ),
                onPressed: () {
                  
                  context.go('/track-order', extra: {
                    'orderId': orderId,
                    'deliveryTime': 'Delivered by 4 PM',
                    'statusMessage': 'is currently in transit to the distribution center.',
                  });
                },
                icon: const SizedBox.shrink(),
                label: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text('TRACK ORDER',
                        style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1.2)),
                    SizedBox(width: 8),
                    Icon(Icons.arrow_forward, color: Colors.white, size: 18),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _infoRow({
    required String label,
    required String value,
    required Color valueColor,
    required IconData? icon,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            if (icon != null) ...[
              Icon(icon, size: 16, color: Colors.grey),
              const SizedBox(width: 6),
            ],
            Text(label,
                style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: Colors.grey,
                    letterSpacing: 1)),
          ],
        ),
        Text(value,
            style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: valueColor)),
      ],
    );
  }
}