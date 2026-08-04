import 'package:flutter/material.dart';
import 'dart:math' as math;
import 'package:firebase_auth/firebase_auth.dart';
import '../services/firebase_service.dart';
import 'main_screen.dart'; // for colors
import '../data/chapters_data.dart';
import 'settings_screen.dart';

class ProfileScreen extends StatefulWidget {
  final VoidCallback? onViewCards;
  const ProfileScreen({super.key, this.onViewCards});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  String tab = 'me'; // 'me' or 'rank'

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kCream,
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Container(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 8),
              color: kCard,
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Profile & Ranking', style: TextStyle(color: kCharcoal, fontSize: 18, fontWeight: FontWeight.bold)),
                      GestureDetector(
                        onTap: () {
                          Navigator.push(context, MaterialPageRoute(builder: (_) => const SettingsScreen()));
                        },
                        child: Container(
                          width: 32, height: 32,
                          decoration: BoxDecoration(color: kCream, borderRadius: BorderRadius.circular(8)),
                          child: const Icon(Icons.settings_outlined, color: kCharcoalSoft, size: 18),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  // Tabs
                  Container(
                    decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: kBorder))),
                    child: Row(
                      children: [
                        _buildTab('My Progress', 'me'),
                        _buildTab('Club Ranking', 'rank'),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // Content
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: tab == 'me' ? _buildMyProgress() : const RankingTab(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTab(String label, String value) {
    final active = tab == value;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => tab = value),
        behavior: HitTestBehavior.opaque,
        child: Container(
          padding: const EdgeInsets.only(bottom: 8),
          decoration: BoxDecoration(
            border: Border(bottom: BorderSide(color: active ? kTeal : Colors.transparent, width: 2)),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: TextStyle(color: active ? kTeal : kMuted, fontSize: 14, fontWeight: FontWeight.w600),
          ),
        ),
      ),
    );
  }
  Widget _buildMyProgress() {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return const SizedBox();

    return StreamBuilder<Map<String, dynamic>?>(
      stream: FirebaseService().userStream(user.uid),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
        
        final data = snapshot.data!;
        final name = data['name'] ?? 'Reader';
        final email = user.email ?? 'No email';
        final av = name.split(' ').map((e) => e.isNotEmpty ? e.substring(0,1) : '').take(2).join('').toUpperCase();
        final streak = data['streak'] ?? 0;
        final chapters = data['books'] ?? 0;
        final cards = data['cards'] ?? 0;
        final rank = data['rank'] ?? 0;
        bool certEarned = chapters >= 18; // set to true to test the earned state

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Profile Info Row
            Row(
              children: [
                Container(
                  width: 56, height: 56,
                  decoration: BoxDecoration(
                    color: kTealLight,
                    shape: BoxShape.circle,
                    border: Border.all(color: kTeal, width: 2),
                  ),
                  alignment: Alignment.center,
                  child: Text(av.isEmpty ? '?' : av, style: const TextStyle(color: kTeal, fontSize: 20, fontWeight: FontWeight.bold)),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(name, style: const TextStyle(color: kCharcoal, fontSize: 16, fontWeight: FontWeight.bold)),
                      Text(email, style: const TextStyle(color: kMuted, fontSize: 12)),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(color: kAmberLight, borderRadius: BorderRadius.circular(20)),
                  child: Row(
                    children: [
                      const Text('🔥 ', style: TextStyle(fontSize: 16)),
                      Text('$streak', style: const TextStyle(color: kAmber, fontSize: 14, fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Stats Row
            Container(
              decoration: BoxDecoration(
                color: kCard,
                border: Border.all(color: kBorder),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  _buildStatBox('Chapters', '$chapters', kTeal, false),
                  _buildStatBox('XP', '${data['xp'] ?? 0}', kPurple, true),
                  _buildStatBox('Cards', '$cards', kAmber, true),
                  _buildStatBox('Rank', '#$rank', kTeal, true),
                ],
              ),
            ),
        const SizedBox(height: 16),

        // Creative Certificate Card
        Container(
          height: 140,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: certEarned ? kTeal.withOpacity(0.55) : kBorder, width: 1.5),
            gradient: certEarned
                ? const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFF0A2A1E), Color(0xFF0D3526), Color(0xFF0A2A1E)])
                : const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFF141414), Color(0xFF1C1C1E)]),
          ),
          child: Stack(
            children: [
              // Filigree placeholder (would use custom painter for full accuracy)
              Positioned.fill(
                child: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Container(
                    decoration: BoxDecoration(
                      border: Border.all(color: certEarned ? kTeal.withOpacity(0.18) : kMuted.withOpacity(0.07), width: 0.8),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(6.0),
                      child: Container(
                        decoration: BoxDecoration(
                          border: Border.all(color: certEarned ? kTeal.withOpacity(0.18) : kMuted.withOpacity(0.07), width: 0.4),
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
                  ),
                ),
              ),

              if (!certEarned)
                Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 40, height: 40,
                        decoration: BoxDecoration(color: const Color(0xFF282828), shape: BoxShape.circle, border: Border.all(color: kBorder, width: 1.5)),
                        child: const Icon(Icons.lock_outline, color: kMuted, size: 16),
                      ),
                      const SizedBox(height: 8),
                      const Text('Certificate Locked', style: TextStyle(color: Color(0xFF888888), fontSize: 12, fontWeight: FontWeight.bold)),
                      const Text('Complete all 18 chapters to earn', style: TextStyle(color: Color(0xFF555555), fontSize: 10)),
                      const SizedBox(height: 6),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 80, height: 6,
                            decoration: BoxDecoration(color: const Color(0xFF2A2A2A), borderRadius: BorderRadius.circular(3)),
                            alignment: Alignment.centerLeft,
                            child: Container(width: (80 * (chapters / 18)).toDouble(), height: 6, decoration: BoxDecoration(color: kTeal, borderRadius: BorderRadius.circular(3))),
                          ),
                          const SizedBox(width: 6),
                          Text('$chapters / 18', style: const TextStyle(color: kMuted, fontSize: 9, fontWeight: FontWeight.bold)),
                        ],
                      )
                    ],
                  ),
                ),
              
              if (certEarned)
                Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 44, height: 44,
                        decoration: const BoxDecoration(shape: BoxShape.circle, gradient: SweepGradient(colors: [kAmber, kTeal, kAmber, kTeal, kAmber])),
                        padding: const EdgeInsets.all(2),
                        child: Container(
                          decoration: const BoxDecoration(color: Color(0xFF0A2A1E), shape: BoxShape.circle),
                          child: const Icon(Icons.star, color: kAmber, size: 18),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text('Certificate of Completion'.toUpperCase(), style: TextStyle(color: kTeal.withOpacity(0.99), fontSize: 8, fontWeight: FontWeight.w900, letterSpacing: 2)),
                      const Text('Head First Java', style: TextStyle(color: Color(0xFFF2EDE5), fontSize: 15, fontWeight: FontWeight.w900)),
                      Text('Reading Club · All 18 Chapters', style: TextStyle(color: kAmber.withOpacity(0.8), fontSize: 10)),
                      const SizedBox(height: 4),
                      Text(name, style: const TextStyle(color: Color(0xCCF2EDE5), fontSize: 11, fontWeight: FontWeight.w600)),
                      const Text('يلا نقرا تكنيكال · 2026', style: TextStyle(color: kMuted, fontSize: 9)),
                    ],
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Current Book Progress
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(color: kCard, borderRadius: BorderRadius.circular(12), border: Border.all(color: kBorder)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Head First Java', style: TextStyle(color: kCharcoal, fontSize: 14, fontWeight: FontWeight.w600)),
                  Text('$chapters / 18 ch', style: const TextStyle(color: kTeal, fontSize: 12, fontWeight: FontWeight.w600)),
                ],
              ),
              const SizedBox(height: 8),
              Container(
                height: 8,
                decoration: BoxDecoration(color: kBorder, borderRadius: BorderRadius.circular(4)),
                alignment: Alignment.centerLeft,
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    return Container(width: (constraints.maxWidth * (chapters / 18)).toDouble(), height: 8, decoration: BoxDecoration(color: kTeal, borderRadius: BorderRadius.circular(4)));
                  }
                ),
              ),
              const SizedBox(height: 6),
              Text(
                chapters >= 18 ? 'Completed all chapters!' : 'Currently on Ch ${chapters + 1} · ${headFirstJavaChapters[chapters < 18 ? chapters : 17].title}', 
                style: const TextStyle(color: kMuted, fontSize: 12)
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Recent Cards Preview
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('RECENT CARDS', style: TextStyle(color: kMuted, fontSize: 12, fontWeight: FontWeight.w600, letterSpacing: 0.5)),
            GestureDetector(
              onTap: widget.onViewCards,
              child: const Text('View all', style: TextStyle(color: kTeal, fontSize: 12, fontWeight: FontWeight.w500)),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            AnimatedRecentCard(icon: '☕', ch: '1–3', earned: cards > 0),
            const SizedBox(width: 8),
            AnimatedRecentCard(icon: '🔭', ch: '4–6', earned: cards > 1),
            const SizedBox(width: 8),
            AnimatedRecentCard(icon: '🧬', ch: '7–9', earned: cards > 2),
          ],
        ),
      ],
    );
      },
    );
  }

  Widget _buildStatBox(String label, String value, Color color, bool showBorder) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(border: showBorder ? const Border(left: BorderSide(color: kBorder)) : null),
        child: Column(
          children: [
            Text(value, style: TextStyle(color: color, fontSize: 20, fontWeight: FontWeight.bold)),
            Text(label, style: const TextStyle(color: kMuted, fontSize: 12)),
          ],
        ),
      ),
    );
  }

  // Removed _buildMiniCard to replace with AnimatedRecentCard
}

