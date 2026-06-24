import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:shopr/core/utils/components/home_screen.dart';
import 'package:shopr/core/utils/components/splash_screen.dart';
import 'package:shopr/core/utils/models/cart_item_model.dart';
import 'package:shopr/core/utils/models/product_model.dart';
import 'package:shopr/features/auth/login_screen.dart';
import 'package:shopr/features/auth/signup_screen.dart';
import 'package:shopr/features/cart/cart_screen.dart';
import 'package:shopr/features/products/dashboard.dart';
import 'package:shopr/features/products/product_details.dart';
import 'package:shopr/features/profile/profile_screen.dart';
import 'package:shopr/features/search/search_screen.dart';
import 'package:shopr/features/tracking/order_placed_screen.dart';
import 'package:shopr/features/tracking/track_order_screen.dart';

final GoRouter router = GoRouter(
  initialLocation: '/',
  routes: <RouteBase>[
    GoRoute(
      path: '/',
      name: 'splash',
      builder: (BuildContext context, GoRouterState state) => const SplashScreen(),
    ),
    
    GoRoute(
      path: '/login',
      name: 'login',
      builder: (BuildContext context, GoRouterState state) => const LoginScreen(),
      routes: <RouteBase>[
        GoRoute(
          path: 'signup', 
          name: 'signup',
          builder: (BuildContext context, GoRouterState state) => const SignupScreen(),
        ),
      ],
    ),
    
    StatefulShellRoute.indexedStack(
      builder: (BuildContext context, GoRouterState state, StatefulNavigationShell navigationShell) {
        
        return Dashboard(navigationShell: navigationShell);
      },
      branches: <StatefulShellBranch>[
        
        StatefulShellBranch(
          routes: <RouteBase>[
            GoRoute(
              path: '/dashboard/home',
              name: 'home',
              builder: (BuildContext context, GoRouterState state) => const HomeScreen(),
            ),
          ],
        ),
        
        StatefulShellBranch(
          routes: <RouteBase>[
            GoRoute(
              path: '/dashboard/search',
              name: 'search',
              builder: (BuildContext context, GoRouterState state) => const SearchScreen(),
            ),
          ],
        ),
        
     
        StatefulShellBranch(
          routes: <RouteBase>[
            GoRoute(
              path: '/dashboard/cart',
              name: 'cart',
              builder: (BuildContext context, GoRouterState state) {
                // Kisi extra parameter ki zarorat nahi hai, state global hai!
                return const CartScreen(); 
              },
            ),
          ],
        ),
        
        StatefulShellBranch(
          routes: <RouteBase>[
            GoRoute(
              path: '/dashboard/profile',
              name: 'profile',
              builder: (BuildContext context, GoRouterState state) => const ProfileScreen(),
            ),
          ],
        ),
      ],
    ),
    GoRoute(
      path: '/product-details',
      name: 'productDetails',
      builder: (BuildContext context, GoRouterState state) {
        // Extra ko Map ke roop me extract kiya
        final extraData = state.extra as Map<String, dynamic>;
        
        final product = extraData['product'] as Product;
        final autoAddToCart = extraData['autoAddToCart'] as bool? ?? false;
        final initialQuantity = extraData['initialQuantity'] as int? ?? 1;

        return ProductDetailScreen(
          product: product,
          autoAddToCart: autoAddToCart,
          initialQuantity: initialQuantity,
        );
      },
    ),
    GoRoute(
      path: '/order-success',
      name: 'orderSuccess',
      builder: (BuildContext context, GoRouterState state) {
        // state.extra se safely variables extract karenge agar kuch pass kiya hai toh
        final extraData = state.extra as Map<String, dynamic>? ?? {};
        
        final orderId = extraData['orderId'] as String? ?? '#MS-123456';
        final estimatedDelivery = extraData['estimatedDelivery'] as String? ?? 'Oct 24, 2026';

        return OrderSuccessScreen(
          orderId: orderId,
          estimatedDelivery: estimatedDelivery,
        );
      },
    ),
    GoRoute(
      path: '/track-order',
      name: 'trackOrder',
      builder: (BuildContext context, GoRouterState state) {
        // Safely parse map extra fields
        final extraData = state.extra as Map<String, dynamic>? ?? {};
        
        return TrackOrderScreen(
          orderId: extraData['orderId'] as String? ?? '#MS-88219',
          deliveryTime: extraData['deliveryTime'] as String? ?? 'Delivered by 4 PM',
          statusMessage: extraData['statusMessage'] as String? ?? 'is currently in transit.',
        );
      },
    ),
  ],
);