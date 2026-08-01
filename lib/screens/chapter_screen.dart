import 'package:flutter/material.dart';
import 'main_screen.dart' show kTeal, kTealLight, kCream, kCharcoal, kCharcoalSoft, kMuted, kBorder, kCard;

import 'package:firebase_auth/firebase_auth.dart';
import '../services/firebase_service.dart';
import '../data/chapters_data.dart';

class ChapterScreen extends StatefulWidget {
  const ChapterScreen({super.key});

  @override
  State<ChapterScreen> createState() => _ChapterScreenState();
}

class _ChapterScreenState extends State<ChapterScreen> {
  final userId = FirebaseAuth.instance.currentUser?.uid;

  @override
  Widget build(BuildContext context) {
    final chapterNum = ModalRoute.of(context)?.settings.arguments as int? ?? 4;
    final chapterData = headFirstJavaChapters[chapterNum - 1];

    if (userId == null) return const Scaffold(body: Center(child: Text("Not signed in")));
    return StreamBuilder<List<Map<String, dynamic>>>(
      stream: FirebaseService().exercisesStream(userId!),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const Scaffold(body: Center(child: CircularProgressIndicator()));
        
        final exercises = snapshot.data!;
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
                  onTap: () => Navigator.pop(context),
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
                              onTap: () {
                                FirebaseService().toggleExercise(userId!, ex['id'], isDone);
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
                      _buildResourceItem('Chapter PDF (p. 91–120)'),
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
                    onTap: progress == 1.0 ? () async {
                      bool isMilestone = await FirebaseService().completeChapterAndQuiz(userId!);
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                          content: Text('Quiz submitted! Points awarded & next chapter unlocked.'),
                          backgroundColor: kTeal,
                        ));
                        if (isMilestone) {
                          Navigator.pushReplacementNamed(context, '/milestone');
                        } else {
                          Navigator.pop(context); // Go back to roadmap
                        }
                      }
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
                          Text('Take the quiz', style: TextStyle(color: progress == 1.0 ? Colors.white : kCharcoalSoft, fontSize: 15, fontWeight: FontWeight.bold)),
                          const SizedBox(width: 6),
                          Icon(Icons.arrow_forward, color: progress == 1.0 ? Colors.white : kCharcoalSoft, size: 16),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text('Complete all tasks first to unlock', style: TextStyle(color: kMuted, fontSize: 12)),
                ],
              ),
            ),
          ),
        ],
      ),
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
}
