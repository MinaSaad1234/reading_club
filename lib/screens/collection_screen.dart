import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'main_screen.dart' show kTeal, kTealLight, kAmber, kPurple;

class CollectionScreen extends StatefulWidget {
  const CollectionScreen({super.key});

  @override
  State<CollectionScreen> createState() => _CollectionScreenState();
}

class _CollectionScreenState extends State<CollectionScreen> {
  int _selectedTabIndex = 0; // 0 for Cards, 1 for Badges
  int? _selectedIndex;

  static const List<Map<String, dynamic>> milestoneCards = [
    {
      'label': 'Java Apprentice', 'range': 'Ch 1–3', 'icon': '☕', 'earned': true, 'num': '001',
      'rarity': 'Common', 'rarityColor': kTeal,
      'bg': [Color(0xFF0B3D2E), Color(0xFF082C20)], 'accent': kTeal, 'accentGlow': kTealLight,
      'pattern': 'circuit', 'xp': 450, 'power': 3,
    },
    {
      'label': 'OOP Explorer', 'range': 'Ch 4–6', 'icon': '🔭', 'earned': true, 'num': '002',
      'rarity': 'Uncommon', 'rarityColor': Color(0xFF5B8FD4),
      'bg': [Color(0xFF1A2840), Color(0xFF0F1C30)], 'accent': Color(0xFF5B8FD4), 'accentGlow': Color(0xFF4A7EC4),
      'pattern': 'dots', 'xp': 520, 'power': 3,
    },
    {
      'label': 'Polymorphist', 'range': 'Ch 7–9', 'icon': '🧬', 'earned': true, 'num': '003',
      'rarity': 'Rare', 'rarityColor': kPurple,
      'bg': [Color(0xFF251A3A), Color(0xFF180F28)], 'accent': kPurple, 'accentGlow': Color(0xFF8B7CC8),
      'pattern': 'hex', 'xp': 610, 'power': 4,
    },
    {
      'label': 'Stream Rider', 'range': 'Ch 10–12', 'icon': '🌊', 'earned': true, 'num': '004',
      'rarity': 'Rare', 'rarityColor': Color(0xFF3A9BB5),
      'bg': [Color(0xFF0F2D38), Color(0xFF081C24)], 'accent': Color(0xFF3A9BB5), 'accentGlow': Color(0xFF2A8BA5),
      'pattern': 'wave', 'xp': 680, 'power': 4,
    },
    {
      'label': 'Exception Tamer', 'range': 'Ch 13–15', 'icon': '🛡️', 'earned': false, 'num': '005',
      'rarity': 'Epic', 'rarityColor': Color(0xFFC0673A),
      'bg': [Color(0xFF3A1A0A), Color(0xFF280F04)], 'accent': Color(0xFFC0673A), 'accentGlow': Color(0xFFE07840),
      'pattern': 'circuit', 'xp': 750, 'power': 4,
    },
    {
      'label': 'Java Master', 'range': 'Ch 16–18', 'icon': '🏆', 'earned': false, 'num': '006',
      'rarity': 'Legendary', 'rarityColor': kAmber,
      'bg': [Color(0xFF2A1F00), Color(0xFF1A1200)], 'accent': kAmber, 'accentGlow': Color(0xFFF5D060),
      'pattern': 'starburst', 'xp': 999, 'power': 5,
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D0F0E), // CREAM is not dark mode, Collection uses very dark background
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Container(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
              decoration: const BoxDecoration(
                color: Color(0xFF141414),
                border: Border(bottom: BorderSide(color: Color(0xFF2A2A2A))),
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Card Collection', style: TextStyle(color: Color(0xFFFEFAF3), fontSize: 16, fontWeight: FontWeight.bold)),
                          const SizedBox(height: 2),
                          Text('${milestoneCards.where((c) => c['earned'] == true).length} of 6 cards earned', style: const TextStyle(color: Color(0xFF666666), fontSize: 12)),
                        ],
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: kAmber.withOpacity(0.13),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: kAmber.withOpacity(0.27)),
                        ),
                        child: Text('${milestoneCards.where((c) => c['earned'] == true).length} / 6 ★', style: const TextStyle(color: kAmber, fontSize: 11, fontWeight: FontWeight.bold)),
                      )
                    ],
                  ),
                  const SizedBox(height: 10),
                  
                  // Progress Bar
                  Container(
                    height: 4,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: const Color(0xFF2A2A2A),
                      borderRadius: BorderRadius.circular(2),
                    ),
                    alignment: Alignment.centerLeft,
                    child: FractionallySizedBox(
                      widthFactor: milestoneCards.where((c) => c['earned'] == true).length / 6,
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(2),
                          gradient: const LinearGradient(colors: [kAmber, Color(0xFFF5D060)]),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            
            // Detail view
            if (_selectedIndex != null)
              Container(
                padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 20),
                decoration: const BoxDecoration(
                  color: Color(0xFF141414),
                  border: Border(bottom: BorderSide(color: Color(0xFF2A2A2A))),
                ),
                child: Column(
                  children: [
                    SizedBox(
                      width: 180,
                      height: 252,
                      child: TradingCardWidget(card: milestoneCards.where((c) => c['earned'] == true).toList()[_selectedIndex!], isDetail: true),
                    ),
                    const SizedBox(height: 16),
                    Column(
                      children: [
                        Text('${milestoneCards.where((c) => c['earned'] == true).toList()[_selectedIndex!]['rarity'].toString().toUpperCase()} CARD', style: TextStyle(color: milestoneCards.where((c) => c['earned'] == true).toList()[_selectedIndex!]['rarityColor'], fontSize: 11, fontWeight: FontWeight.w900, letterSpacing: 2.0)),
                        const SizedBox(height: 2),
                        Text(milestoneCards.where((c) => c['earned'] == true).toList()[_selectedIndex!]['label'], style: const TextStyle(color: Color(0xFFFEFAF3), fontSize: 13, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 2),
                        Text('Earned by completing ${milestoneCards.where((c) => c['earned'] == true).toList()[_selectedIndex!]['range']}', style: const TextStyle(color: Color(0xFF666666), fontSize: 11)),
                      ],
                    ),
                  ],
                ),
              ),

            // Grid
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      childAspectRatio: 140 / 196,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                    ),
                    itemCount: milestoneCards.where((c) => c['earned'] == true).length,
                    itemBuilder: (context, index) {
                      final earnedCards = milestoneCards.where((c) => c['earned'] == true).toList();
                      return GestureDetector(
                        onTap: () => setState(() {
                          if (_selectedIndex == index) {
                            _selectedIndex = null;
                          } else {
                            _selectedIndex = index;
                          }
                        }),
                        child: TradingCardWidget(card: earnedCards[index]),
                      );
                    },
                  ),
                  const SizedBox(height: 20),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: kTeal.withOpacity(0.11),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: kTeal.withOpacity(0.2)),
                    ),
                    child: Row(
                      children: [
                        const Text('🔭', style: TextStyle(fontSize: 20)),
                        const SizedBox(width: 12),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Next: OOP Explorer', style: TextStyle(color: kTeal, fontSize: 12, fontWeight: FontWeight.bold)),
                            const SizedBox(height: 2),
                            Text('Complete chapters 4–6 to unlock', style: TextStyle(color: kTeal.withOpacity(0.6), fontSize: 11)),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class TradingCardWidget extends StatefulWidget {
  final Map<String, dynamic>? card;
  final bool isDetail;
  const TradingCardWidget({super.key, this.card, this.isDetail = false});

  @override
  State<TradingCardWidget> createState() => _TradingCardWidgetState();
}

class _TradingCardWidgetState extends State<TradingCardWidget> with SingleTickerProviderStateMixin {
  late AnimationController _spinController;

  @override
  void initState() {
    super.initState();
    _spinController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    );
    if (widget.card != null && widget.card!['earned'] == true) {
      _spinController.repeat();
    }
  }

  @override
  void didUpdateWidget(TradingCardWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.card != null && widget.card!['earned'] == true) {
      if (!_spinController.isAnimating) _spinController.repeat();
    } else {
      _spinController.stop();
      _spinController.value = 0.0;
    }
  }

  @override
  void dispose() {
    _spinController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.card == null) return const SizedBox();
    final card = widget.card!;
    final bool earned = card['earned'] ?? false;
    final Color accent = card['accent'] ?? kTeal;
    final Color accentGlow = card['accentGlow'] ?? kTealLight;
    final List<Color> bg = card['bg'] ?? [const Color(0xFF0B3D2E), const Color(0xFF082C20)];

    return AnimatedBuilder(
      animation: _spinController,
      builder: (context, child) {
        double angleY = _spinController.value * 2 * 3.14159;
        double angleX = 0;
        if (_spinController.value < 0.5) {
          angleX = (_spinController.value / 0.5) * 0.087; // up to 5 degrees
        } else {
          angleX = -((_spinController.value - 0.5) / 0.5) * 0.087; // down to -5 degrees
        }
        double holoValue = (math.sin(_spinController.value * math.pi * 2) + 1) / 2; // oscillates 0 to 1
        bool isBack = angleY > 3.14159 / 2 && angleY < 3.14159 * 1.5;

        return Transform(
          transform: Matrix4.identity()
            ..setEntry(3, 2, 0.001)
            ..rotateX(angleX)
            ..rotateY(angleY),
          alignment: Alignment.center,
          child: Opacity(
            opacity: earned ? 1.0 : 0.5,
            child: Container(
              padding: EdgeInsets.all(earned ? 1.5 : 1.0),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14),
                color: earned ? null : const Color(0xFF2A2A2A),
                gradient: earned
                    ? SweepGradient(
                        colors: [accent, accentGlow, Colors.white.withOpacity(0.5), accent, accentGlow, accent],
                      )
                    : null,
                boxShadow: earned ? [BoxShadow(color: accent.withOpacity(0.15), blurRadius: 20, spreadRadius: 2)] : null,
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12), // slightly smaller inner radius
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(colors: bg, begin: Alignment.topLeft, end: Alignment.bottomRight),
                  ),
                  child: isBack
                      ? Transform(
                          transform: Matrix4.identity()..rotateY(3.14159),
                          alignment: Alignment.center,
                          child: _buildBackFace(card, accent, accentGlow),
                        )
                    : Stack(
                        children: [
                          _buildFrontFace(card, earned, accent, accentGlow, bg),
                          if (earned)
                            Positioned.fill(
                              child: Container(
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    begin: Alignment(holoValue * 4 - 2, holoValue * 4 - 2),
                                    end: Alignment(holoValue * 4 - 1, holoValue * 4 - 1),
                                    colors: [
                                      Colors.white.withOpacity(0.0),
                                      Colors.white.withOpacity(0.4),
                                      Colors.white.withOpacity(0.7),
                                      Colors.white.withOpacity(0.0),
                                    ],
                                    stops: const [0.2, 0.25, 0.28, 0.33],
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildFrontFace(Map<String, dynamic> card, bool earned, Color accent, Color accentGlow, List<Color> bg) {
    return Stack(
      children: [
        // Abstract Background
              Positioned.fill(
                child: Opacity(
                  opacity: earned ? 0.22 : 0.1,
                  child: CustomPaint(painter: CardArtPainter(color: accent, pattern: card['pattern'])),
                ),
              ),
              // Content
              Column(
                children: [
                  // Top Header
                  Container(
                    padding: widget.isDetail ? const EdgeInsets.symmetric(horizontal: 12, vertical: 10) : const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                    decoration: BoxDecoration(border: Border(bottom: BorderSide(color: accent.withOpacity(0.2)))),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(card['label'].toString().toUpperCase(), style: TextStyle(color: accent, fontSize: widget.isDetail ? 9 : 6, fontWeight: FontWeight.w900, letterSpacing: 1.0)),
                        Row(
                          children: [
                            _dot(accent, 0.5, widget.isDetail), const SizedBox(width: 2),
                            _dot(accentGlow, 1.0, widget.isDetail), const SizedBox(width: 2),
                            _dot(accent, 0.5, widget.isDetail),
                          ],
                        )
                      ],
                    ),
                  ),
                  
                  // Icon
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          width: widget.isDetail ? 56 : 40, height: widget.isDetail ? 56 : 40,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: RadialGradient(colors: [accent.withOpacity(0.8), bg.last]),
                            border: Border.all(color: accent, width: 1.5),
                            boxShadow: [BoxShadow(color: accent.withOpacity(0.5), blurRadius: 16)],
                          ),
                          child: Center(child: Text(card['icon'], style: TextStyle(fontSize: widget.isDetail ? 28 : 20))),
                        ),
                        const SizedBox(height: 4),
                        Text(card['range'].toString().toUpperCase(), style: TextStyle(color: accent, fontSize: widget.isDetail ? 10 : 7, fontWeight: FontWeight.w900, letterSpacing: 1.0)),
                      ],
                    ),
                  ),

                  // Bottom Label
                  Container(
                    decoration: BoxDecoration(
                      border: Border(top: BorderSide(color: accent.withOpacity(0.2))),
                      gradient: LinearGradient(colors: [accent.withOpacity(0.15), Colors.transparent], begin: Alignment.bottomCenter, end: Alignment.topCenter),
                    ),
                    padding: widget.isDetail ? const EdgeInsets.symmetric(horizontal: 12, vertical: 8) : const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(card['label'], style: TextStyle(color: const Color(0xFFFEFAF3), fontSize: widget.isDetail ? 13 : 9, fontWeight: FontWeight.w900)),
                        const SizedBox(height: 2),
                        Text('Beginner · ${card['rarity']} · #${card['num']}', style: TextStyle(color: const Color(0x99E6F5F1), fontSize: widget.isDetail ? 9 : 6)),
                      ],
                    ),
                  ),

              // Stats
              Container(
                padding: widget.isDetail ? const EdgeInsets.symmetric(horizontal: 12, vertical: 8) : const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: const BoxDecoration(
                  color: Color(0xFF041810),
                  borderRadius: BorderRadius.only(bottomLeft: Radius.circular(14), bottomRight: Radius.circular(14)),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _stat('PWR', '★' * (card['power'] as int), widget.isDetail, accent, accentGlow),
                    _stat('XP', '${card['xp']}', widget.isDetail, accent, accentGlow),
                    _stat('RANK', 'C', widget.isDetail, accent, accentGlow),
                  ],
                ),
              ),
            ],
          )
        ],
    );
  }

  Widget _buildBackFace(Map<String, dynamic> card, Color accent, Color accentGlow) {
    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF0A1A14), Color(0xFF060E0A)],
        ),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Background subtle lines
          Opacity(
            opacity: 0.15,
            child: CustomPaint(painter: CardArtPainter(color: accent, pattern: 'hex'), size: Size.infinite),
          ),
          // Center Emblem
          Container(
            width: widget.isDetail ? 80 : 52,
            height: widget.isDetail ? 80 : 52,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: accent.withOpacity(0.4), width: 1.5),
              gradient: RadialGradient(colors: [accentGlow.withOpacity(0.2), Colors.transparent]),
            ),
            child: Center(
              child: Text(
                card['earned'] == true ? card['icon'] : '?',
                style: TextStyle(fontSize: widget.isDetail ? 40 : 22),
              ),
            ),
          ),
          Positioned(
            bottom: widget.isDetail ? 30 : 20,
            child: Text(
              'READING CLUB',
              style: TextStyle(color: accent.withOpacity(0.6), fontSize: widget.isDetail ? 12 : 8, fontWeight: FontWeight.bold, letterSpacing: 2.0),
            ),
          )
        ],
      ),
    );
  }

  Widget _dot(Color c, double opacity, bool isDetail) {
    return Container(width: isDetail ? 4 : 3, height: isDetail ? 4 : 3, decoration: BoxDecoration(color: c.withOpacity(opacity), shape: BoxShape.circle));
  }

  Widget _stat(String label, String val, bool isDetail, Color accent, Color accentGlow) {
    return Column(
      children: [
        Text(label, style: TextStyle(color: accent.withOpacity(0.8), fontSize: isDetail ? 8 : 6, fontWeight: FontWeight.bold, letterSpacing: 1.0)),
        Text(val, style: TextStyle(color: accentGlow, fontSize: isDetail ? 11 : 8, fontWeight: FontWeight.w900)),
      ],
    );
  }
}

