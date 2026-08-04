import 'package:flutter/material.dart';
import '../data/quiz_data.dart';
import '../data/chapter_schedule.dart';
import '../services/firebase_service.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'main_screen.dart' show kTeal, kTealLight, kCream, kCharcoal, kCharcoalSoft, kMuted, kBorder, kCard, kAmber, kPurple;

class QuizScreen extends StatefulWidget {
  final int chapterNum;
  final VoidCallback? onFinished;
  final VoidCallback? onMilestone;

  const QuizScreen({super.key, required this.chapterNum, this.onFinished, this.onMilestone});

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> with TickerProviderStateMixin {
  late List<QuizQuestion> _questions;
  int _currentIndex = 0;
  int? _selectedOption;
  bool _answered = false;
  int _correctCount = 0;
  bool _finished = false;

  static final Map<int, int> _savedIndex = {};
  static final Map<int, Map<int, int>> _savedAnswers = {};
  static final Map<int, int> _savedCorrect = {};

  late AnimationController _slideController;
  late Animation<Offset> _slideAnimation;
  late AnimationController _fadeController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _questions = (chapterQuizzes[widget.chapterNum] ?? []).toList();
    _currentIndex = _savedIndex[widget.chapterNum] ?? 0;
    _correctCount = _savedCorrect[widget.chapterNum] ?? 0;
    final saved = _savedAnswers[widget.chapterNum] ?? {};
    _selectedOption = saved[_currentIndex];
    _answered = _selectedOption != null;
    _slideController = AnimationController(vsync: this, duration: const Duration(milliseconds: 350));
    _slideAnimation = Tween<Offset>(begin: const Offset(1.0, 0), end: Offset.zero)
        .animate(CurvedAnimation(parent: _slideController, curve: Curves.easeOut));
    _fadeController = AnimationController(vsync: this, duration: const Duration(milliseconds: 250));
    _fadeAnimation = CurvedAnimation(parent: _fadeController, curve: Curves.easeIn);
    _slideController.forward();
    _fadeController.forward();
  }

  void _save() {
    _savedIndex[widget.chapterNum] = _currentIndex;
    _savedCorrect[widget.chapterNum] = _correctCount;
    if (_selectedOption != null) {
      _savedAnswers.putIfAbsent(widget.chapterNum, () => {})[_currentIndex] = _selectedOption!;
    }
  }

  void _clearSaved() {
    _savedIndex.remove(widget.chapterNum);
    _savedAnswers.remove(widget.chapterNum);
    _savedCorrect.remove(widget.chapterNum);
  }

  @override
  void dispose() {
    _slideController.dispose();
    _fadeController.dispose();
    super.dispose();
  }

  void _selectOption(int index) {
    if (_answered) return;
    setState(() {
      _selectedOption = index;
      _answered = true;
      if (index == _questions[_currentIndex].correctIndex) _correctCount++;
    });
    _save();
  }

  void _next() {
    if (_currentIndex < _questions.length - 1) {
      _slideController.reset();
      _fadeController.reset();
      setState(() {
        _currentIndex++;
        _selectedOption = null;
        _answered = false;
      });
      _save();
      _slideController.forward();
      _fadeController.forward();
    } else {
      _clearSaved();
      setState(() => _finished = true);
      _onFinish();
    }
  }

  void _onFinish() {
    final userId = FirebaseAuth.instance.currentUser?.uid;
    if (userId != null) {
      final xp = ChapterSchedule.earnedXP(widget.chapterNum);
      FirebaseService().completeChapterAndQuiz(userId, widget.chapterNum, xpPoints: xp);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kCream,
      body: _finished ? _buildResults() : _buildQuestion(),
    );
  }

