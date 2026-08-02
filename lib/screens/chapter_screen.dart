import 'package:flutter/material.dart';
import 'main_screen.dart' show kTeal, kTealLight, kCream, kCharcoal, kCharcoalSoft, kMuted, kBorder, kCard, kAmber;

import 'package:firebase_auth/firebase_auth.dart';
import '../services/firebase_service.dart';
import '../data/chapters_data.dart';

class ChapterScreen extends StatefulWidget {
  final int? chapterNum;
  final VoidCallback? onBack;
  final VoidCallback? onMilestone;
  
  const ChapterScreen({super.key, this.chapterNum, this.onBack, this.onMilestone});

  @override
  State<ChapterScreen> createState() => _ChapterScreenState();
}

class _ChapterScreenState extends State<ChapterScreen> {
  final userId = FirebaseAuth.instance.currentUser?.uid;

  @override
  Widget build(BuildContext context) {
    final chapterNum = widget.chapterNum ?? ModalRoute.of(context)?.settings.arguments as int? ?? 4;
    final chapterData = headFirstJavaChapters[chapterNum - 1];

    if (userId == null) return const Scaffold(body: Center(child: Text("Not signed in")));
    return StreamBuilder<Map<String, dynamic>?>(
      stream: FirebaseService().userStream(userId!),
      builder: (context, userSnapshot) {
        if (!userSnapshot.hasData) return const Scaffold(body: Center(child: CircularProgressIndicator()));
        final currentBooks = userSnapshot.data!['books'] ?? 0;
        final isCompleted = chapterNum <= currentBooks;

        return StreamBuilder<List<Map<String, dynamic>>>(
          stream: FirebaseService().exercisesStream(userId!),
          builder: (context, snapshot) {
            if (!snapshot.hasData && !isCompleted) return const Scaffold(body: Center(child: CircularProgressIndicator()));
            
            List<Map<String, dynamic>> exercises = [];
            if (isCompleted) {
              if (chapterNum == 1) {
                exercises = [
                  {'label': 'Download IntelliJ IDEA', 'done': true},
                  {'label': 'Read the chapter', 'done': true},
                  {'label': 'Run the "Sharpen your pencil" code examples', 'done': true},
                  {'label': 'Complete all "Be the compiler" puzzles', 'done': true},
                  {'label': 'Review the crossword puzzle', 'done': true},
                ];
              } else {
                exercises = [
                  {'label': 'Read Chapter $chapterNum', 'done': true},
                  {'label': 'Run the "Sharpen your pencil" code examples', 'done': true},
                  {'label': 'Complete all "Be the compiler" puzzles', 'done': true},
                ];
              }
            } else {
              exercises = snapshot.data ?? [];
            }
            
            final doneCount = exercises.where((e) => e['done'] == true).length;
            final totalCount = exercises.length;
            final progress = totalCount > 0 ? doneCount / totalCount : 0.0;

    return Scaffold(
      backgroundColor: kCream,
      body: Column(
        children: [
          // Header
          Container(
            padding: EdgeInsets.only(
              top: MediaQuery.of(context).padding.top + 16,
              left: 20, right: 20, bottom: 16,
            ),
            decoration: const BoxDecoration(
              color: kCard,
              border: Border(bottom: BorderSide(color: kBorder)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                GestureDetector(
                  onTap: () {
                    if (widget.onBack != null) widget.onBack!();
                    else Navigator.pop(context);
                  },
                  behavior: HitTestBehavior.opaque,
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.arrow_back, color: kTeal, size: 20),
                      SizedBox(width: 4),
                      Text('Roadmap', style: TextStyle(color: kTeal, fontSize: 14, fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Chapter $chapterNum · Current', style: const TextStyle(color: kMuted, fontSize: 12, fontWeight: FontWeight.bold)),
                          const SizedBox(height: 2),
                          Text(chapterData.title, style: const TextStyle(color: kCharcoal, fontSize: 20, fontWeight: FontWeight.w900)),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: kTealLight,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text('$doneCount/$totalCount', style: const TextStyle(color: kTeal, fontSize: 12, fontWeight: FontWeight.bold)),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                // Progress Bar
                Container(
                  height: 6,
                  width: double.infinity,
                  decoration: BoxDecoration(color: kBorder, borderRadius: BorderRadius.circular(3)),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Container(
                      width: MediaQuery.of(context).size.width * progress, // Approximation for simple progress
                      decoration: BoxDecoration(color: kTeal, borderRadius: BorderRadius.circular(3)),
                    ),
                  ),
                ),
              ],
            ),
          ),
          
          // Scrollable Content
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                // What you'll learn
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: kCard,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: kBorder),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text("What you'll learn", style: TextStyle(color: kCharcoal, fontSize: 14, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      Text(
                        chapterData.description,
                        style: const TextStyle(color: kCharcoalSoft, fontSize: 14, height: 1.5),
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: chapterData.topics.map((topic) {
                          return Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                            decoration: BoxDecoration(
                              color: kTealLight,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(topic, style: const TextStyle(color: kTeal, fontSize: 12, fontWeight: FontWeight.w600)),
                          );
                        }).toList(),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Chapter checklist
                Container(
                  decoration: BoxDecoration(
                    color: kCard,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: kBorder),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Padding(
                        padding: EdgeInsets.all(16),
                        child: Text("Chapter checklist", style: TextStyle(color: kCharcoal, fontSize: 14, fontWeight: FontWeight.bold)),
                      ),
                      const Divider(height: 1, thickness: 1, color: kBorder),
                      ...List.generate(exercises.length, (index) {
                        final ex = exercises[index];
                        final isDone = ex['done'] as bool;
                        return Column(
                          children: [
                            InkWell(
                              onTap: isCompleted ? null : () {
                                if (ex['id'] != null) {
                                  FirebaseService().toggleExercise(userId!, ex['id'], isDone);
                                }
                              },
                              child: Padding(
                                padding: const EdgeInsets.all(16),
                                child: Row(
                                  children: [
                                    Container(
                                      width: 20, height: 20,
                                      decoration: BoxDecoration(
                                        color: isDone ? kTeal : kCard,
                                        borderRadius: BorderRadius.circular(6),
                                        border: Border.all(color: isDone ? kTeal : kBorder, width: 1.5),
                                      ),
                                      child: isDone ? const Icon(Icons.check, color: Colors.white, size: 14) : null,
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Text(
                                        ex['label'] as String,
                                        style: TextStyle(
                                          color: isDone ? kMuted : kCharcoal,
                                          fontSize: 14,
                                          decoration: isDone ? TextDecoration.lineThrough : null,
                                          decorationColor: kMuted,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            if (index < exercises.length - 1) const Divider(height: 1, thickness: 1, color: kBorder),
                          ],
                        );
                      }),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Resources
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: kCard,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: kBorder),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text("Resources", style: TextStyle(color: kCharcoal, fontSize: 14, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 12),
                      _buildResourceItem('Hard copy: p. ${chapterData.bookPages}'),
                      const SizedBox(height: 10),
                      _buildResourceItem('PDF file: p. ${chapterData.pdfPages}'),
                      const SizedBox(height: 10),
                      _buildResourceItem('Code examples repo'),
                      const SizedBox(height: 10),
                      _buildResourceItem('Errata notes'),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Bottom CTA
          SafeArea(
            top: false,
            child: Container(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
              decoration: const BoxDecoration(
                color: kCream,
                border: Border(top: BorderSide(color: kBorder)),
              ),
              child: Column(
                children: [
                  GestureDetector(
                    onTap: (progress == 1.0 && !isCompleted) ? () {
                      showDialog(
                        context: context,
                        barrierDismissible: false,
                        builder: (ctx) => AlertDialog(
                          title: const Text('Google Forms Quiz'),
                          content: const Text('Simulating taking the quiz on Google Forms...'),
                          actions: [
                            TextButton(
                              onPressed: () {
                                Navigator.pop(ctx);
                                _showQuizResultPopup(chapterNum);
                              },
                              child: const Text('I Finished the Quiz'),
                            ),
                          ],
                        ),
                      );
                    } : null,
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      decoration: BoxDecoration(
                        color: progress == 1.0 ? kTeal : kMuted.withOpacity(0.3),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(isCompleted ? 'Quiz Completed' : 'Take the quiz', style: TextStyle(color: (progress == 1.0 && !isCompleted) ? Colors.white : kCharcoalSoft, fontSize: 15, fontWeight: FontWeight.bold)),
                          const SizedBox(width: 6),
                          if (!isCompleted) Icon(Icons.arrow_forward, color: progress == 1.0 ? Colors.white : kCharcoalSoft, size: 16),
                          if (isCompleted) const Icon(Icons.check_circle, color: kTeal, size: 16),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  if (!isCompleted) const Text('Complete all tasks first to unlock', style: TextStyle(color: kMuted, fontSize: 12)),
                  if (isCompleted) const Text('You have finished this chapter', style: TextStyle(color: kTeal, fontSize: 12, fontWeight: FontWeight.bold)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
    },
    );
    },
    );
  }

  Widget _buildResourceItem(String title) {
    return Row(
      children: [
        const Icon(Icons.insert_drive_file_outlined, color: kTeal, size: 18),
        const SizedBox(width: 8),
        Text(title, style: const TextStyle(color: kCharcoalSoft, fontSize: 14)),
      ],
    );
  }

  void _showQuizResultPopup(int chapterNum) {
    int weekday = DateTime.now().weekday;
    int basePoints = 50; // 10 questions * 5 points
    int bonus = 0;
    String bonusLabel = '';
    
    if (weekday == 6) { bonus = 50; bonusLabel = 'Saturday Bonus!'; }
    else if (weekday == 7) { bonus = 30; bonusLabel = 'Sunday Bonus!'; }
    else if (weekday == 1) { bonus = 10; bonusLabel = 'Monday Bonus!'; }

    int totalPoints = basePoints + bonus;
    bool isMilestone = chapterNum % 3 == 0;
    
    // Background update, no waiting!
    FirebaseService().completeChapterAndQuiz(userId!, chapterNum);

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => Dialog(
        backgroundColor: Colors.transparent,
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: kCard,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: kTeal.withOpacity(0.3), width: 2),
            boxShadow: [
              BoxShadow(
                color: kTeal.withOpacity(0.15),
                blurRadius: 40,
                spreadRadius: 10,
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Glowing checkmark
              Container(
                width: 90, height: 90,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: kTeal.withOpacity(0.1),
                  boxShadow: [
                    BoxShadow(color: kTeal.withOpacity(0.5), blurRadius: 25, spreadRadius: 2),
                  ],
                ),
                child: const Icon(Icons.check_rounded, color: kTeal, size: 50),
              ),
              const SizedBox(height: 20),
              const Text('Quiz Completed!', style: TextStyle(color: kCharcoal, fontSize: 22, fontWeight: FontWeight.w900)),
              const SizedBox(height: 16),
              
              // Score Breakdown
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFFF5F3EE),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: kBorder),
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Score (10/10)', style: TextStyle(color: kCharcoalSoft, fontSize: 14, fontWeight: FontWeight.bold)),
                        Text('+$basePoints XP', style: const TextStyle(color: kCharcoal, fontSize: 14, fontWeight: FontWeight.bold)),
                      ],
                    ),
                    if (bonus > 0) ...[
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(bonusLabel, style: const TextStyle(color: kAmber, fontSize: 14, fontWeight: FontWeight.bold)),
                          Text('+$bonus XP', style: const TextStyle(color: kAmber, fontSize: 14, fontWeight: FontWeight.bold)),
                        ],
                      ),
                    ],
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 8),
                      child: Divider(color: kBorder),
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Total Gained', style: TextStyle(color: kTeal, fontSize: 16, fontWeight: FontWeight.w900)),
                        Row(
                          children: [
                            const Text('🔥 ', style: TextStyle(fontSize: 16)),
                            Text('+$totalPoints XP', style: const TextStyle(color: kTeal, fontSize: 18, fontWeight: FontWeight.w900)),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: kTeal,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    elevation: 0,
                  ),
                  onPressed: () {
                    Navigator.pop(ctx); // Close the popup
                    if (isMilestone) {
                      if (widget.onMilestone != null) widget.onMilestone!();
                      else Navigator.pushReplacementNamed(context, '/milestone');
                    } else {
                      if (widget.onBack != null) widget.onBack!();
                      else Navigator.pop(context);
                    }
                  },
                  child: const Text('Awesome!', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
