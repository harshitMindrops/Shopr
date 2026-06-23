import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:shopr/core/utils/models/product_model.dart';
import 'package:shopr/features/auth/login_screen.dart';
import 'package:shopr/features/auth/signup_screen.dart';
import 'package:shopr/features/products/dashboard.dart';
import 'package:shopr/features/products/product_details.dart';
import 'package:shopr/features/profile/profile_screen.dart';
import 'package:shopr/splash_screen.dart';

final GoRouter router = GoRouter(
  initialLocation: '/',
  routes: <GoRoute>[
    GoRoute(
      path: '/',
      name: 'splash',
      builder: (BuildContext context, GoRouterState state) => const SplashScreen(),
    ),
    GoRoute(
      path: '/login',
      name: 'login',
      builder: (BuildContext context, GoRouterState state) => const LoginScreen(),
      routes: <GoRoute>[
        GoRoute(
          path: '/signup',
          name: 'signup',
          builder: (BuildContext context, GoRouterState state) => const SignupScreen(),
        ),
      ],
    ),
    GoRoute(
      path: '/dashboard',
      name: 'dashboard',
      builder: (BuildContext context, GoRouterState state) => const Dashboard(),
      routes: <GoRoute>[
        GoRoute(
          path: '/profile',
          name: 'profile',
          builder: (BuildContext context, GoRouterState state) => const ProfileScreen(),
        ),
        GoRoute(
          path: '/product-details',
          name: 'product-details',
          builder: (context, state) {
            final product = state.extra as Product;
            return ProductDetailScreen(
              product: product,
            );
          },
        ),
      ],
    ),
  ],
);