import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'home_page.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _logoFadeAnimation;
  late Animation<double> _slideAndRevealAnimation;
  
  @override
  void initState() {
    super.initState();
    
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 4000),
    );

    // 1. Animasi memunculkan logo di tengah (fade in) (0.0 - 0.4 dari total waktu)
    _logoFadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.4, curve: Curves.easeIn),
      ),
    );

    // 2. Animasi geser kiri dan memunculkan teks (0.5 - 0.9 dari total waktu)
    _slideAndRevealAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.5, 0.9, curve: Curves.easeOutCubic),
      ),
    );

    // Mulai animasi
    _controller.forward().then((_) {
      // Setelah animasi selesai, tunggu 1.5 detik lalu pindah halaman
      Future.delayed(const Duration(milliseconds: 1500), () {
        if (mounted) {
          Navigator.of(context).pushReplacement(
            PageRouteBuilder(
              pageBuilder: (context, animation, secondaryAnimation) => const HomePage(),
              transitionsBuilder: (context, animation, secondaryAnimation, child) {
                return FadeTransition(
                  opacity: animation,
                  child: child,
                );
              },
              transitionDuration: const Duration(milliseconds: 800),
            ),
          );
        }
      });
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
      backgroundColor: const Color(0xFF1E1A14), // Tema Coklat
      body: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          return Opacity(
            opacity: _logoFadeAnimation.value,
            child: Center(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Logo
                  Image.asset(
                    'assets/Islamify.png',
                    width: 55,
                    height: 55,
                    fit: BoxFit.contain,
                    errorBuilder: (context, error, stackTrace) {
                       return const Icon(Icons.mosque, size: 50, color: Color(0xFFC9A96E));
                    },
                  ),
                  
                  // Teks ISLAMIFY
                  ClipRect(
                    child: Align(
                      alignment: Alignment.centerLeft,
                      widthFactor: _slideAndRevealAnimation.value,
                      child: Opacity(
                        opacity: _slideAndRevealAnimation.value,
                        child: Padding(
                          padding: const EdgeInsets.only(left: 16.0),
                          child: Text(
                            'ISLAMIFY',
                            style: GoogleFonts.cinzel(
                              fontSize: 26,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 6,
                              color: const Color(0xFFC9A96E), // Tema Gold
                              shadows: [
                                Shadow(
                                  color: const Color(0xFFC9A96E).withValues(alpha: 0.4),
                                  blurRadius: 12,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
