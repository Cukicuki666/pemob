import 'dart:math';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../main.dart';

class SplashPage extends StatefulWidget {
  const SplashPage({Key? key}) : super(key: key);

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> with TickerProviderStateMixin {
  late AnimationController _fadeController;
  late AnimationController _scaleController;
  late AnimationController _slideController;
  late AnimationController _floatingController;
  late AnimationController _cleaningController;

  late Animation<double> _fadeAnimation;
  late Animation<double> _scaleAnimation;
  late Animation<Offset> _slideAnimation;
  late Animation<double> _floatingAnimation;
  late Animation<double> _cleaningAnimation;

  @override
  void initState() {
    super.initState();

    _fadeController =
        AnimationController(vsync: this, duration: const Duration(milliseconds: 1500));
    _scaleController =
        AnimationController(vsync: this, duration: const Duration(milliseconds: 2000));
    _slideController =
        AnimationController(vsync: this, duration: const Duration(milliseconds: 1000));
    _floatingController =
        AnimationController(vsync: this, duration: const Duration(seconds: 3));
    _cleaningController =
        AnimationController(vsync: this, duration: const Duration(milliseconds: 3000));

    _fadeAnimation = CurvedAnimation(parent: _fadeController, curve: Curves.easeInOut);
    _scaleAnimation =
        CurvedAnimation(parent: _scaleController, curve: Curves.elasticOut);
    _slideAnimation = Tween<Offset>(begin: const Offset(0, 0.3), end: Offset.zero)
        .animate(CurvedAnimation(parent: _slideController, curve: Curves.easeOutBack));
    _floatingAnimation =
        Tween<double>(begin: -10.0, end: 10.0).animate(CurvedAnimation(parent: _floatingController, curve: Curves.easeInOut));
    _cleaningAnimation =
        CurvedAnimation(parent: _cleaningController, curve: Curves.easeInOut);

    _startAnimations();
  }

  void _startAnimations() async {
    await Future.delayed(const Duration(milliseconds: 500));
    _fadeController.forward();
    await Future.delayed(const Duration(milliseconds: 300));
    _scaleController.forward();
    await Future.delayed(const Duration(milliseconds: 200));
    _slideController.forward();
    _floatingController.repeat(reverse: true);
    _cleaningController.repeat(reverse: true);
  }

  void _navigateToDashboard() {
    HapticFeedback.lightImpact();
    Navigator.of(context).pushReplacement(PageRouteBuilder(
      pageBuilder: (context, animation, secondaryAnimation) =>
          const MainTabView(),
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        const begin = Offset(0.0, 1.0);
        const end = Offset.zero;
        const curve = Curves.easeInOutCubic;
        var tween = Tween(begin: begin, end: end).chain(CurveTween(curve: curve));
        return SlideTransition(
          position: animation.drive(tween),
          child: FadeTransition(opacity: animation, child: child),
        );
      },
      transitionDuration: const Duration(milliseconds: 1000),
    ));
  }