  Widget _buildQuestion() {
    final q = _questions[_currentIndex];
    final optionLabels = ['A', 'B', 'C', 'D'];
    final total = _questions.length;

    return Column(
      children: [
        // Header
        Container(
          padding: EdgeInsets.only(
            top: MediaQuery.of(context).padding.top + 16,
            left: 20, right: 20, bottom: 20,
          ),
          decoration: const BoxDecoration(
            color: kCard,
            border: Border(bottom: BorderSide(color: kBorder)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: const Row(mainAxisSize: MainAxisSize.min, children: [
                      Icon(Icons.close, color: kMuted, size: 20),
                      SizedBox(width: 4),
                      Text('Quit', style: TextStyle(color: kMuted, fontSize: 13, fontWeight: FontWeight.w600)),
                    ]),
                  ),
                  Text(
                    '${_currentIndex + 1} / $total',
                    style: const TextStyle(color: kMuted, fontSize: 13, fontWeight: FontWeight.w600),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              // Progress bar
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: (_currentIndex + 1) / total,
                  backgroundColor: kBorder,
                  valueColor: const AlwaysStoppedAnimation<Color>(kTeal),
                  minHeight: 6,
                ),
              ),
              const SizedBox(height: 12),
              Row(children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(color: kTealLight, borderRadius: BorderRadius.circular(8)),
                  child: Text('Chapter ${widget.chapterNum}', style: const TextStyle(color: kTeal, fontSize: 11, fontWeight: FontWeight.bold)),
                ),
                const SizedBox(width: 8),
                Text('$_correctCount correct so far', style: const TextStyle(color: kMuted, fontSize: 11)),
              ]),
            ],
          ),
        ),

        // Question + options
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: SlideTransition(
              position: _slideAnimation,
              child: FadeTransition(
                opacity: _fadeAnimation,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 8),
                    Text(
                      'Question ${_currentIndex + 1}',
                      style: const TextStyle(color: kMuted, fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 0.8),
                    ),
                    const SizedBox(height: 12),
                    Text(q.question, style: const TextStyle(color: kCharcoal, fontSize: 18, fontWeight: FontWeight.w800, height: 1.4)),
                    const SizedBox(height: 28),
                    ...List.generate(q.options.length, (i) => _buildOption(i, q, optionLabels[i])),
                    if (_answered && q.explanation.isNotEmpty) ...[
                      const SizedBox(height: 20),
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF0F9F6),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: kTeal.withOpacity(0.3)),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(Icons.lightbulb_outline, color: kTeal, size: 18),
                            const SizedBox(width: 10),
                            Expanded(child: Text(q.explanation, style: const TextStyle(color: kCharcoal, fontSize: 13, height: 1.5))),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),

        // Next / Done button
        if (_answered)
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
              child: GestureDetector(
                onTap: _next,
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  decoration: BoxDecoration(
                    color: kTeal,
                    borderRadius: BorderRadius.circular(14),
                    boxShadow: [BoxShadow(color: kTeal.withOpacity(0.35), blurRadius: 16, offset: const Offset(0, 6))],
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    _currentIndex < _questions.length - 1 ? 'Next Question →' : 'Finish Quiz',
                    style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildOption(int index, QuizQuestion q, String label) {
    Color bg = kCard;
    Color border = kBorder;
    Color textColor = kCharcoal;
    Color labelBg = kCream;
    Color labelColor = kMuted;

    if (_answered) {
      if (index == q.correctIndex) {
        bg = const Color(0xFFE6F7F2);
        border = kTeal;
        textColor = kTeal;
        labelBg = kTeal;
        labelColor = Colors.white;
      } else if (index == _selectedOption) {
        bg = const Color(0xFFFFF0F0);
        border = Colors.red.shade300;
        textColor = Colors.red.shade700;
        labelBg = Colors.red.shade300;
        labelColor = Colors.white;
      }
    } else if (_selectedOption == index) {
      bg = kTealLight;
      border = kTeal;
    }

    return GestureDetector(
      onTap: () => _selectOption(index),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: border, width: 1.5),
        ),
        child: Row(
          children: [
            Container(
              width: 32, height: 32,
              alignment: Alignment.center,
              decoration: BoxDecoration(color: labelBg, borderRadius: BorderRadius.circular(8)),
              child: Text(label, style: TextStyle(color: labelColor, fontWeight: FontWeight.bold, fontSize: 13)),
            ),
            const SizedBox(width: 14),
            Expanded(child: Text(q.options[index], style: TextStyle(color: textColor, fontSize: 14, fontWeight: FontWeight.w500, height: 1.4))),
            if (_answered && index == q.correctIndex)
              const Icon(Icons.check_circle, color: kTeal, size: 20),
            if (_answered && index == _selectedOption && index != q.correctIndex)
              Icon(Icons.cancel, color: Colors.red.shade400, size: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildResults() {
    final int total = _questions.length;
    final int xp = ChapterSchedule.earnedXP(widget.chapterNum);
    String xpLabel;
    if (xp == 100) xpLabel = '🎯 Saturday Bonus!';
    else if (xp == 80) xpLabel = '🌤 Sunday Bonus!';
    else if (xp == 60) xpLabel = '📅 Monday Bonus!';
    else xpLabel = 'Chapter Complete';
    final bool isMilestone = widget.chapterNum % 3 == 0;
    final double percent = _correctCount / total;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Score circle
            Container(
              width: 120, height: 120,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: percent >= 0.7 ? kTealLight : const Color(0xFFFFF3E0),
                boxShadow: [BoxShadow(
                  color: (percent >= 0.7 ? kTeal : kAmber).withOpacity(0.4),
                  blurRadius: 30, spreadRadius: 4,
                )],
              ),
              child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                Text('$_correctCount/$total', style: TextStyle(
                  color: percent >= 0.7 ? kTeal : kAmber,
                  fontSize: 28, fontWeight: FontWeight.w900,
                )),
                Text('correct', style: TextStyle(color: percent >= 0.7 ? kTeal : kAmber, fontSize: 12)),
              ]),
            ),
            const SizedBox(height: 24),
            Text(
              percent == 1.0 ? '🏆 Perfect Score!' : percent >= 0.7 ? '🎉 Well Done!' : '📚 Keep Practicing!',
              style: const TextStyle(color: kCharcoal, fontSize: 22, fontWeight: FontWeight.w900),
            ),
            const SizedBox(height: 8),
            Text(
              'Chapter ${widget.chapterNum} Quiz Complete',
              style: const TextStyle(color: kMuted, fontSize: 14),
            ),
            const SizedBox(height: 28),

            // XP breakdown
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: kCard,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: kBorder),
              ),
              child: Column(children: [
                _scoreRow(xpLabel, '+$xp XP', xp == 100 ? kTeal : xp >= 60 ? kAmber : kCharcoal),
                const Padding(padding: EdgeInsets.symmetric(vertical: 12), child: Divider(color: kBorder)),
                _scoreRow('Total Gained 🔥', '+$xp XP', kTeal, large: true),
              ]),
            ),
            const SizedBox(height: 32),

            // Action button
            GestureDetector(
              onTap: () {
                Navigator.pop(context);
                if (isMilestone && widget.onMilestone != null) {
                  widget.onMilestone!();
                } else if (widget.onFinished != null) {
                  widget.onFinished!();
                }
              },
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 16),
                decoration: BoxDecoration(
                  color: kTeal,
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: [BoxShadow(color: kTeal.withOpacity(0.35), blurRadius: 16, offset: const Offset(0, 6))],
                ),
                alignment: Alignment.center,
                child: Text(
                  isMilestone ? '🎴 Claim Your Card!' : 'Awesome!',
                  style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _scoreRow(String label, String value, Color color, {bool large = false}) {
    return Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
      Text(label, style: TextStyle(color: large ? color : kCharcoalSoft, fontSize: large ? 15 : 13, fontWeight: large ? FontWeight.w900 : FontWeight.w600)),
      Text(value, style: TextStyle(color: color, fontSize: large ? 18 : 14, fontWeight: FontWeight.w900)),
    ]);
  }
}
