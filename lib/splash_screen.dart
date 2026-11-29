import 'package:flutter/material.dart';
import 'content.dart';
import 'main.dart';

class SplashScreen extends StatefulWidget {
  final Content content;
  const SplashScreen({super.key, required this.content});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 1500));
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(CurvedAnimation(parent: _controller, curve: Curves.easeIn));
    _scaleAnimation = Tween<double>(begin: 0.9, end: 1.0).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));
    _controller.forward();

    Future.delayed(const Duration(milliseconds: 3500), () {
      if (mounted) {
        Navigator.pushReplacement(
          context,
          PageRouteBuilder(
            pageBuilder: (context, anim1, anim2) => HomeScreen(content: widget.content),
            transitionsBuilder: (context, anim1, anim2, child) => FadeTransition(opacity: anim1, child: child),
            transitionDuration: const Duration(milliseconds: 800),
          ),
        );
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
        decoration: BoxDecoration(
          gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Colors.teal.shade50, Colors.teal.shade200]),
        ),
        child: Center(
          child: FadeTransition(
            opacity: _fadeAnimation,
            child: ScaleTransition(
              scale: _scaleAnimation,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 200, height: 200,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.teal.shade700, width: 4),
                      boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.2), blurRadius: 25, spreadRadius: 5, offset: const Offset(0, 10))],
                    ),
                    child: ClipOval(
                      child: Image.asset(
                        'assets/images/dunaev.jpg',
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) => Container(color: Colors.teal.shade100, child: Icon(Icons.person, size: 100, color: Colors.teal.shade700)),
                      ),
                    ),
                  ),
                  const SizedBox(height: 30),
                  const Text('Dunaev', style: TextStyle(fontSize: 48, fontWeight: FontWeight.w900, color: Colors.teal, letterSpacing: 3)),
                  const SizedBox(height: 8),
                  const Text('Гистологический тренажёр', style: TextStyle(fontSize: 16, color: Colors.black54, letterSpacing: 1)),
                  const SizedBox(height: 40),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                    decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.6), borderRadius: BorderRadius.circular(20)),
                    child: const Text('В честь профессора П.В. Дунаева', style: TextStyle(fontSize: 13, color: Colors.teal, fontStyle: FontStyle.italic)),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}