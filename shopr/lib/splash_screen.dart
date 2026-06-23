import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnim;
  late Animation<double> _scaleAnim;
  late Animation<double> _progressAnim;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2800),
    );

    _fadeAnim = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.0, 0.4, curve: Curves.easeIn),
    );

    _scaleAnim = Tween<double>(begin: 0.7, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.4, curve: Curves.easeOutBack),
      ),
    );

    _progressAnim = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.3, 0.95, curve: Curves.easeInOut),
      ),
    );

    _controller.forward();

    Future.delayed(const Duration(seconds: 3), () {
      if (mounted) {
        final User? user = FirebaseAuth.instance.currentUser;

        if (user != null) {
          context.go('/dashboard');
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text("Logged In Successfully")),
          );
        } else {
          context.go('/login');
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text("Please log in to continue")),
          );
        }
        
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFFF0F0FA),
              Color(0xFFE8E8F5),
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Center content
              Expanded(
                child: Center(
                  child: FadeTransition(
                    opacity: _fadeAnim,
                    child: ScaleTransition(
                      scale: _scaleAnim,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // Lock icon
                          Image.asset(
                            'assets/images/logo.png',
                            width: 110,
                            height: 110,
                            fit: BoxFit.cover, // Adjusts how the image fills the bounds
                          ),
                          const SizedBox(height: 28),
                          // Title
                          const Text(
                            'Shopr',
                            style: TextStyle(
                              fontSize: 30,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFF2B2BB5),
                              letterSpacing: -0.5,
                            ),
                          ),
                          const SizedBox(height: 8),
                          // Subtitle
                          const Text(
                            'A Mini Shopping App',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF7A7A9A),
                              letterSpacing: 0.2,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),

              // Bottom section
              Padding(
                padding: const EdgeInsets.only(bottom: 40, left: 32, right: 32),
                child: Column(
                  children: [
                    // Progress bar
                    AnimatedBuilder(
                      animation: _progressAnim,
                      builder: (context, _) {
                        return ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: LinearProgressIndicator(
                            value: _progressAnim.value,
                            minHeight: 3,
                            backgroundColor: const Color(0xFFD0D0E8),
                            valueColor: const AlwaysStoppedAnimation<Color>(
                              Color(0xFF5A5AE8),
                            ),
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 16),
                    // "INITIALIZING STYLE" text
                    const Text(
                      'INITIALIZING APP',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                        color: Color(0xFF9090B0),
                        letterSpacing: 2.5,
                      ),
                    ),
                    const SizedBox(height: 10),
                    // Dots indicator
                    _buildDots(),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLockIcon() {
    return Container(
      width: 110,
      height: 110,
      decoration: BoxDecoration(
        color: const Color(0xFF6060E0),
        borderRadius: BorderRadius.circular(28),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Shackle (top arch of lock)
          Positioned(
            top: 14,
            child: Container(
              width: 44,
              height: 30,
              decoration: BoxDecoration(
                border: Border.all(
                  color: const Color(0xFF8080F0),
                  width: 7,
                ),
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(22),
                  topRight: Radius.circular(22),
                ),
              ),
            ),
          ),
          // Body of lock - checkmark area
          Positioned(
            bottom: 14,
            child: Container(
              width: 70,
              height: 52,
              decoration: BoxDecoration(
                color: const Color(0xFF5050D8),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(
                Icons.check,
                color: Colors.white,
                size: 30,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDots() {
    return AnimatedBuilder(
      animation: _progressAnim,
      builder: (context, _) {
        int activeDot = (_progressAnim.value * 3).floor().clamp(0, 2);
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: List.generate(3, (i) {
            return Container(
              margin: const EdgeInsets.symmetric(horizontal: 3),
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: i <= activeDot
                    ? const Color(0xFF6060E0)
                    : const Color(0xFFCCCCE8),
              ),
            );
          }),
        );
      },
    );
  }
}