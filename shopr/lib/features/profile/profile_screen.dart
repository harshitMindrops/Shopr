import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shopr/core/utils/provider/auth_provider.dart';
import 'package:shopr/core/utils/provider/state_provider.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedTab = ref.watch(selectedTabProvider);
    final darkMode = ref.watch(darkModeProvider);
    final user = ref.watch(currentUserProvider).value;

    final displayName = user?.displayName ?? 'Your Name';
    final email = user?.email ?? 'your.email@example.com';

    return Scaffold(
      
      backgroundColor: const Color(0xFFF2F2FA),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF2F2FA),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.menu, color: Color(0xFF333355)),
          onPressed: () {},
        ),
        title: const Text(
          'Shopr',
          style: TextStyle(
            color: Color(0xFF5050D8),
            fontWeight: FontWeight.w800,
            fontSize: 16,
            height: 1.2,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.shopping_bag_outlined, color: Color(0xFF333355)),
            onPressed: () {},
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 20),
        child: Column(
          children: [
            const SizedBox(height: 16),
            _buildAvatar(),
            const SizedBox(height: 12),
            Text(
              displayName,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: Color(0xFF0D0D1A),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              email,
              style: const TextStyle(fontSize: 13, color: Color(0xFF9090B0)),
            ),
            const SizedBox(height: 24),

            // Section 1
            _buildCard([
              _menuItem(Icons.person_outline, 'Edit Profile', const Color(0xFFEEEEFF), const Color(0xFF5050D8)),
              _divider(),
              _menuItem(Icons.receipt_long_outlined, 'Order History', const Color(0xFFEEEEFF), const Color(0xFF5050D8)),
              _divider(),
              _menuItem(Icons.location_on_outlined, 'Saved Addresses', const Color(0xFFEEEEFF), const Color(0xFF5050D8)),
            ]),
            const SizedBox(height: 14),

            // Section 2
            _buildCard([
              _menuItem(Icons.favorite_border, 'Wishlist', const Color(0xFFEEEEFF), const Color(0xFF5050D8)),
              _divider(),
              _menuItem(Icons.payment_outlined, 'Payments', const Color(0xFFEEEEFF), const Color(0xFF5050D8)),
            ]),
            const SizedBox(height: 14),

            // Section 3
            _buildCard([
              _toggleItem(ref, darkMode),
              _divider(),
              _menuItem(Icons.settings_outlined, 'Settings', const Color(0xFFF0F0F0), const Color(0xFF777799)),
              _divider(),
              _menuItem(Icons.help_outline, 'Help & Support', const Color(0xFFF0F0F0), const Color(0xFF777799)),
            ]),
            const SizedBox(height: 20),

            // Logout
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: GestureDetector(
                onTap: () async {
                  await FirebaseAuth.instance.signOut();

                  await ref.read(authRepositoryProvider).logout();
                  if (context.mounted) {
                    context.go('/login');
                  }
                },
                child: Container(
                  width: double.infinity,
                  height: 54,
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFEAEA),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.logout,
                        color: Color(0xFFDD4444),
                        size: 20,
                      ),
                      SizedBox(width: 10),
                      Text(
                        'Logout',
                        style: TextStyle(
                          color: Color(0xFFDD4444),
                          fontWeight: FontWeight.w700,
                          fontSize: 15,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'v2.4.0 (Build 829)',
              style: TextStyle(fontSize: 12, color: Color(0xFFAAAAAA)),
            ),
          ],
        ),
      ),
      bottomNavigationBar: _buildBottomNav(context, ref, selectedTab),
    );
  }

  Widget _buildAvatar() {
    return Stack(
      children: [
        Container(
          width: 90,
          height: 90,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: const Color(0xFF5050D8), width: 3),
            color: const Color(0xFFDDDDEE),
          ),
          child: const ClipOval(
            child: Icon(Icons.person, size: 60, color: Color(0xFF9090B0)),
          ),
        ),
        Positioned(
          right: 0,
          bottom: 0,
          child: Container(
            width: 28,
            height: 28,
            decoration: const BoxDecoration(
              color: Color(0xFF5050D8),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.edit, color: Colors.white, size: 14),
          ),
        ),
      ],
    );
  }

  Widget _buildCard(List<Widget> children) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(children: children),
    );
  }

  Widget _menuItem(IconData icon, String label, Color iconBg, Color iconColor) {
    return GestureDetector(
      onTap: () {},
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(color: iconBg, borderRadius: BorderRadius.circular(10)),
              child: Icon(icon, color: iconColor, size: 20),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                label,
                style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500, color: Color(0xFF1A1A2E)),
              ),
            ),
            const Icon(Icons.chevron_right, color: Color(0xFFCCCCDD), size: 20),
          ],
        ),
      ),
    );
  }

  Widget _toggleItem(WidgetRef ref, bool darkMode) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(color: const Color(0xFFF0F0F0), borderRadius: BorderRadius.circular(10)),
            child: const Icon(Icons.wb_sunny_outlined, color: Color(0xFF777799), size: 20),
          ),
          const SizedBox(width: 14),
          const Expanded(
            child: Text(
              'Dark Mode',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w500, color: Color(0xFF1A1A2E)),
            ),
          ),
          Switch(
            value: darkMode,
            onChanged: (v) => ref.read(darkModeProvider.notifier).state = v,
            activeColor: const Color(0xFF5050D8),
          ),
        ],
      ),
    );
  }

  Widget _divider() {
    return const Divider(height: 1, indent: 70, endIndent: 16, color: Color(0xFFF0F0F5));
  }

  Widget _buildBottomNav(BuildContext context, WidgetRef ref, int selectedTab) {
    final items = [
      {'icon': Icons.home_outlined, 'label': 'Home', 'route': '/dashboard'},
      {'icon': Icons.search, 'label': 'Search'},
      {'icon': Icons.shopping_cart_outlined, 'label': 'Cart'},
      {'icon': Icons.person_outline, 'label': 'Profile'},
    ];

    return Container(
      height: 70,
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Color(0xFFEEEEF5))),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: List.generate(items.length, (i) {
          final selected = selectedTab == i;
          return GestureDetector(
            onTap: () {
              ref.read(selectedTabProvider.notifier).state = i;
              final route = items[i]['route'] as String?;
              if (route != null) {
                context.go(route);
              }
            },
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  items[i]['icon'] as IconData,
                  color: selected ? const Color(0xFF5050D8) : const Color(0xFF9090B0),
                  size: 24,
                ),
                const SizedBox(height: 4),
                Text(
                  items[i]['label'] as String,
                  style: TextStyle(
                    fontSize: 11,
                    color: selected ? const Color(0xFF5050D8) : const Color(0xFF9090B0),
                    fontWeight: selected ? FontWeight.w600 : FontWeight.normal,
                  ),
                ),
                if (selected)
                  Container(
                    margin: const EdgeInsets.only(top: 2),
                    width: 4,
                    height: 4,
                    decoration: const BoxDecoration(color: Color(0xFF5050D8), shape: BoxShape.circle),
                  ),
              ],
            ),
          );
        }),
      ),
    );
  }
}