  @override
  void dispose() {
    _fadeController.dispose();
    _scaleController.dispose();
    _slideController.dispose();
    _floatingController.dispose();
    _cleaningController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          /// 🌿 Gradient background
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF00796B), Color(0xFF004D40)],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
          ),

          /// 💧 Floating “blur bubbles”
          Positioned(
            top: 100,
            left: 40,
            child: _blurBubble(150, Colors.white.withOpacity(0.1)),
          ),
          Positioned(
            bottom: 80,
            right: 40,
            child: _blurBubble(200, Colors.greenAccent.withOpacity(0.08)),
          ),
          Positioned(
            bottom: -20,
            left: -30,
            child: _blurBubble(180, Colors.tealAccent.withOpacity(0.1)),
          ),

          /// 🌫️ Frosted glass overlay
          BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
            child: Container(color: Colors.white.withOpacity(0.05)),
          ),

          /// 🌈 Main content with swipe-up gesture
          SafeArea(
            child: GestureDetector(
              onPanUpdate: (details) {
                if (details.delta.dy < -10) _navigateToDashboard();
              },
              child: Column(
                children: [
                  Expanded(
                    flex: 3,
                    child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          _buildAnimatedIcon(),
                          const SizedBox(height: 40),
                          _buildTitleText(),
                        ],
                      ),
                    ),
                  ),
                  Expanded(flex: 1, child: _buildSwipeIndicator()),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// 🌫️ Liquid bubble generator
  Widget _blurBubble(double size, Color color) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color, 
        shape: BoxShape.circle,
      ),
    );
  }

  /// 🧍 Animated floating person (liquid glass container)
  Widget _buildAnimatedIcon() {
    return FadeTransition(
      opacity: _fadeAnimation,
      child: ScaleTransition(
        scale: _scaleAnimation,
        child: AnimatedBuilder(
          animation: Listenable.merge([_floatingAnimation, _cleaningAnimation]),
          builder: (context, child) {
            return Transform.translate(
              offset: Offset(0, _floatingAnimation.value),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(35),
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                    child: Container(
                      width: 140,
                      height: 140,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(35),
                        color: Colors.white.withOpacity(0.15),
                        border: Border.all(color: Colors.white.withOpacity(0.3)),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.white.withOpacity(0.05),
                            blurRadius: 40,
                            spreadRadius: 5,
                          ),
                        ],
                      ),
                      child: CustomPaint(
                        painter: SimpleCleaningPersonPainter(_cleaningAnimation.value),
                      ),
                    ),
                  ),
                ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildTitleText() {
    return SlideTransition(
      position: _slideAnimation,
      child: FadeTransition(
        opacity: _fadeAnimation,
        child: Column(
          children: [
            const Text(
              'Selamat Datang!',
              style: TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Sistem Klasifikasi Sampah',
              style: TextStyle(color: Colors.white.withOpacity(0.9), fontSize: 18),
            ),
            const SizedBox(height: 4),
            Text(
              'IoT untuk Lingkungan Bersih 🌱',
              style: TextStyle(color: Colors.white.withOpacity(0.8), fontSize: 14),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSwipeIndicator() {
    return FadeTransition(
      opacity: _fadeAnimation,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          const Icon(Icons.keyboard_arrow_up, size: 40, color: Colors.white70),
          const SizedBox(height: 5),
          Text('Geser ke atas untuk memulai',
              style: TextStyle(color: Colors.white.withOpacity(0.8))),
          const SizedBox(height: 30),
        ],
      ),
    );
  }
}

/// 🎨 Custom painter untuk animasi orang membersihkan
class SimpleCleaningPersonPainter extends CustomPainter {
  final double animationValue;

  SimpleCleaningPersonPainter(this.animationValue);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withOpacity(0.8)
      ..style = PaintingStyle.fill;

    final centerX = size.width / 2;
    final centerY = size.height / 2;
    final radius = size.width * 0.3;

    // Kepala
    canvas.drawCircle(
      Offset(centerX, centerY - radius * 0.3),
      radius * 0.2,
      paint,
    );

    // Badan
    canvas.drawRect(
      Rect.fromCenter(
        center: Offset(centerX, centerY),
        width: radius * 0.4,
        height: radius * 0.6,
      ),
      paint,
    );

    // Tangan yang bergerak (animasi)
    final armOffset = sin(animationValue * 2 * 3.14159) * 10;
    canvas.drawLine(
      Offset(centerX - radius * 0.3, centerY - radius * 0.1),
      Offset(centerX - radius * 0.5, centerY + armOffset),
      paint..strokeWidth = 4,
    );

    canvas.drawLine(
      Offset(centerX + radius * 0.3, centerY - radius * 0.1),
      Offset(centerX + radius * 0.5, centerY - armOffset),
      paint..strokeWidth = 4,
    );

    // Kaki
    canvas.drawLine(
      Offset(centerX - radius * 0.1, centerY + radius * 0.3),
      Offset(centerX - radius * 0.1, centerY + radius * 0.6),
      paint..strokeWidth = 4,
    );

    canvas.drawLine(
      Offset(centerX + radius * 0.1, centerY + radius * 0.3),
      Offset(centerX + radius * 0.1, centerY + radius * 0.6),
      paint..strokeWidth = 4,
    );

    // Sapu (alat pembersih)
    final broomOffset = sin(animationValue * 3.14159) * 5;
    canvas.drawLine(
      Offset(centerX - radius * 0.5, centerY + armOffset),
      Offset(centerX - radius * 0.7, centerY + armOffset + 20 + broomOffset),
      paint..strokeWidth = 3,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
