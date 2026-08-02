import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/firebase_service.dart';
import 'meetings_screen.dart';
import 'collection_screen.dart';
import 'profile_screen.dart';
import 'chapter_screen.dart';
import 'milestone_screen.dart';
import '../data/chapters_data.dart';
import '../data/chapter_schedule.dart';

const Color kTeal = Color(0xFF1A6B58);
const Color kTealLight = Color(0xFFE6F5F1);
const Color kAmber = Color(0xFFC98A0A);
const Color kAmberLight = Color(0xFFFDF4DC);
const Color kPurple = Color(0xFF6E5FAD);
const Color kPurpleLight = Color(0xFFEDEAF7);
const Color kCream = Color(0xFFFAF7F2);
const Color kCharcoal = Color(0xFF1C1C1E);
const Color kCharcoalSoft = Color(0xFF3C3C3E);
const Color kMuted = Color(0xFF7A7A80);
const Color kBorder = Color(0xFFE2DDD4);
const Color kCard = Color(0xFFFFFFFF);

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;
  int? _activeChapter;
  int? _milestoneChapter;
  
  void _openChapter(int num) {
    setState(() {
      _activeChapter = num;
      _milestoneChapter = null;
    });
  }
  
  void _closeOverlay() {
    setState(() {
      _activeChapter = null;
      _milestoneChapter = null;
    });
  }
  
  void _openMilestone() {
    setState(() {
      _milestoneChapter = _activeChapter;
      _activeChapter = null;
    });
  }

  Widget _buildBody() {
    if (_milestoneChapter != null) {
      int cIndex = (_milestoneChapter! ~/ 3) - 1;
      if (cIndex < 0) cIndex = 0;
      return MilestoneScreen(onBack: _closeOverlay, cardIndex: cIndex);
    }
    if (_activeChapter != null) {
      return ChapterScreen(
        chapterNum: _activeChapter!,
        onBack: _closeOverlay,
        onMilestone: _openMilestone,
      );
    }
    switch (_currentIndex) {
      case 0:
        return RoadmapTab(onChapterTap: _openChapter);
      case 1:
        return const CollectionScreen();
      case 2:
        return const MeetingsScreen();
      case 3:
        return ProfileScreen(onViewCards: () {
          setState(() {
            _currentIndex = 1; // Collection tab
          });
        });
      default:
        return const Center(child: Text('Under Construction'));
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: _activeChapter == null && _milestoneChapter == null,
      onPopInvoked: (didPop) {
        if (didPop) return;
        _closeOverlay();
      },
      child: Scaffold(
        backgroundColor: kCream,
        body: _buildBody(),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.only(top: 8, bottom: 20, left: 16, right: 16),
        decoration: const BoxDecoration(
          color: kCard,
          border: Border(top: BorderSide(color: kBorder)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _buildNavItem(0, 'Roadmap', Icons.home_filled),
            _buildNavItem(1, 'Cards', Icons.style_outlined),
            _buildNavItem(2, 'Meetings', Icons.people_outline),
            _buildNavItem(3, 'Profile', Icons.person_outline),
          ],
        ),
      ),
    ),
    );
  }

  Widget _buildNavItem(int index, String label, IconData icon) {
    final active = _currentIndex == index;
    return GestureDetector(
      onTap: () {
        setState(() {
          _activeChapter = null;
          _milestoneChapter = null;
          _currentIndex = index;
        });
      },
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: active ? kTealLight : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: active ? kTeal : kMuted, size: 24),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                color: active ? kTeal : kMuted,
                fontSize: 11,
                fontWeight: active ? FontWeight.bold : FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class RoadmapTab extends StatelessWidget {
  final void Function(int) onChapterTap;
  const RoadmapTab({super.key, required this.onChapterTap});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return const SizedBox();

    return StreamBuilder<Map<String, dynamic>?>(
      stream: FirebaseService().userStream(user.uid),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
        
        final data = snapshot.data!;
        
        return StreamBuilder<List<Map<String, dynamic>>>(
          stream: FirebaseService().pastMeetingsStream,
          builder: (context, pastSnap) {
            if (!pastSnap.hasData) return const SizedBox();
            final pastMeetings = pastSnap.data!;
            
            final int chaptersCompleted = (data['books'] as num?)?.toInt() ?? 0;
            final currentChapter = chaptersCompleted + 1;
            final av = (data['name'] ?? 'Reader').split(' ').map((e) => e.isNotEmpty ? e.substring(0,1) : '').take(2).join('').toUpperCase();

            return Column(
              children: [
            // Header
            Container(
              color: kCard,
              padding: EdgeInsets.only(top: MediaQuery.of(context).padding.top + 16, left: 20, right: 20, bottom: 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('HEAD FIRST JAVA', style: TextStyle(color: kMuted, fontSize: 11, fontWeight: FontWeight.w600, letterSpacing: 1.5)),
                      const SizedBox(height: 2),
                      const Text('Chapter Roadmap', style: TextStyle(color: kCharcoal, fontSize: 18, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          Container(
                            width: 120,
                            height: 4,
                            decoration: BoxDecoration(color: kBorder, borderRadius: BorderRadius.circular(2)),
                            child: Align(
                              alignment: Alignment.centerLeft,
                              child: Container(width: 120 * (chaptersCompleted / 18), height: 4, decoration: BoxDecoration(color: kTeal, borderRadius: BorderRadius.circular(2))),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text('$chaptersCompleted of 18', style: const TextStyle(color: kTeal, fontSize: 11, fontWeight: FontWeight.w600)),
                        ],
                      ),
                    ],
                  ),
                  Container(
                    width: 36, height: 36,
                    decoration: BoxDecoration(
                      color: kTealLight,
                      shape: BoxShape.circle,
                      border: Border.all(color: kTeal, width: 1.5),
                    ),
                    child: Center(child: Text(av.isEmpty ? '?' : av, style: const TextStyle(color: kTeal, fontWeight: FontWeight.bold, fontSize: 16))),
                  ),
                ],
              ),
            ),
            const Divider(height: 1, thickness: 1, color: kBorder),

            // Timeline
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                itemCount: 18 + 6, // 18 chapters + 6 meetings
                itemBuilder: (context, index) {
                  return _buildTimelineItem(context, index, currentChapter, pastMeetings);
                },
              ),
            ),
          ],
        );
      },
    );
  },
);
  }

  Widget _buildTimelineItem(BuildContext context, int index, int currentChapter, List<Map<String, dynamic>> pastMeetings) {
    // Map index to roadmap item (interleaving chapters and meetings)
    // Chapters: 1, 2, 3, Meeting(3), 4, 5, 6, Meeting(6)...
    
    // Convert flat index back to logic:
    // Every 4 items is: Ch(1), Ch(2), Ch(3), Meeting
    int cycle = index ~/ 4; // 0, 1, 2...
    int mod = index % 4; // 0, 1, 2, 3(meeting)

    if (mod == 3) {
      return _buildMeetingNode(context, cycle * 3 + 3, currentChapter, pastMeetings);
    } else {
      int chapterNum = cycle * 3 + mod + 1;
      bool isCompleted = chapterNum < currentChapter;
      return _buildChapterNode(context, chapterNum, currentChapter, isCompleted, onChapterTap);
    }
  }



  Widget _buildMeetingNode(BuildContext context, int afterNum, int currentChapter, List<Map<String, dynamic>> pastMeetings) {
    String meetingTitle = 'Chapters ${afterNum - 2}–$afterNum Deep Dive';
    bool isPast = pastMeetings.any((m) => m['title'] == meetingTitle);

    return GestureDetector(
      onTap: () {
        final email = (FirebaseAuth.instance.currentUser?.email ?? '').toLowerCase();
        if (!email.contains('menasaad')) {
          // Do nothing if not admin
          return;
        }
        if (currentChapter < afterNum) {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Cannot schedule yet. Club has not reached this meeting.')));
          return;
        }
        // Allow admin to schedule this meeting
        _showScheduleFromRoadmapDialog(context, meetingTitle);
      },
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
          SizedBox(
            width: 40,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Positioned(top: 0, bottom: 0, left: 19, child: Container(width: 2, color: isPast ? kPurple : Colors.transparent)),
                Container(
                  width: 40, height: 40,
                  decoration: BoxDecoration(
                    color: isPast ? kPurple : kCard,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: isPast ? kPurple : kPurple.withOpacity(0.53), width: 2),
                  ),
                  child: Center(
                    child: Transform.rotate(
                      angle: -math.pi / 4,
                      child: Icon(Icons.people, color: isPast ? Colors.white : kPurple, size: 18),
                    ),
                  ),
                ).rotated(),
              ],
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Row(
                    children: [
                      Text('Club Meeting · Ch 1–$afterNum', style: TextStyle(color: isPast ? kPurple : kPurple.withOpacity(0.73), fontSize: 13, fontWeight: FontWeight.bold)),
                      if (isPast) ...[
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(color: kPurple.withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
                          child: const Text('Attended', style: TextStyle(color: kPurple, fontSize: 10, fontWeight: FontWeight.bold)),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text('Discuss & Q&A · ${isPast ? 'Completed' : 'Upcoming'}', style: const TextStyle(color: kMuted, fontSize: 11)),
                ],
              ),
            ),
          ),
        ],
      ),
      ),
    );
  }

  Widget _buildChapterNode(BuildContext context, int chapterNum, int currentChapter, bool isCompleted, void Function(int) onChapterTap) {
    bool isDone = chapterNum < currentChapter;
    bool isCurrent = chapterNum == currentChapter;
    // Locked if: not yet completed AND (user hasn't reached it yet OR its Saturday hasn't arrived)
    bool isDateLocked = !ChapterSchedule.isOpen(chapterNum);
    bool isLocked = (chapterNum > currentChapter) || isDateLocked;
    bool isMilestone = chapterNum % 3 == 0;

    String title = headFirstJavaChapters[chapterNum - 1].title;

    Color nodeBg = const Color(0xFFEDE9E2);
    Color nodeBorder = kBorder;
    Widget nodeContent = Text('$chapterNum', style: TextStyle(color: isLocked ? kBorder : kMuted, fontSize: 12, fontWeight: FontWeight.bold));

    if (isDone) {
      nodeBg = kTeal;
      nodeBorder = kTeal;
      nodeContent = const Icon(Icons.check, color: Colors.white, size: 18);
    } else if (isCurrent && !isDateLocked) {
      nodeBg = kCard;
      nodeBorder = kTeal;
      nodeContent = Text('$chapterNum', style: const TextStyle(color: kTeal, fontSize: 14, fontWeight: FontWeight.w900));
    }

    return GestureDetector(
      onTap: isLocked ? null : () => onChapterTap(chapterNum),
      behavior: HitTestBehavior.opaque,
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
          SizedBox(
            width: 40,
            child: Stack(
              alignment: Alignment.center,
              children: [
                if (!isCurrent) Positioned(top: 0, bottom: 0, left: 19, child: Container(width: 2, color: kBorder)),
                if (isDone || isCurrent) Positioned(top: 0, bottom: isCurrent ? null : 0, left: 19, child: Container(width: 2, height: isCurrent ? 40 : null, color: kTeal)),
                Container(
                  width: isCurrent ? 42 : 36,
                  height: isCurrent ? 42 : 36,
                  decoration: BoxDecoration(
                    color: nodeBg,
                    shape: BoxShape.circle,
                    border: Border.all(color: nodeBorder, width: isCurrent ? 2.5 : isDone ? 0 : 1.5),
                    boxShadow: isCurrent ? const [BoxShadow(color: Color(0x331A6B58), blurRadius: 12, spreadRadius: 4)] : null,
                  ),
                  child: Center(child: nodeContent),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: isCurrent ? 20 : 16),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Row(
                          children: [
                            Text('CH $chapterNum', style: TextStyle(color: isDone || (isCurrent && !isDateLocked) ? kTeal : kMuted, fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 1)),
                            if (isMilestone && !isDone && !isCurrent) ...[
                              const SizedBox(width: 4),
                              const Icon(Icons.star, color: kAmber, size: 12),
                            ]
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text(
                          title,
                          style: TextStyle(
                            color: isLocked ? kCharcoal.withOpacity(0.35) : isCurrent ? kCharcoal : isDone ? kCharcoalSoft : kCharcoal.withOpacity(0.55),
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        if (isDone || (isCurrent && !isDateLocked) || isDateLocked) ...[
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 6,
                            runSpacing: 6,
                            children: [
                              if (isDone) _buildTag('Complete', kTealLight, kTeal, Icons.check),
                              if (isCurrent && !isDateLocked) _buildTag('In progress', kTeal.withOpacity(0.08), kTeal, Icons.play_arrow, border: kTeal.withOpacity(0.27)),
                              if (isMilestone && (isDone || (isCurrent && !isDateLocked)))
                                _buildTag('Milestone', kAmberLight, kAmber, Icons.star),
                              if (isDateLocked) _buildTag(ChapterSchedule.openDateLabel(chapterNum), const Color(0xFFF3F0FF), kPurple, Icons.lock_clock),
                            ],
                          ),
                        ]
                      ],
                    ),
                  ),
                  if (!isLocked) Icon(Icons.chevron_right, color: isDone ? kMuted : isCurrent ? kTeal : kBorder, size: 20)
                  else Padding(padding: const EdgeInsets.only(top: 8), child: Icon(Icons.lock_outline, color: kBorder, size: 16)),
                ],
              ),
            ),
          ),
        ],
      ),
    ));
  }

  Widget _buildTag(String label, Color bg, Color text, IconData icon, {Color? border}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(12),
        border: border != null ? Border.all(color: border) : null,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: text, size: 10),
          const SizedBox(width: 4),
          Text(label, style: TextStyle(color: text, fontSize: 10, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Future<void> _showScheduleFromRoadmapDialog(BuildContext context, String expectedTitle) async {
    String selectedSchedule = '';
    int? selectedTimestamp;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDialogState) => Dialog(
          backgroundColor: Colors.transparent,
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: kCard,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: kBorder),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(color: kPurpleLight, borderRadius: BorderRadius.circular(8)),
                      child: const Icon(Icons.edit_calendar, color: kPurple),
                    ),
                    const SizedBox(width: 12),
                    const Text('Schedule Meeting', style: TextStyle(color: kCharcoal, fontSize: 18, fontWeight: FontWeight.bold)),
                  ],
                ),
                const SizedBox(height: 16),
                Text('Schedule this meeting for "$expectedTitle"?', style: const TextStyle(color: kMuted, fontSize: 13)),
                const SizedBox(height: 24),
                const Text('DATE & TIME', style: TextStyle(color: kMuted, fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 1.2)),
                const SizedBox(height: 8),
                GestureDetector(
                  onTap: () async {
                    DateTime? d = await showDatePicker(context: context, initialDate: DateTime.now(), firstDate: DateTime.now(), lastDate: DateTime.now().add(const Duration(days: 365)));
                    if (d == null) return;
                    if (!context.mounted) return;
                    TimeOfDay? t = await showTimePicker(context: context, initialTime: TimeOfDay.now());
                    if (t == null) return;
                    setDialogState(() {
                      selectedSchedule = '${d.day}/${d.month}/${d.year} · ${t.format(context)}';
                      selectedTimestamp = DateTime(d.year, d.month, d.day, t.hour, t.minute).millisecondsSinceEpoch;
                    });
                  },
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                    decoration: BoxDecoration(
                      color: kCream,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: kBorder),
                    ),
                    child: Text(selectedSchedule.isEmpty ? 'Tap to select...' : selectedSchedule, style: TextStyle(color: selectedSchedule.isEmpty ? kMuted : kCharcoal, fontSize: 14, fontWeight: FontWeight.w600)),
                  ),
                ),
                const SizedBox(height: 32),
                Row(
                  children: [
                    Expanded(
                      child: GestureDetector(
                        onTap: () => Navigator.pop(ctx),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: kCream,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Text('Cancel', style: TextStyle(color: kMuted, fontSize: 14, fontWeight: FontWeight.bold)),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: GestureDetector(
                        onTap: () {
                          if (selectedSchedule.isEmpty) {
                            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please select a date and time.')));
                            return;
                          }
                          FirebaseService().updateMeetingConfig(expectedTitle, selectedSchedule, false, timestamp: selectedTimestamp);
                          Navigator.pop(ctx);
                          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Meeting scheduled!')));
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: kPurple,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Text('Save', style: TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold)),
                        ),
                      ),
                    ),
                  ],
                )
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// Extension to rotate widgets
extension RotateWidget on Widget {
  Widget rotated([double angle = math.pi / 4]) {
    return Transform.rotate(angle: angle, child: this);
  }
}