class CardArtPainter extends CustomPainter {
  final Color color;
  final String pattern;

  CardArtPainter({this.color = kTeal, this.pattern = 'circuit'});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.5;

    if (pattern == 'circuit') {
      _drawDashedLine(canvas, paint, const Offset(0, 30), Offset(size.width, 30));
      _drawDashedLine(canvas, paint, const Offset(0, 60), Offset(size.width, 60));
      _drawDashedLine(canvas, paint, const Offset(0, 90), Offset(size.width, 90));
      _drawDashedLine(canvas, paint, const Offset(35, 0), Offset(35, size.height));
      _drawDashedLine(canvas, paint, const Offset(70, 0), Offset(70, size.height));
      _drawDashedLine(canvas, paint, const Offset(105, 0), Offset(105, size.height));
      
      canvas.drawCircle(Offset(size.width / 2, size.height / 2), 24, paint..strokeWidth = 0.8);
      canvas.drawCircle(Offset(size.width / 2, size.height / 2), 14, paint..strokeWidth = 0.5..color = color.withOpacity(0.6));
    } else if (pattern == 'dots') {
      final fillPaint = Paint()..color = color..style = PaintingStyle.fill;
      for (int r = 0; r < 7; r++) {
        for (int c = 0; c < 6; c++) {
          canvas.drawCircle(Offset(10.0 + c * 22, 10.0 + r * 18), 2, fillPaint);
        }
      }
      canvas.drawCircle(Offset(size.width / 2, size.height / 2), 26, paint..strokeWidth = 0.7);
    } else if (pattern == 'wave') {
      final path = Path();
      for (double y in [40, 60, 80, 100, 120]) {
        path.moveTo(0, y);
        path.quadraticBezierTo(35, y - 14, 70, y);
        path.quadraticBezierTo(105, y + 14, 140, y);
      }
      canvas.drawPath(path, paint..strokeWidth = 0.8);
      canvas.drawCircle(Offset(size.width / 2, size.height / 2), 22, paint..strokeWidth = 0.7);
    } else {
      // default / fallback hex / starburst
      canvas.drawCircle(Offset(size.width / 2, size.height / 2), 18, paint..strokeWidth = 0.9);
      for (int i = 0; i < 12; i++) {
        double angle = (i / 12) * 3.14159 * 2;
        canvas.drawLine(
          Offset(size.width / 2, size.height / 2),
          Offset(size.width / 2 + 60 * 0.8 * (i % 2 == 0 ? 1 : 0.6) * (i == 0 ? 0 : 1), size.height / 2 + 60 * 0.8 * (i % 2 == 0 ? 1 : 0.6) * (i == 0 ? 0 : 1)),
          paint..strokeWidth = 0.6
        );
      }
    }
  }

  void _drawDashedLine(Canvas canvas, Paint paint, Offset p1, Offset p2) {
    double dashWidth = 4, dashSpace = 6;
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
