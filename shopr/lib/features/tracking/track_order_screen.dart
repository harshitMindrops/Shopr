import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class TrackOrderScreen extends StatelessWidget {
  final String orderId;
  final String deliveryTime;
  final String statusMessage;

  const TrackOrderScreen({
    super.key,
    this.orderId = '#MS-88219',
    this.deliveryTime = 'Delivered by 4 PM',
    this.statusMessage = 'is currently in transit to the distribution center.',
  });

  static const _primary = Color(0xFF4B35D6);
  static const _bg = Color(0xFFF2F2F8);

  static const _steps = [
    _JourneyStep(
      title: 'Order Confirmed',
      subtitle: 'Yesterday, 10:24 AM',
      status: _StepStatus.done,
    ),
    _JourneyStep(
      title: 'Packed & Ready',
      subtitle: 'Yesterday, 02:15 PM',
      status: _StepStatus.done,
    ),
    _JourneyStep(
      title: 'Shipped',
      subtitle: 'Today, 08:30 AM • In Transit',
      status: _StepStatus.active,
      detail: 'Arrived at Logistics Hub, South San Francisco. Departure scheduled for 11:30 AM.',
    ),
    _JourneyStep(
      title: 'Out for Delivery',
      subtitle: 'Expected today, ~2:00 PM',
      status: _StepStatus.pending,
    ),
    _JourneyStep(
      title: 'Delivered',
      subtitle: 'Expected today, ~4:00 PM',
      status: _StepStatus.pending,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      appBar: AppBar(
        backgroundColor: _bg,
        elevation: 0,
        scrolledUnderElevation: 0,
        // Smart Back Button: Agar pichli screen stack me h to pop, nhi to home pr safe landing
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: _primary, size: 20),
          onPressed: () {
            if (context.canPop()) {
              context.pop();
            } else {
              context.go('/dashboard/home');
            }
          },
        ),
        title: const Text(
          'Track Order',
          style: TextStyle(color: _primary, fontWeight: FontWeight.bold, fontSize: 18),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Delivery status card ──────────────────────────────────────
            _card(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'ESTIMATED ARRIVAL',
                          style: TextStyle(
                            fontSize: 11,
                            color: Colors.grey,
                            letterSpacing: 1,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          deliveryTime,
                          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 8),
                        RichText(
                          text: TextSpan(
                            style: const TextStyle(color: Colors.black87, fontSize: 13, height: 1.4),
                            children: [
                              const TextSpan(text: 'Your order '),
                              TextSpan(
                                text: orderId,
                                style: const TextStyle(color: _primary, fontWeight: FontWeight.bold),
                              ),
                              TextSpan(text: ' $statusMessage'),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                    decoration: BoxDecoration(
                      color: _primary,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Text(
                      'Shipped',
                      style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // ── Map placeholder ───────────────────────────────────────────
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Stack(
                children: [
                  Container(
                    height: 220,
                    color: const Color(0xFFD0E8D0),
                    child: const Center(
                      child: Icon(Icons.map_rounded, size: 60, color: Colors.black26),
                    ),
                  ),
                  // Map controls properly aligned inside safe layout
                  Positioned(
                    right: 12,
                    top: 12,
                    child: Column(
                      children: [
                        _mapBtn(Icons.my_location_rounded, () {}),
                        const SizedBox(height: 8),
                        _mapBtn(Icons.add_rounded, () {}),
                      ],
                    ),
                  ),
                  Positioned(
                    bottom: 12,
                    left: 12,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 4),
                        ],
                      ),
                      child: const Row(
                        children: [
                          Icon(Icons.circle, color: Colors.red, size: 8),
                          SizedBox(width: 6),
                          Text(
                            'Live Location',
                            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // ── Delivery agent card ───────────────────────────────────────
            _card(
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      width: 52,
                      height: 52,
                      color: Colors.grey[200],
                      child: const Icon(Icons.person_rounded, size: 32, color: Colors.grey),
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Marcus Chen',
                          style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                        ),
                        SizedBox(height: 4),
                        Row(
                          children: [
                            Icon(Icons.star_rounded, color: Colors.amber, size: 16),
                            SizedBox(width: 4),
                            Text(
                              '4.9 • 2.4k Deliveries',
                              style: TextStyle(color: Colors.grey, fontSize: 12),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  _actionBtn(Icons.phone_outlined, () {}),
                  const SizedBox(width: 8),
                  _actionBtn(Icons.chat_bubble_outline_rounded, () {}),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // ── Order Journey ─────────────────────────────────────────────
            const Text(
              'Order Journey',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, letterSpacing: 0.3),
            ),
            const SizedBox(height: 20),

            ..._steps.asMap().entries.map((e) =>
                _JourneyTile(step: e.value, isLast: e.key == _steps.length - 1)),
          ],
        ),
      ),
    );
  }

  Widget _card({required Widget child}) => Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.02),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: child,
      );

  // Map buttons with callback actions & tap responses
  Widget _mapBtn(IconData icon, VoidCallback onTap) => Container(
        width: 38,
        height: 38,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
          boxShadow: [
            BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 4, offset: const Offset(0, 2)),
          ],
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: onTap,
          child: Icon(icon, size: 20, color: Colors.black87),
        ),
      );

  // Call / Message action buttons
  Widget _actionBtn(IconData icon, VoidCallback onTap) => Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: const Color(0xFFEEECFC),
          borderRadius: BorderRadius.circular(12),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onTap,
          child: Icon(icon, color: _primary, size: 20),
        ),
      );
}

enum _StepStatus { done, active, pending }

class _JourneyStep {
  final String title;
  final String subtitle;
  final _StepStatus status;
  final String? detail;

  const _JourneyStep({
    required this.title,
    required this.subtitle,
    required this.status,
    this.detail,
  });
}

class _JourneyTile extends StatelessWidget {
  final _JourneyStep step;
  final bool isLast;

  const _JourneyTile({required this.step, required this.isLast});

  static const _primary = Color(0xFF4B35D6);

  @override
  Widget build(BuildContext context) {
    final isDone = step.status == _StepStatus.done;
    final isActive = step.status == _StepStatus.active;
    final isPending = step.status == _StepStatus.pending;

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 32,
            child: Column(
              children: [
                Container(
                  width: 26,
                  height: 26,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: isPending ? Colors.grey[300] : _primary,
                    border: isActive ? Border.all(color: _primary.withOpacity(0.3), width: 4) : null,
                  ),
                  child: isDone
                      ? const Icon(Icons.check, color: Colors.white, size: 14)
                      : isActive
                          ? const Center(
                              child: Icon(Icons.circle, color: Colors.white, size: 8))
                          : null,
                ),
                if (!isLast)
                  Expanded(
                    child: Container(
                      width: 2,
                      margin: const EdgeInsets.symmetric(vertical: 4),
                      color: isPending ? Colors.grey[300] : _primary,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    step.title,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: isActive
                          ? _primary
                          : isPending
                              ? Colors.grey
                              : Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    step.subtitle,
                    style: TextStyle(
                        fontSize: 12, color: isPending ? Colors.grey[400] : Colors.grey),
                  ),
                  if (step.detail != null) ...[
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFEEECFC),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        step.detail!,
                        style: const TextStyle(fontSize: 12, color: Colors.black87, height: 1.4),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}