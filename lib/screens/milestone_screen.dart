import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'main_screen.dart';
import '../data/cards_data.dart' hide kTeal, kTealLight, kAmber, kPurple;

class MilestoneScreen extends StatefulWidget {
  final VoidCallback? onBack;
  final int cardIndex;
  const MilestoneScreen({super.key, this.onBack, this.cardIndex = 0});

  @override
  State<MilestoneScreen> createState() => _MilestoneScreenState();
}

class _MilestoneScreenState extends State<MilestoneScreen> with TickerProviderStateMixin {
  late final AnimationController _revealController;
  late final AnimationController _slowSpinController;
  late final AnimationController _glowController;
  late final AnimationController _burstController;
  late final AnimationController _pulseController;
  
  late final Animation<double> _revealScale;
  late final Animation<double> _revealRotation;
  late final Animation<double> _slowTilt;
  
  bool _showPopup = false;

  @override
  void initState() {
    super.initState();
    
    _glowController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 1),
    )..repeat(reverse: true);
    
    _burstController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2600),
    )..forward();
    
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat();

    _revealController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2600),
    );
    
    _slowSpinController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    );
    
    _revealScale = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 0.0, end: 0.75), weight: 8),
      TweenSequenceItem(tween: Tween(begin: 0.75, end: 1.05), weight: 8),
      TweenSequenceItem(tween: Tween(begin: 1.05, end: 1.0), weight: 8),
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 1.02), weight: 8),
      TweenSequenceItem(tween: Tween(begin: 1.02, end: 1.0), weight: 12),
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 1.0), weight: 56),
    ]).animate(CurvedAnimation(parent: _revealController, curve: Curves.linear));

    _revealRotation = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 0.0, end: 90.0), weight: 8),
      TweenSequenceItem(tween: Tween(begin: 90.0, end: 180.0), weight: 8),
      TweenSequenceItem(tween: Tween(begin: 180.0, end: 270.0), weight: 8),
      TweenSequenceItem(tween: Tween(begin: 270.0, end: 360.0), weight: 8),
      TweenSequenceItem(tween: Tween(begin: 360.0, end: 540.0), weight: 12),
      TweenSequenceItem(tween: Tween(begin: 540.0, end: 630.0), weight: 14),
      TweenSequenceItem(tween: Tween(begin: 630.0, end: 690.0), weight: 10),
      TweenSequenceItem(tween: Tween(begin: 690.0, end: 720.0), weight: 10),
      TweenSequenceItem(tween: Tween(begin: 720.0, end: 720.0), weight: 22),
    ]).animate(CurvedAnimation(parent: _revealController, curve: const Cubic(0.4, 0.0, 0.2, 1.0)));

    _slowTilt = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 0.0, end: 5.0), weight: 25),
      TweenSequenceItem(tween: Tween(begin: 5.0, end: 0.0), weight: 25),
      TweenSequenceItem(tween: Tween(begin: 0.0, end: -5.0), weight: 25),
      TweenSequenceItem(tween: Tween(begin: -5.0, end: 0.0), weight: 25),
    ]).animate(_slowSpinController);

    _revealController.forward().then((_) {
      if (mounted) {
        setState(() {
          _showPopup = true;
          _slowSpinController.repeat();
        });
      }
    });
  }

  @override
  void dispose() {
    _revealController.dispose();
    _slowSpinController.dispose();
    _glowController.dispose();
    _burstController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0A0A),
      body: Stack(
        children: [
          // Background ambient dots
          _buildSparkle(0.14, 0.10, 6, 0.0),
          _buildSparkle(0.12, 0.74, 8, 0.4),
          _buildSparkle(0.26, 0.90, 5, 0.2),
          _buildSparkle(0.74, 0.06, 7, 0.6),
          _buildSparkle(0.80, 0.84, 5, 0.3),

          if (!_showPopup) _buildPhase1(),
          if (_showPopup) _buildPhase2(),
        ],
      ),
    );
  }

  Widget _buildPhase1() {
    return Center(
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Expanding magic rings
          AnimatedBuilder(
            animation: _pulseController,
            builder: (context, child) {
              return Stack(
                alignment: Alignment.center,
                children: List.generate(3, (index) {
                  double delay = index * 0.33;
                  double rawProgress = (_pulseController.value + delay) % 1.0;
                  // scale 0.3 to 2.2, opacity 0.9 to 0
                  return Opacity(
                    opacity: 0.9 * (1.0 - rawProgress),
                    child: Transform.scale(
                      scale: 0.3 + (1.9 * rawProgress),
                      child: Container(
                        width: 260,
                        height: 260,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: kAmber, width: 1.5),
                        ),
                      ),
                    ),
                  );
                }),
              );
            },
          ),

          // Burst Rays
          AnimatedBuilder(
            animation: _burstController,
            builder: (context, child) {
              // 0%: opacity 0, scale 0.1, rot 0
              // 8%: opacity 1, scale 0.7, rot 80
              // 20%: opacity 0.9, scale 1.1, rot 200
              // 40%: opacity 0.7, scale 1.0, rot 360
              // 65%: opacity 0.4, scale 0.95, rot 480
              // 100%: opacity 0.15, scale 0.9, rot 540
              double v = _burstController.value;
              double opacity = 0;
              double scale = 0;
              double rot = 0;
              if (v < 0.08) {
                double p = v / 0.08;
                opacity = p; scale = 0.1 + 0.6 * p; rot = 80 * p;
              } else if (v < 0.20) {
                double p = (v - 0.08) / 0.12;
                opacity = 1.0 - 0.1 * p; scale = 0.7 + 0.4 * p; rot = 80 + 120 * p;
              } else if (v < 0.40) {
                double p = (v - 0.20) / 0.20;
                opacity = 0.9 - 0.2 * p; scale = 1.1 - 0.1 * p; rot = 200 + 160 * p;
              } else if (v < 0.65) {
                double p = (v - 0.40) / 0.25;
                opacity = 0.7 - 0.3 * p; scale = 1.0 - 0.05 * p; rot = 360 + 120 * p;
              } else {
                double p = (v - 0.65) / 0.35;
                opacity = 0.4 - 0.25 * p; scale = 0.95 - 0.05 * p; rot = 480 + 60 * p;
              }
              
              return Opacity(
                opacity: opacity,
                child: Transform.scale(
                  scale: scale,
                  child: Transform.rotate(
                    angle: rot * math.pi / 180,
                    child: SizedBox(
                      width: 340, height: 340,
                      child: Stack(
                        alignment: Alignment.center,
                        children: List.generate(16, (i) {
                          return Transform.rotate(
                            angle: i * (math.pi / 8),
                            child: Align(
                              alignment: Alignment.topCenter,
                              child: Container(
                                width: 2, height: 170,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(2),
                                  gradient: LinearGradient(
                                    begin: Alignment.bottomCenter,
                                    end: Alignment.topCenter,
                                    colors: [
                                      Colors.transparent,
                                      i % 2 == 0 ? kAmber.withOpacity(0.8) : kTeal.withOpacity(0.6),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          );
                        }),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),

          // 3D Spinning Card
          AnimatedBuilder(
            animation: _revealController,
            builder: (context, child) {
              final cardData = milestoneCards[widget.cardIndex];
              return Transform(
                transform: Matrix4.identity()
                  ..setEntry(3, 2, 0.001)
                  ..rotateY(_revealRotation.value * math.pi / 180),
                alignment: Alignment.center,
                child: Transform.scale(
                  scale: _revealScale.value,
                  child: _buildTradingCard(155, 218, cardData),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildPhase2() {
    return Center(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 32),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: kAmber.withOpacity(0.53), width: 1.5),
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF1C3A30), Color(0xFF0F2420), Color(0xFF1A2A15)],
            stops: [0.0, 0.55, 1.0],
          ),
          boxShadow: const [
            BoxShadow(color: Color(0x33C98A0A), blurRadius: 60, spreadRadius: 10),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Badge
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(
                    color: kAmber.withOpacity(0.13),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: kAmber.withOpacity(0.33)),
                  ),
                  child: const Text(
                    '★ MILESTONE UNLOCKED',
                    style: TextStyle(color: kAmber, fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 2.0),
                  ),
                ),
                const SizedBox(height: 24),

                // Card Spin (Slow phase 2)
                AnimatedBuilder(
                  animation: _slowSpinController,
                  builder: (context, child) {
                    final cardData = milestoneCards[widget.cardIndex];
                    return Transform(
                      transform: Matrix4.identity()
                        ..setEntry(3, 2, 0.001)
                        ..rotateX(_slowTilt.value * math.pi / 180)
                        ..rotateY(_slowSpinController.value * 2 * math.pi),
                      alignment: Alignment.center,
                      child: _buildTradingCard(148, 210, cardData),
                    );
                  },
                ),

                const SizedBox(height: 24),

                // Text
                const Text(
                  "You've unlocked\na new card!",
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Color(0xFFFEFAF3), fontSize: 20, fontWeight: FontWeight.w900, height: 1.2),
                ),
                const SizedBox(height: 8),
                RichText(
                  text: TextSpan(
                    style: const TextStyle(color: Color(0xAAFEFAF3), fontSize: 12),
                    children: [
                      TextSpan(text: 'Complete ${milestoneCards[widget.cardIndex]['range']} · '),
                      TextSpan(text: milestoneCards[widget.cardIndex]['label'], style: const TextStyle(color: kAmber, fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // Buttons
                GestureDetector(
                  onTap: () {
                    if (widget.onBack != null) widget.onBack!();
                    else Navigator.pop(context);
                  },
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(colors: [kAmber, Color(0xFFE6A020)]),
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: const [BoxShadow(color: Color(0x40C98A0A), blurRadius: 18, offset: Offset(0, 4))],
                    ),
                    child: const Center(
                      child: Text(
                        'Collect Card',
                        style: TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                GestureDetector(
                  onTap: () {
                    if (widget.onBack != null) widget.onBack!();
                    else Navigator.pop(context);
                  },
                  child: const Padding(
                    padding: EdgeInsets.symmetric(vertical: 8),
                    child: Text(
                      'Maybe later',
                      style: TextStyle(color: Color(0x55FEFAF3), fontSize: 12, fontWeight: FontWeight.w600),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSparkle(double topPct, double leftPct, double size, double delay) {
    return Positioned(
      top: MediaQuery.of(context).size.height * topPct,
      left: MediaQuery.of(context).size.width * leftPct,
      child: AnimatedBuilder(
        animation: _pulseController,
        builder: (context, child) {
          // Sparkle blink 1.6s
          double p = (_pulseController.value + delay) % 1.0;
          return Opacity(
            opacity: math.sin(p * math.pi),
            child: Transform.scale(
              scale: 0.5 + 0.9 * math.sin(p * math.pi),
              child: Container(
                width: size, height: size,
                decoration: const BoxDecoration(
                  color: kAmber,
                  shape: BoxShape.circle,
                  boxShadow: [BoxShadow(color: kAmber, blurRadius: 8)],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildTradingCard(double width, double height, Map<String, dynamic> cardData) {
    return AnimatedBuilder(
      animation: _glowController,
      builder: (context, child) {
        double v = _glowController.value; // goes 0 to 1 back to 0
        
        final List<Color> bg = cardData['bg'];
        final Color accent = cardData['accent'];
        
        return Container(
          width: width,
          height: height,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            gradient: SweepGradient(
              center: FractionalOffset.center,
              colors: [accent, const Color(0xFFF5D060), accent.withOpacity(0.5), const Color(0xFFA8E6CF), accent, const Color(0xFFF5D060), accent.withOpacity(0.5), accent],
              stops: const [0.0, 0.125, 0.25, 0.375, 0.5, 0.625, 0.75, 1.0],
            ),
            boxShadow: [
              BoxShadow(
                color: accent.withOpacity(0.5 + (0.25 * v)),
                blurRadius: 16.0 + (12.0 * v),
                spreadRadius: 4.0 + (4.0 * v),
              ),
              BoxShadow(
                color: accent.withOpacity(0.2 + (0.15 * v)),
                blurRadius: 40.0 + (20.0 * v),
                spreadRadius: 8.0 + (8.0 * v),
              ),
            ],
          ),
          padding: const EdgeInsets.all(2),
          child: _buildCardFaces(width, height, cardData),
        );
      }
    );
  }

  Widget _buildCardFaces(double width, double height, Map<String, dynamic> cardData) {
    double angle = 0;
    if (!_showPopup) {
      angle = _revealRotation.value * math.pi / 180;
    } else {
      angle = _slowSpinController.value * 2 * math.pi;
    }
    
    double normalized = angle % (2 * math.pi);
    bool isBack = normalized > (math.pi / 2) && normalized < (math.pi * 1.5);

    final List<Color> bg = cardData['bg'];
    final Color accent = cardData['accent'];
    final Color accentGlow = cardData['accentGlow'];
    final String label = cardData['label'];
    final String range = cardData['range'];
    final String icon = cardData['icon'];
    final String numId = cardData['num'];
    final String rarity = cardData['rarity'];
    final int xp = cardData['xp'];

    if (isBack) {
      return Transform(
        transform: Matrix4.rotationY(math.pi),
        alignment: Alignment.center,
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF061F16), Color(0xFF0A1A14)],
            ),
          ),
          child: const Center(
            child: Icon(Icons.star, color: kAmber, size: 40),
          ),
        ),
      );
    }

    return Stack(
      children: [
        Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [bg[0], bg[1], const Color(0xFF061F16)],
              stops: const [0.0, 0.45, 1.0],
            ),
          ),
          child: Column(
            children: [
              // Top Header
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                decoration: BoxDecoration(border: Border(bottom: BorderSide(color: accent.withOpacity(0.3)))),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('HEAD FIRST JAVA', style: TextStyle(color: kAmber, fontSize: 8, fontWeight: FontWeight.w900, letterSpacing: 1.5)),
                    Row(
                      children: [
                        _dot(accent, 0.5), const SizedBox(width: 2),
                        _dot(accentGlow, 1.0), const SizedBox(width: 2),
                        _dot(accent, 0.5),
                      ],
                    )
                  ],
                ),
              ),
              // Middle Art
              Expanded(
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        gradient: RadialGradient(
                          colors: [accent.withOpacity(0.2), Colors.transparent],
                          stops: const [0.0, 0.7],
                        ),
                      ),
                    ),
                    // Abstract Lines
                    Positioned.fill(
                      child: Opacity(
                        opacity: 0.2,
                        child: CustomPaint(painter: CardArtPainter(color: accent)),
                      ),
                    ),
                    // Icon
                    Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          width: 52, height: 52,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: RadialGradient(colors: [accent.withOpacity(0.8), const Color(0xFF041810)]),
                            border: Border.all(color: accentGlow, width: 1.5),
                            boxShadow: [BoxShadow(color: accent.withOpacity(0.5), blurRadius: 16)],
                          ),
                          child: Center(child: Text(icon, style: const TextStyle(fontSize: 26))),
                        ),
                        const SizedBox(height: 4),
                        Text('CHAPTERS $range'.toUpperCase(), style: TextStyle(color: accentGlow, fontSize: 9, fontWeight: FontWeight.w900, letterSpacing: 1.5)),
                      ],
                    ),
                  ],
                ),
              ),
              // Bottom Info
              Container(
                decoration: BoxDecoration(
                  border: Border(top: BorderSide(color: accent.withOpacity(0.3))),
                  gradient: LinearGradient(colors: [accent.withOpacity(0.15), Colors.transparent]),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(label, style: const TextStyle(color: Color(0xFFFEFAF3), fontSize: 11, fontWeight: FontWeight.w900)),
                    const SizedBox(height: 2),
                    Text('$rarity · Common · #$numId', style: const TextStyle(color: Color(0x99E6F5F1), fontSize: 8)),
                  ],
                ),
              ),
              // Stats
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: const BoxDecoration(
                  color: Color(0xFF041810),
                  borderRadius: BorderRadius.only(bottomLeft: Radius.circular(14), bottomRight: Radius.circular(14)),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _stat('PWR', '★★★'),
                    _stat('XP', '$xp'),
                    _stat('RANK', 'C'),
                  ],
                ),
              ),
            ],
          ),
        ),
        
        // Holo Sweep Overlay
        Positioned.fill(
          child: AnimatedBuilder(
            animation: _pulseController, // simple loop to sweep
            builder: (context, child) {
              return ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment(-1.5 + (_pulseController.value * 3), -1),
                      end: Alignment(-0.5 + (_pulseController.value * 3), 1),
                      colors: [
                        Colors.transparent,
                        accentGlow.withOpacity(0.3),
                        kAmber.withOpacity(0.2),
                        const Color(0x336E5FAD),
                        accentGlow.withOpacity(0.3),
                        Colors.transparent,
                      ],
                      stops: const [0.0, 0.2, 0.4, 0.6, 0.8, 1.0],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _dot(Color c, double opacity) {
    return Container(width: 4, height: 4, decoration: BoxDecoration(color: c.withOpacity(opacity), shape: BoxShape.circle));
  }

  Widget _stat(String label, String val) {
    return Column(
      children: [
        Text(label, style: const TextStyle(color: Color(0x99C98A0A), fontSize: 7, fontWeight: FontWeight.bold, letterSpacing: 1.0)),
        Text(val, style: const TextStyle(color: kAmber, fontSize: 9, fontWeight: FontWeight.w900)),
      ],
    );
  }
}

class CardArtPainter extends CustomPainter {
  final Color color;
  CardArtPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color..strokeWidth = 0.5..style = PaintingStyle.stroke;
    
    // Draw some dotted lines
    double dashWidth = 4, dashSpace = 6;
    _drawDashedLine(canvas, Offset(0, 30), Offset(size.width, 30), paint, dashWidth, dashSpace);
    _drawDashedLine(canvas, Offset(0, 65), Offset(size.width, 65), paint, dashWidth, dashSpace);
    _drawDashedLine(canvas, Offset(0, 100), Offset(size.width, 100), paint, dashWidth, dashSpace);
    
    _drawDashedLine(canvas, Offset(36, 0), Offset(36, size.height), paint, dashWidth, dashSpace);
    _drawDashedLine(canvas, Offset(72, 0), Offset(72, size.height), paint, dashWidth, dashSpace);
    _drawDashedLine(canvas, Offset(108, 0), Offset(108, size.height), paint, dashWidth, dashSpace);

    canvas.drawCircle(const Offset(72, 65), 28, Paint()..color = color..strokeWidth = 0.8..style = PaintingStyle.stroke);
    canvas.drawCircle(const Offset(72, 65), 18, Paint()..color = color.withOpacity(0.6)..strokeWidth = 0.5..style = PaintingStyle.stroke);
  }

  void _drawDashedLine(Canvas canvas, Offset p1, Offset p2, Paint paint, double dashWidth, double dashSpace) {
    var distance = (p2 - p1).distance;
    var direction = (p2 - p1) / distance;
    var start = p1;
    while ((start - p1).distance < distance) {
      var end = start + direction * dashWidth;
      if ((end - p1).distance > distance) {
        end = p2;
      }
      canvas.drawLine(start, end, paint);
      start = end + direction * dashSpace;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