class AnimatedRecentCard extends StatefulWidget {
  final String icon;
  final String ch;
  final bool earned;

  const AnimatedRecentCard({super.key, required this.icon, required this.ch, required this.earned});

  @override
  State<AnimatedRecentCard> createState() => _AnimatedRecentCardState();
}

class _AnimatedRecentCardState extends State<AnimatedRecentCard> with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(vsync: this, duration: const Duration(seconds: 2));
    if (widget.earned) {
      _pulseController.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: AnimatedBuilder(
        animation: _pulseController,
        builder: (context, child) {
          double pulse = _pulseController.value;
          return Container(
            decoration: BoxDecoration(
              color: kCard,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: widget.earned ? Color.lerp(kAmber, const Color(0xFFF5D060), pulse)! : kBorder),
              boxShadow: widget.earned
                  ? [BoxShadow(color: kAmber.withOpacity(0.2 + (0.5 * pulse)), blurRadius: 15 * pulse)]
                  : null,
            ),
            child: Opacity(
              opacity: widget.earned ? 1.0 : 0.55,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    height: 48,
                    decoration: BoxDecoration(color: widget.earned ? kAmberLight : const Color(0xFFF5F3EE), borderRadius: const BorderRadius.vertical(top: Radius.circular(11))),
                    alignment: Alignment.center,
                    child: widget.earned ? Text(widget.icon, style: const TextStyle(fontSize: 20)) : const Icon(Icons.lock_outline, size: 14, color: kMuted),
                  ),
                  Container(
                    padding: const EdgeInsets.all(8),
                    child: Column(
                      children: [
                        Text('CH', style: TextStyle(color: widget.earned ? kTeal : kMuted, fontSize: 9, fontWeight: FontWeight.w900)),
                        Text(widget.ch, style: TextStyle(color: widget.earned ? kTeal : kMuted, fontSize: 11, fontWeight: FontWeight.w900)),
                      ],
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

class RankingTab extends StatefulWidget {
  const RankingTab({super.key});

  @override
  State<RankingTab> createState() => _RankingTabState();
}

class _RankingTabState extends State<RankingTab> {
  List<Map<String, dynamic>> leaders = [];

  @override
  void initState() {
    super.initState();
    FirebaseService().leadersStream.listen((data) {
      if (mounted) {
        final currentUserId = FirebaseAuth.instance.currentUser?.uid;
        
        // Ensure data is sorted by xp descending (it should be from the stream, but just in case)
        data.sort((a, b) => (b['xp'] ?? 0).compareTo(a['xp'] ?? 0));
        
        // Map to expected format and inject calculated values
        List<Map<String, dynamic>> processed = [];
        for (int i = 0; i < data.length; i++) {
          final doc = data[i];
          final name = doc['name'] ?? 'Reader';
          final av = name.split(' ').map((e) => e.isNotEmpty ? e[0] : '').take(2).join('').toUpperCase();
          processed.add({
            'id': doc['id'],
            'name': name,
            'av': av.isEmpty ? '?' : av,
            'xp': doc['xp'] ?? 0,
            'streak': doc['streak'] ?? 0,
            'cards': doc['cards'] ?? 0,
            'rank': i + 1,
            'me': doc['id'] == currentUserId,
          });
        }
        
        setState(() {
          leaders = processed;
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    if (leaders.isEmpty) return const SizedBox();
    
    // Ensure we have at least 3 elements for the podium safely
    final safeLeaders = List<Map<String, dynamic>>.from(leaders);
    while (safeLeaders.length < 3) {
      safeLeaders.add({'name': 'TBD', 'xp': 0, 'av': '?', 'rank': safeLeaders.length + 1, 'streak': 0, 'cards': 0, 'me': false});
    }
    
    final List<Color> rc = [const Color(0xFFE8B84B), const Color(0xFFB2C8DC), const Color(0xFFC8966A)];
    final int maxXp = leaders.fold<int>(1, (m, u) => math.max(m, (u['xp'] ?? 0) as int));
    const months = ['', 'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    final now = DateTime.now();

    return Column(
      children: [
        // Podium
        Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0x471A6B58)),
            gradient: const LinearGradient(
              begin: Alignment.topLeft, end: Alignment.bottomRight,
              colors: [Color(0xFF06180F), Color(0xFF0A2418), Color(0xFF071810)]
            ),
          ),
          child: Column(
            children: [
              // Header
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 20, 16, 12),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('CLUB RANKING', style: TextStyle(color: kTeal.withOpacity(0.77), fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 1.5)),
                        const Text('Leaderboard', style: TextStyle(color: Color(0xFFF2EDE5), fontSize: 17, fontWeight: FontWeight.w900)),
                      ],
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(color: kTeal.withOpacity(0.18), borderRadius: BorderRadius.circular(12), border: Border.all(color: kTeal.withOpacity(0.3))),
                      child: Text('${months[now.month]} ${now.year}', style: const TextStyle(color: kTeal, fontSize: 10, fontWeight: FontWeight.bold)),
                    ),
                  ],
                ),
              ),
              
              // Podium Columns
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _buildPodiumCol(safeLeaders[1], rc[1], 52, 44, '🥈', false),
                    const SizedBox(width: 8),
                    _buildPodiumCol(safeLeaders[0], rc[0], 72, 54, '👑', true),
                    const SizedBox(width: 8),
                    _buildPodiumCol(safeLeaders[2], rc[2], 38, 40, '🥉', false),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Leaderboard Cards
        if (safeLeaders.length > 3)
          Column(
            children: safeLeaders.sublist(3).map((u) {
              bool isMe = u['me'] == true;
              double pct = maxXp > 0 ? ((u['xp'] ?? 0) as int) / maxXp : 0.0;
              return Container(
                margin: EdgeInsets.only(bottom: u['rank'] == safeLeaders.length ? 0 : 10),
                decoration: BoxDecoration(
                  color: kCard,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: isMe ? kTeal : kBorder),
                ),
                child: Stack(
                  children: [
                    // XP Strip
                    Positioned(
                      left: 0, top: 0, bottom: 0,
                      child: LayoutBuilder(
                        builder: (context, constraints) {
                          // The stack's width is the screen width minus padding, but Positioned doesn't give us that context easily.
                          // It's safer to use a fractional width container or just compute it:
                          return Container(width: MediaQuery.of(context).size.width * pct, color: isMe ? kTeal.withOpacity(0.08) : kBorder.withOpacity(0.5));
                        }
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      child: Row(
                        children: [
                          SizedBox(width: 34, child: FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft, child: Text('#${u['rank']}', style: TextStyle(color: isMe ? kTeal : kMuted, fontSize: 11, fontWeight: FontWeight.w900)))),
                          const SizedBox(width: 12),
                          Container(
                            width: 36, height: 36,
                            decoration: BoxDecoration(
                              color: isMe ? kTealLight : kMuted.withOpacity(0.14),
                              shape: BoxShape.circle,
                              border: Border.all(color: isMe ? kTeal : kBorder, width: 1.5),
                            ),
                            alignment: Alignment.center,
                            child: Text(u['av'], style: TextStyle(color: isMe ? kTeal : kCharcoalSoft, fontSize: 11, fontWeight: FontWeight.w900)),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Text(u['name'], style: TextStyle(color: isMe ? kTeal : kCharcoal, fontSize: 13, fontWeight: FontWeight.bold)),
                                    if (isMe) ...[
                                      const SizedBox(width: 6),
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                        decoration: BoxDecoration(color: kTeal, borderRadius: BorderRadius.circular(10)),
                                        child: const Text('YOU', style: TextStyle(color: Colors.white, fontSize: 8, fontWeight: FontWeight.w900)),
                                      ),
                                    ],
                                  ],
                                ),
                                const SizedBox(height: 4),
                                LayoutBuilder(
                                  builder: (context, constraints) {
                                    return Container(
                                      height: 3,
                                      decoration: BoxDecoration(color: kBorder.withOpacity(0.8), borderRadius: BorderRadius.circular(1.5)),
                                      alignment: Alignment.centerLeft,
                                      child: Container(width: constraints.maxWidth * pct, height: 3, decoration: BoxDecoration(color: isMe ? kTeal : kMuted.withOpacity(0.55), borderRadius: BorderRadius.circular(1.5))),
                                    );
                                  }
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text('${u['xp']}', style: TextStyle(color: isMe ? kTeal : kCharcoal, fontSize: 13, fontWeight: FontWeight.w900)),
                              Row(
                                children: [
                                  Text('🔥${u['streak']}', style: const TextStyle(color: kMuted, fontSize: 10)),
                                  if (u['cards'] > 0) ...[
                                    const SizedBox(width: 6),
                                    Text('★${u['cards']}', style: const TextStyle(color: kAmber, fontSize: 10)),
                                  ],
                                ],
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
      ],
    );
  }

  Widget _buildPodiumCol(Map<String, dynamic> u, Color c, double bH, double avS, String medal, bool isWin) {
    return SizedBox(
      width: isWin ? 96 : 80,
      child: Column(
        children: [
          Text(medal, style: TextStyle(fontSize: isWin ? 20 : 16)),
          const SizedBox(height: 4),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(color: c.withOpacity(0.15), border: Border.all(color: c.withOpacity(0.28)), borderRadius: BorderRadius.circular(12)),
            child: Text('${u['xp']} XP', style: TextStyle(color: c, fontSize: 9, fontWeight: FontWeight.w900)),
          ),
          const SizedBox(height: 8),
          Container(
            width: avS, height: avS,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: c, width: 2),
              gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [c.withOpacity(0.28), c.withOpacity(0.1)]),
              boxShadow: [BoxShadow(color: c.withOpacity(0.66), blurRadius: isWin ? 18 : 10)],
            ),
            alignment: Alignment.center,
            child: Text(u['av'], style: TextStyle(color: c, fontSize: isWin ? 15 : 12, fontWeight: FontWeight.w900)),
          ),
          const SizedBox(height: 6),
          Text(u['name'], style: TextStyle(color: isWin ? const Color(0xFFF2EDE5) : const Color(0x77F2EDE5), fontSize: isWin ? 11 : 9, fontWeight: FontWeight.bold), maxLines: 1, overflow: TextOverflow.ellipsis),
          const SizedBox(height: 8),
          Container(
            height: bH,
            decoration: BoxDecoration(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
              border: Border.all(color: c.withOpacity(0.3)),
              gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [c.withOpacity(0.2), c.withOpacity(0.08)]),
            ),
            alignment: Alignment.center,
            child: Text('${u['rank']}', style: TextStyle(color: c.withOpacity(0.99), fontSize: isWin ? 18 : 14, fontWeight: FontWeight.w900)),
          ),
        ],
      ),
    );
  }
}
