import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:shared_preferences/shared_preferences.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> with TickerProviderStateMixin {
  late final AnimationController _pulseController;
  late final AnimationController _floatController;
  late final AnimationController _slowSpinController;
  late final AnimationController _entryController;
  late final AnimationController _orbitController;
  late final AnimationController _bookSpinController;

  late final Animation<double> _fadeAnimation;
  late final Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    // Inner pulse animation (for glowing and ring expansion)
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);

    // Floating cards animation
    _floatController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat(reverse: true);

    // Continuous slow spin animation (for pills)
    _slowSpinController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 12),
    )..repeat();

    // 3D Book Spin (like the React card-reveal-spin)
    _bookSpinController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 6),
    )..repeat(reverse: true);

    // Entry animation for text and buttons (slide up + fade in)
    _entryController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );

    _orbitController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 15),
    )..repeat();

    _fadeAnimation = CurvedAnimation(
      parent: _entryController,
      curve: Curves.easeOut,
    );

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.3),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _entryController,
      curve: Curves.easeOutCubic,
    ));

    // Start entry animation
    _entryController.forward();
  }

  @override
  void dispose() {
    _orbitController.dispose();
    _pulseController.dispose();
    _floatController.dispose();
    _slowSpinController.dispose();
    _bookSpinController.dispose();
    _entryController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Radial Spotlight Background
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: 500,
            child: Container(
              decoration: const BoxDecoration(
                gradient: RadialGradient(
                  center: Alignment(0, -0.2),
                  radius: 0.8,
                  colors: [
                    Color(0x451A6B58),
                    Color(0x30113E32),
                    Color(0x000A1A14),
                  ],
                ),
              ),
            ),
          ),
          
          // Background Rings (Animated pulsing)
          Positioned(
            top: 60,
            left: 0,
            right: 0,
            child: Center(
              child: AnimatedBuilder(
                animation: _pulseController,
                builder: (context, child) {
                  final scale = 1.0 + (_pulseController.value * 0.03); // Subtle breathe
                  return Transform.scale(
                    scale: scale,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        Container(
                          width: 320,
                          height: 320,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(color: const Color(0x211A6B58), width: 0.64),
                          ),
                        ),
                        Container(
                          width: 240,
                          height: 240,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(color: const Color(0x33C98A0A), width: 0.64),
                          ),
                        ),
                        Container(
                          width: 170,
                          height: 170,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(color: const Color(0x446E5FAD), width: 0.64),
                          ),
                        ),
                        // Orbit Dot 1 (Teal on outer ring 320)
                        AnimatedBuilder(
                          animation: _orbitController,
                          builder: (context, child) {
                            return Transform.rotate(
                              angle: _orbitController.value * 2 * math.pi,
                              child: Transform.translate(
                                offset: const Offset(0, -160),
                                child: Container(
                                  width: 8, height: 8,
                                  decoration: const BoxDecoration(
                                    color: Color(0xFF1A6B58),
                                    shape: BoxShape.circle,
                                    boxShadow: [BoxShadow(color: Color(0xFF1A6B58), blurRadius: 10)],
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                        // Orbit Dot 2 (Amber on inner ring 240)
                        AnimatedBuilder(
                          animation: _orbitController,
                          builder: (context, child) {
                            return Transform.rotate(
                              angle: -(_orbitController.value * 2 * math.pi) + math.pi / 4,
                              child: Transform.translate(
                                offset: const Offset(0, -120),
                                child: Container(
                                  width: 6, height: 6,
                                  decoration: const BoxDecoration(
                                    color: Color(0xFFC98A0A),
                                    shape: BoxShape.circle,
                                    boxShadow: [BoxShadow(color: Color(0xFFC98A0A), blurRadius: 8)],
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ),

          // Glowing Center Book (with 3D Y-axis Sway)
          Positioned(
            top: 155,
            left: 0,
            right: 0,
            child: Center(
              child: AnimatedBuilder(
                animation: Listenable.merge([_pulseController, _bookSpinController]),
                builder: (context, child) {
                  return Container(
                    width: 130,
                    height: 130,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0x541A6B58).withOpacity(0.2 + (_pulseController.value * 0.15)),
                          blurRadius: 20 + (_pulseController.value * 10),
                          spreadRadius: 10,
                        ),
                      ],
                    ),
                    child: Transform(
                      alignment: Alignment.center,
                      transform: Matrix4.identity()
                        ..setEntry(3, 2, 0.002) // perspective
                        ..rotateY(math.sin(_bookSpinController.value * math.pi) * 0.4), // 3D swaying
                      child: SvgPicture.asset(
                        'assets/svg/book.svg',
                        width: 110,
                        height: 130,
                      ),
                    ),
                  );
                },
              ),
            ),
          ),

          // Floating Card: Coffee (Top Left)
          AnimatedFloatingCard(
            controller: _floatController,
            left: 40,
            top: 120,
            angle: -14 * (math.pi / 180),
            delayOffset: 0.0,
            child: _buildFloatingCard(
              emoji: '☕',
              borderColor: const Color(0x442A8A72),
              gradientColors: [const Color(0xFF0B3D2E), const Color(0xFF061F16)],
              lineColors: [const Color(0x871A6B58), const Color(0x66C98A0A)],
            ),
          ),

          // Floating Card: DNA (Top Right)
          AnimatedFloatingCard(
            controller: _floatController,
            right: 40,
            top: 100,
            angle: 12 * (math.pi / 180),
            delayOffset: 0.5,
            child: _buildFloatingCard(
              emoji: '🧬',
              borderColor: const Color(0x446E5FAD),
              gradientColors: [const Color(0xFF251A3A), const Color(0xFF180F28)],
              lineColors: [const Color(0x876E5FAD), const Color(0x66C98A0A)],
            ),
          ),

          // Floating Small Card: Telescope (Middle Left)
          AnimatedFloatingCard(
            controller: _floatController,
            left: 45,
            top: 300,
            angle: -8 * (math.pi / 180),
            delayOffset: 0.3,
            child: _buildSmallCard(
              emoji: '🔭',
              borderColor: const Color(0x445B8FD4),
              gradientColors: [const Color(0xFF1A2840), const Color(0xFF0F1C30)],
            ),
          ),

          // Floating Small Card: Trophy (Middle Right)
          AnimatedFloatingCard(
            controller: _floatController,
            right: 35,
            top: 280,
            angle: 9 * (math.pi / 180),
            delayOffset: 0.7,
            child: _buildSmallCard(
              emoji: '🏆',
              borderColor: const Color(0x44C98A0A),
              gradientColors: [const Color(0xFF2A1F00), const Color(0xFF1A1200)],
            ),
          ),

          // Orbiting Pills
          _buildOrbitingPills(),

          // Bottom Content Section (Animated slide up and fade in)
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: FadeTransition(
              opacity: _fadeAnimation,
              child: SlideTransition(
                position: _slideAnimation,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 40),
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Color(0x000A1A14),
                        Color(0xFF0A1A14),
                        Color(0xFF0A1A14),
                      ],
                    ),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Top Pill
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                        decoration: BoxDecoration(
                          color: const Color(0x216E5FAD),
                          border: Border.all(color: const Color(0x446E5FAD), width: 0.64),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Text(
                          'يلا نقرا تكنيكال',
                          style: TextStyle(
                            color: Color(0xFFC8B8FF),
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                      // Title
                      const Text(
                        'Read together.\nFinish together.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Color(0xFFFEFAF3),
                          fontSize: 28,
                          fontWeight: FontWeight.w900,
                          height: 1.2,
                        ),
                      ),
                      const SizedBox(height: 16),
                      // Subtitle
                      const Text(
                        'Work through Head First Java chapter by chapter — earn cards, meet your club, and level up together.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Color(0x87FEFAF3),
                          fontSize: 14,
                          fontWeight: FontWeight.w400,
                          height: 1.6,
                        ),
                      ),
                      const SizedBox(height: 40),
                      // Main Button
                      GestureDetector(
                        onTap: () async {
                          final prefs = await SharedPreferences.getInstance();
                          await prefs.setBool('seen_onboarding', true);
                          if (context.mounted) Navigator.pushReplacementNamed(context, '/auth');
                        },
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [Color(0xFF1A6B58), Color(0xFF2A8A72)],
                            ),
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: const [
                              BoxShadow(
                                color: Color(0x541A6B58),
                                blurRadius: 20,
                                offset: Offset(0, 4),
                              ),
                            ],
                          ),
                          child: const Center(
                            child: Text(
                              'Get Started',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      // Secondary Button
                      TextButton(
                        onPressed: () async {
                          final prefs = await SharedPreferences.getInstance();
                          await prefs.setBool('seen_onboarding', true);
                          if (context.mounted) Navigator.pushReplacementNamed(context, '/auth');
                        },
                        child: const Text(
                          'I already have an account',
                          style: TextStyle(
                            color: Color(0x87E6F5F1),
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFloatingCard({
    required String emoji,
    required Color borderColor,
    required List<Color> gradientColors,
    required List<Color> lineColors,
  }) {
    return Container(
      width: 64,
      height: 90,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderColor, width: 1.28),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: gradientColors,
        ),
        boxShadow: const [
          BoxShadow(color: Color(0x66000000), blurRadius: 24, offset: Offset(0, 8)),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(emoji, style: const TextStyle(fontSize: 22)),
          const SizedBox(height: 8),
          Container(
            width: 32,
            height: 2,
            decoration: BoxDecoration(color: lineColors[0], borderRadius: BorderRadius.circular(1)),
          ),
          const SizedBox(height: 4),
          Container(
            width: 22,
            height: 2,
            decoration: BoxDecoration(color: lineColors[1], borderRadius: BorderRadius.circular(1)),
          ),
        ],
      ),
    );
  }

  Widget _buildSmallCard({
    required String emoji,
    required Color borderColor,
    required List<Color> gradientColors,
  }) {
    return Container(
      width: 46,
      height: 64,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: borderColor, width: 0.64),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: gradientColors,
        ),
        boxShadow: const [
          BoxShadow(color: Color(0x54000000), blurRadius: 16, offset: Offset(0, 6)),
        ],
      ),
      child: Center(
        child: Text(emoji, style: const TextStyle(fontSize: 18)),
      ),
    );
  }

  Widget _buildOrbitingPills() {
    return AnimatedBuilder(
      animation: _slowSpinController,
      builder: (context, child) {
        final angle = _slowSpinController.value * 2 * math.pi;
        return Stack(
          children: [
            // Left Pill
            Positioned(
              left: 38 + math.sin(angle) * 10,
              top: 360 + math.cos(angle) * 10,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.06),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: const Color(0x441A6B58), width: 0.64),
                ),
                child: Row(
                  children: [
                    Container(width: 6, height: 6, decoration: const BoxDecoration(color: Color(0xFF1A6B58), shape: BoxShape.circle)),
                    const SizedBox(width: 6),
                    const Text('18 chapters', style: TextStyle(color: Color(0xFFE6F5F1), fontSize: 10, fontWeight: FontWeight.bold)),
                  ],
                ),
              ),
            ),
            // Right Pill
            Positioned(
              right: 30 + math.cos(angle) * 10,
              top: 340 + math.sin(angle) * 10,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.06),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: const Color(0x44C98A0A), width: 0.64),
                ),
                child: Row(
                  children: [
                    const Text('★', style: TextStyle(color: Colors.white54, fontSize: 10)),
                    const SizedBox(width: 6),
                    const Text('6 cards', style: TextStyle(color: Color(0xFFC98A0A), fontSize: 10, fontWeight: FontWeight.bold)),
                  ],
                ),
              ),
            ),
            // Bottom Center Pill
            Positioned(
              left: 140 + math.sin(angle + math.pi) * 10,
              top: 400 + math.cos(angle + math.pi) * 10,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.06),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: const Color(0x446E5FAD), width: 0.64),
                ),
                child: Row(
                  children: [
                    const Text('👥', style: TextStyle(fontSize: 10)),
                    const SizedBox(width: 6),
                    const Text('Club meetings', style: TextStyle(color: Color(0xFFC8B8FF), fontSize: 10, fontWeight: FontWeight.bold)),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class AnimatedFloatingCard extends StatelessWidget {
  final AnimationController controller;
  final Widget child;
  final double? left;
  final double? right;
  final double? top;
  final double angle;
  final double delayOffset;

  const AnimatedFloatingCard({
    super.key,
    required this.controller,
    required this.child,
    this.left,
    this.right,
    this.top,
    required this.angle,
    required this.delayOffset,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        // Create a delayed sine wave based on controller value
        final val = math.sin((controller.value * 2 * math.pi) + (delayOffset * math.pi));
        
        return Positioned(
          left: left,
          right: right,
          top: top != null ? top! + (val * 8) : null,
          child: Transform.rotate(
            angle: angle + (val * 0.05), // Slight rotational bobbing
            child: child,
          ),
        );
      },
    );
  }
}
