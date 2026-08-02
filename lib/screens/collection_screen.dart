import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/firebase_service.dart';
import 'main_screen.dart' show kTeal, kTealLight, kAmber, kPurple;
import '../data/cards_data.dart' hide kTeal, kTealLight, kAmber, kPurple;

class CollectionScreen extends StatefulWidget {
  const CollectionScreen({super.key});

  @override
  State<CollectionScreen> createState() => _CollectionScreenState();
}

class _CollectionScreenState extends State<CollectionScreen> {
  int _selectedTabIndex = 0; // 0 for Cards, 1 for Badges
  int? _selectedIndex;

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return const Scaffold(backgroundColor: Color(0xFF0D0F0E), body: Center(child: Text("Not signed in")));

    return StreamBuilder<Map<String, dynamic>?>(
      stream: FirebaseService().userStream(user.uid),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const Scaffold(backgroundColor: Color(0xFF0D0F0E), body: Center(child: CircularProgressIndicator()));
        
        final int userCards = snapshot.data!['cards'] ?? 0;
        final List<Map<String, dynamic>> dynamicCards = milestoneCards.asMap().entries.map((entry) {
          int index = entry.key;
          Map<String, dynamic> c = Map.from(entry.value);
          c['earned'] = index < userCards;
          return c;
        }).toList();

        final earnedCardsList = dynamicCards.where((c) => c['earned'] == true).toList();
        final earnedCount = earnedCardsList.length;

        return Scaffold(
          backgroundColor: const Color(0xFF0D0F0E),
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
                          Text('$earnedCount of 6 cards earned', style: const TextStyle(color: Color(0xFF666666), fontSize: 12)),
                        ],
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: kAmber.withOpacity(0.13),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: kAmber.withOpacity(0.27)),
                        ),
                        child: Text('$earnedCount / 6 ★', style: const TextStyle(color: kAmber, fontSize: 11, fontWeight: FontWeight.bold)),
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
                      widthFactor: earnedCount / 6,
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
            if (_selectedIndex != null && _selectedIndex! < earnedCount)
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
                      child: TradingCardWidget(card: earnedCardsList[_selectedIndex!], isDetail: true),
                    ),
                    const SizedBox(height: 16),
                    Column(
                      children: [
                        Text('${earnedCardsList[_selectedIndex!]['rarity'].toString().toUpperCase()} CARD', style: TextStyle(color: earnedCardsList[_selectedIndex!]['rarityColor'], fontSize: 11, fontWeight: FontWeight.w900, letterSpacing: 2.0)),
                        const SizedBox(height: 2),
                        Text(earnedCardsList[_selectedIndex!]['label'], style: const TextStyle(color: Color(0xFFFEFAF3), fontSize: 13, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 2),
                        Text('Earned by completing ${earnedCardsList[_selectedIndex!]['range']}', style: const TextStyle(color: Color(0xFF666666), fontSize: 11)),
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
                    itemCount: earnedCount,
                    itemBuilder: (context, index) {
                      return GestureDetector(
                        onTap: () => setState(() {
                          if (_selectedIndex == index) {
                            _selectedIndex = null;
                          } else {
                            _selectedIndex = index;
                          }
                        }),
                        child: TradingCardWidget(card: earnedCardsList[index]),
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
                        const Text('🎁', style: TextStyle(fontSize: 20)),
                        const SizedBox(width: 12),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Next Milestone', style: TextStyle(color: kTeal, fontSize: 12, fontWeight: FontWeight.bold)),
                            const SizedBox(height: 2),
                            Text('Keep reading to unlock a mystery card!', style: TextStyle(color: kTeal.withOpacity(0.6), fontSize: 11)),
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
      },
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
    double scale = widget.isDetail ? 1.4 : 1.0;
    
    return Stack(
      children: [
        // Art area (Background)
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
              padding: EdgeInsets.symmetric(horizontal: 8 * scale, vertical: 6 * scale),
              decoration: BoxDecoration(border: Border(bottom: BorderSide(color: earned ? accent.withOpacity(0.27) : const Color(0x44333333)))),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('HFJ', style: TextStyle(color: earned ? accent : const Color(0xFF555555), fontSize: 7 * scale, fontWeight: FontWeight.w900, letterSpacing: 1.5)),
                  Text('#${card['num']}', style: TextStyle(color: earned ? accent.withOpacity(0.73) : const Color(0xFF444444), fontSize: 7 * scale, fontWeight: FontWeight.bold)),
                ],
              ),
            ),
            
            // Icon
            Expanded(
              child: Stack(
                alignment: Alignment.center,
                children: [
                  // Corner runes
                  Positioned(top: 4 * scale, left: 6 * scale, child: Text('◈', style: TextStyle(color: earned ? accent.withOpacity(0.47) : const Color(0xFF333333), fontSize: 8 * scale))),
                  Positioned(top: 4 * scale, right: 6 * scale, child: Text('◈', style: TextStyle(color: earned ? accent.withOpacity(0.47) : const Color(0xFF333333), fontSize: 8 * scale))),
                  Positioned(bottom: 4 * scale, left: 6 * scale, child: Text('◇', style: TextStyle(color: earned ? accent.withOpacity(0.33) : const Color(0xFF2A2A2A), fontSize: 8 * scale))),
                  Positioned(bottom: 4 * scale, right: 6 * scale, child: Text('◇', style: TextStyle(color: earned ? accent.withOpacity(0.33) : const Color(0xFF2A2A2A), fontSize: 8 * scale))),

                  Container(
                    width: 38 * scale, height: 38 * scale,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(colors: [earned ? accentGlow.withOpacity(0.27) : const Color(0xFF222222), earned ? bg.last : const Color(0xFF222222)]),
                      border: Border.all(color: earned ? accent : const Color(0xFF333333), width: 1.5),
                      boxShadow: earned ? [BoxShadow(color: accentGlow.withOpacity(0.4), blurRadius: 12)] : null,
                    ),
                    child: Center(
                      child: earned 
                          ? Text(card['icon'], style: TextStyle(fontSize: 20 * scale))
                          : Icon(Icons.lock_outline, size: 14 * scale, color: const Color(0xFF444444)),
                    ),
                  ),
                ],
              ),
            ),

            // Name plate
            Container(
              decoration: BoxDecoration(
                border: Border(top: BorderSide(color: earned ? accent.withOpacity(0.2) : const Color(0x33333333))),
                color: earned ? bg.last.withOpacity(0.8) : const Color(0xFF111111),
              ),
              padding: EdgeInsets.symmetric(horizontal: 8 * scale, vertical: 4 * scale),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          card['label'], 
                          style: TextStyle(color: earned ? const Color(0xFFFEFAF3) : const Color(0xFF444444), fontSize: 9 * scale, fontWeight: FontWeight.w900, height: 1.1),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Container(
                        padding: EdgeInsets.symmetric(horizontal: 4 * scale, vertical: 2 * scale),
                        decoration: BoxDecoration(
                          color: earned ? (card['rarityColor'] as Color).withOpacity(0.2) : const Color(0xFF222222),
                          borderRadius: BorderRadius.circular(2 * scale),
                        ),
                        child: Text(
                          card['rarity'],
                          style: TextStyle(color: earned ? card['rarityColor'] : const Color(0xFF444444), fontSize: 7 * scale, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(card['range'], style: TextStyle(color: earned ? accent.withOpacity(0.6) : const Color(0xFF333333), fontSize: 7 * scale)),
                ],
              ),
            ),

            // Stats
            Container(
              padding: EdgeInsets.symmetric(horizontal: 8 * scale, vertical: 4 * scale),
              decoration: BoxDecoration(
                color: earned ? Colors.black.withOpacity(0.4) : const Color(0xFF0A0A0A),
                borderRadius: const BorderRadius.only(bottomLeft: Radius.circular(12), bottomRight: Radius.circular(12)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: List.generate(5, (index) => Text('★', style: TextStyle(color: index < card['power'] ? accent : accent.withOpacity(0.2), fontSize: 7 * scale))),
                  ),
                  Text(earned ? '${card['xp']} XP' : '?? XP', style: TextStyle(color: earned ? accent : const Color(0xFF333333), fontSize: 7 * scale, fontWeight: FontWeight.w900)),
                ],
              ),
            ),
          ],
        )
      ],
    );
  }

  Widget _buildBackFace(Map<String, dynamic> card, Color accent, Color accentGlow) {
    double scale = widget.isDetail ? 1.4 : 1.0;
    bool earned = card['earned'] ?? false;
    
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
          // Background pattern
          Positioned.fill(
            child: Opacity(
              opacity: 0.18,
              child: CustomPaint(painter: CardArtPainter(color: earned ? accent : const Color(0xFF333333), pattern: 'hex')),
            ),
          ),
          
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Center Emblem
              Container(
                width: 52 * scale,
                height: 52 * scale,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: earned ? accent.withOpacity(0.4) : const Color(0x662A2A2A), width: 1.5),
                  gradient: earned ? RadialGradient(colors: [accentGlow.withOpacity(0.2), Colors.transparent]) : null,
                  color: earned ? null : const Color(0xFF111111),
                ),
                child: Center(
                  child: Text(
                    earned ? card['icon'] : '?',
                    style: TextStyle(fontSize: 22 * scale, shadows: earned ? [Shadow(color: accentGlow, blurRadius: 8)] : null),
                  ),
                ),
              ),
              SizedBox(height: 8 * scale),
              Text(
                'HEAD FIRST JAVA',
                style: TextStyle(color: earned ? accent.withOpacity(0.6) : const Color(0xFF333333), fontSize: 8 * scale, fontWeight: FontWeight.w900, letterSpacing: 2.0),
              ),
            ],
          ),
          
          // Corner pips
          Positioned(top: 8 * scale, left: 8 * scale, child: Text('◆', style: TextStyle(color: earned ? accent.withOpacity(0.4) : const Color(0xFF222222), fontSize: 9 * scale))),
          Positioned(top: 8 * scale, right: 8 * scale, child: Text('◆', style: TextStyle(color: earned ? accent.withOpacity(0.4) : const Color(0xFF222222), fontSize: 9 * scale))),
          Positioned(bottom: 8 * scale, left: 8 * scale, child: Text('◆', style: TextStyle(color: earned ? accent.withOpacity(0.4) : const Color(0xFF222222), fontSize: 9 * scale))),
          Positioned(bottom: 8 * scale, right: 8 * scale, child: Text('◆', style: TextStyle(color: earned ? accent.withOpacity(0.4) : const Color(0xFF222222), fontSize: 9 * scale))),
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
