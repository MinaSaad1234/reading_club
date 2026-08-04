import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:url_launcher/url_launcher.dart';
import '../services/firebase_service.dart';
import 'main_screen.dart' show kTeal, kTealLight, kAmber, kPurple, kPurpleLight, kCream, kCharcoal, kCharcoalSoft, kMuted, kBorder, kCard;

class MeetingsScreen extends StatefulWidget {
  const MeetingsScreen({super.key});

  @override
  State<MeetingsScreen> createState() => _MeetingsScreenState();
}

class _MeetingsScreenState extends State<MeetingsScreen> {
  bool _isUpcoming = true; // true = upcoming, false = past
  bool _rsvp = false;
  bool _isAsking = false;
  final TextEditingController _qController = TextEditingController();

  List<Map<String, dynamic>> _questions = [];
  List<Map<String, dynamic>> _pastMeetings = [];
  bool _attended = false;
  
  String _schedule = '';
  String _meetingTitle = '';
  String _meetingId = '';
  int _meetingTimestamp = 0;
  
  final _questionController = TextEditingController();

  @override
  void initState() {
    super.initState();
    FirebaseService().questionsStream.listen((data) {
      if (mounted) {
        setState(() {
          _questions = data;
        });
      }
    });

    FirebaseService().meetingConfigStream.listen((data) {
      if (mounted) {
        setState(() {
          _schedule = data['schedule'] ?? '';
          _meetingTitle = data['title'] ?? '';
          _meetingId = data['meetingId'] ?? '';
          _meetingTimestamp = data['timestamp'] ?? 0;
        });
      }
    });

    FirebaseService().pastMeetingsStream.listen((data) {
      if (mounted) {
        setState(() {
          _pastMeetings = data;
        });
      }
    });
  }

  @override
  void dispose() {
    _questionController.dispose();
    super.dispose();
  }

  void _vote(String id) {
    // Optimistic UI update
    setState(() {
      for (var q in _questions) {
        if (q['id'] == id) {
          if (q['voted'] == true) {
            FirebaseService().toggleVote(id, false);
            q['voted'] = false;
            q['votes'] = (q['votes'] ?? 1) - 1;
          } else {
            FirebaseService().toggleVote(id, true);
            q['voted'] = true;
            q['votes'] = (q['votes'] ?? 0) + 1;
          }
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kCream,
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Container(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
              decoration: const BoxDecoration(
                color: kCard,
                border: Border(bottom: BorderSide(color: kBorder)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: const [
                          Text('Club Meetings', style: TextStyle(color: kCharcoal, fontSize: 16, fontWeight: FontWeight.bold)),
                          SizedBox(height: 2),
                          Text('In-person sessions every 3 chapters', style: TextStyle(color: kMuted, fontSize: 12)),
                        ],
                      ),
                      // Admin Tools button
                      if ((FirebaseAuth.instance.currentUser?.email ?? '').toLowerCase().contains('menasaad'))
                        GestureDetector(
                          onTap: () => _showAdminDashboard(context),
                          child: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: const BoxDecoration(
                              color: kTealLight,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.admin_panel_settings, color: kTeal, size: 20),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  // Tabs
                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(color: kCream, borderRadius: BorderRadius.circular(12)),
                    child: Row(
                      children: [
                        _buildTab(true, 'Upcoming'),
                        _buildTab(false, 'Past'),
                      ],
                    ),
                  )
                ],
              ),
            ),
            
            // Content
            Expanded(
              child: _isUpcoming ? _buildUpcoming() : _buildPast(),
            )
          ],
        ),
      ),
    );
  }

  void _showAdminDashboard(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) {
        return Container(
          padding: const EdgeInsets.all(24),
          decoration: const BoxDecoration(
            color: kCard,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(color: kTealLight, borderRadius: BorderRadius.circular(8)),
                    child: const Icon(Icons.admin_panel_settings, color: kTeal),
                  ),
                  const SizedBox(width: 12),
                  const Text('Admin Dashboard', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: kCharcoal)),
                ]),
                const SizedBox(height: 24),

                // Schedule Meeting
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.calendar_today, color: kTeal),
                  title: const Text('Schedule Meeting', style: TextStyle(fontWeight: FontWeight.bold, color: kCharcoal)),
                  subtitle: const Text('Set title, date and time for next meeting', style: TextStyle(color: kMuted)),
                  trailing: const Icon(Icons.chevron_right, color: kMuted),
                  onTap: () {
                    Navigator.pop(ctx);
                    _showScheduleDialog(context);
                  },
                ),
                const Divider(color: kBorder),

                // Archive Meeting
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.archive, color: kCharcoal),
                  title: const Text('End & Archive Meeting', style: TextStyle(fontWeight: FontWeight.bold, color: kCharcoal)),
                  subtitle: const Text('Moves to past and clears current', style: TextStyle(color: kMuted)),
                  trailing: const Icon(Icons.chevron_right, color: kMuted),
                  onTap: () async {
                    Navigator.pop(ctx);
                    if (_meetingTitle.isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('No active meeting to archive.')));
                      return;
                    }
                    await FirebaseService().archiveMeeting(_meetingTitle, _schedule, _questions);
                    if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Meeting Archived!')));
                  },
                ),
                const Divider(color: kBorder),

                // Reset Data
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.delete_forever, color: Colors.red),
                  title: const Text('Reset All Milestones', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.red)),
                  subtitle: const Text('Wipes all progress, meetings & questions', style: TextStyle(color: kMuted)),
                  onTap: () {
                    Navigator.pop(ctx);
                    showDialog<void>(
                      context: context,
                      builder: (dialogCtx) => AlertDialog(
                        title: const Text('Delete all milestones?', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
                        content: const Text('This wipes all progress, meetings & questions. This cannot be undone.', style: TextStyle(color: Colors.white)),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(dialogCtx),
                            child: const Text('Cancel'),
                          ),
                          TextButton(
                            style: TextButton.styleFrom(foregroundColor: Colors.red),
                            onPressed: () async {
                              Navigator.pop(dialogCtx);
                              await FirebaseService().clearMilestonesForTesting();
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Full reset complete!')));
                              }
                            },
                            child: const Text('Delete All'),
                          ),
                        ],
                      ),
                    );
                  },
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showScheduleDialog(BuildContext context) {
    final titleController = TextEditingController(text: _meetingTitle.isNotEmpty ? _meetingTitle : '');
    String selectedSchedule = '';
    int selectedTimestamp = 0;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          backgroundColor: kCard,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const Text('Schedule Meeting', style: TextStyle(color: kCharcoal, fontWeight: FontWeight.bold)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Title field
              const Text('Meeting Title', style: TextStyle(color: kMuted, fontSize: 12, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              TextField(
                controller: titleController,
                style: const TextStyle(color: kCharcoal, fontSize: 14),
                decoration: InputDecoration(
                  hintText: 'e.g. Chapter 1-3 Discussion',
                  hintStyle: const TextStyle(color: kMuted),
                  filled: true,
                  fillColor: kCream,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: kBorder)),
                  enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: kBorder)),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                ),
              ),
              const SizedBox(height: 16),

              // Date & time picker
              const Text('Date & Time', style: TextStyle(color: kMuted, fontSize: 12, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              GestureDetector(
                onTap: () async {
                  final d = await showDatePicker(
                    context: ctx,
                    initialDate: DateTime.now().add(const Duration(days: 1)),
                    firstDate: DateTime.now(),
                    lastDate: DateTime.now().add(const Duration(days: 365)),
                  );
                  if (d == null) return;
                  if (!ctx.mounted) return;
                  final t = await showTimePicker(context: ctx, initialTime: const TimeOfDay(hour: 19, minute: 0));
                  if (t == null) return;
                  setDialogState(() {
                    selectedSchedule = '${d.day}/${d.month}/${d.year} · ${t.format(ctx)}';
                    selectedTimestamp = DateTime(d.year, d.month, d.day, t.hour, t.minute).millisecondsSinceEpoch;
                  });
                },
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                  decoration: BoxDecoration(
                    color: selectedSchedule.isEmpty ? kCream : kTealLight,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: selectedSchedule.isEmpty ? kBorder : kTeal),
                  ),
                  child: Row(children: [
                    Icon(Icons.calendar_month, size: 18, color: selectedSchedule.isEmpty ? kMuted : kTeal),
                    const SizedBox(width: 10),
                    Text(
                      selectedSchedule.isEmpty ? 'Tap to pick date & time' : selectedSchedule,
                      style: TextStyle(color: selectedSchedule.isEmpty ? kMuted : kTeal, fontSize: 13, fontWeight: FontWeight.w600),
                    ),
                  ]),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel', style: TextStyle(color: kMuted)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: kTeal, foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
              onPressed: () {
                final title = titleController.text.trim();
                if (title.isEmpty || selectedSchedule.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please fill in title and pick a date.')));
                  return;
                }
                FirebaseService().updateMeetingConfig(title, selectedSchedule, false, timestamp: selectedTimestamp);
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                  content: Text('✅ Meeting "$title" scheduled for $selectedSchedule'),
                  backgroundColor: kTeal,
                ));
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
  }


  Widget _buildTab(bool isUpcoming, String title) {
    bool active = _isUpcoming == isUpcoming;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _isUpcoming = isUpcoming),
        behavior: HitTestBehavior.opaque,
        child: Container(
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: active ? kCard : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
            boxShadow: active ? [const BoxShadow(color: Color(0x14000000), blurRadius: 3, offset: Offset(0, 1))] : null,
          ),
          child: Text(
            title,
            style: TextStyle(
              color: active ? kCharcoal : kMuted,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildUpcoming() {
    if (_meetingTitle.isEmpty) {
      return const Center(
        child: Text('No upcoming meetings scheduled.', style: TextStyle(color: kMuted, fontSize: 16, fontWeight: FontWeight.w500)),
      );
    }
    
    bool isMeetingTime = false;
    bool isTooLate = false;
    if (_meetingTimestamp > 0) {
      final now = DateTime.now().millisecondsSinceEpoch;
      isMeetingTime = now >= _meetingTimestamp;
      isTooLate = now > _meetingTimestamp + 300000; // 5 mins for XP
    }
    
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        // Meeting Card
        Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: kCard,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: kBorder),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: isMeetingTime ? kTealLight : kCream,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      children: [
                        Container(width: 6, height: 6, decoration: BoxDecoration(color: isMeetingTime ? kTeal : kMuted, shape: BoxShape.circle)),
                        const SizedBox(width: 6),
                        Text(isMeetingTime ? 'Join now' : 'Scheduled', style: TextStyle(color: isMeetingTime ? kTeal : kMuted, fontSize: 11, fontWeight: FontWeight.bold)),
                      ],
                    ),
                  ),
                  const Icon(Icons.more_horiz, color: kMuted),
                ],
              ),
              const SizedBox(height: 20),
              Text(_meetingTitle, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: kCharcoal)),
              const SizedBox(height: 8),
              Row(
                children: [
                  const Icon(Icons.access_time_filled, size: 14, color: kMuted),
                  const SizedBox(width: 4),
                  Text(_schedule, style: const TextStyle(color: kMuted, fontSize: 11)),
                ],
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: (!isMeetingTime) ? null : () async {
                        final userId = FirebaseAuth.instance.currentUser?.uid;
                        if (userId != null && !_attended && !isTooLate) {
                          final meetingId = _meetingId.isNotEmpty ? _meetingId : _schedule;
                          bool success = await FirebaseService().attendMeeting(userId, meetingId, true);
                          setState(() => _attended = true);
                          if (context.mounted) {
                            if (success) {
                              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Attendance recorded! +20 XP'), backgroundColor: kTeal));
                            }
                          }
                        } else if (userId != null && !_attended && isTooLate) {
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Joined meeting (Missed +20 XP check-in window)'), backgroundColor: Colors.orange));
                          }
                        }
                        
                        final Uri url = Uri.parse('https://meet.google.com/dky-eygm-ngk');
                        if (await canLaunchUrl(url)) {
                          await launchUrl(url, mode: LaunchMode.externalApplication);
                        }
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        decoration: BoxDecoration(
                          color: _attended ? kTealLight : isMeetingTime ? kTeal : kMuted,
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: isMeetingTime && !_attended ? [BoxShadow(color: kTeal.withOpacity(0.3), blurRadius: 12, offset: const Offset(0, 4))] : null,
                        ),
                        alignment: Alignment.center,
                        child: Text(_attended ? 'Rejoin Meeting' : 'Join Meeting', style: TextStyle(color: _attended ? kTeal : !isMeetingTime ? kCharcoalSoft : Colors.white, fontSize: 14, fontWeight: FontWeight.bold)),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        
        if (_questions.isNotEmpty) ...[
          const SizedBox(height: 32),
          const Text('Top Discussion Questions', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: kCharcoal, letterSpacing: 0.5)),
          const SizedBox(height: 16),
          ..._questions.map((q) {
            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: kCard,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: kBorder),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CircleAvatar(radius: 16, backgroundColor: kCream, child: Text(q['avatar'], style: const TextStyle(fontSize: 10, color: kTeal, fontWeight: FontWeight.bold))),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(q['author'], style: const TextStyle(fontSize: 11, color: kMuted, fontWeight: FontWeight.bold)),
                            if ((FirebaseAuth.instance.currentUser?.email ?? '').toLowerCase().contains('menasaad'))
                              GestureDetector(
                                onTap: () => FirebaseService().deleteQuestion(q['id']),
                                child: const Icon(Icons.delete_outline, size: 14, color: Colors.red),
                              )
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(q['text'], style: const TextStyle(color: kCharcoal, fontSize: 13, height: 1.4)),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  GestureDetector(
                    onTap: () => _vote(q['id']),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: q['voted'] == true ? kTealLight : kCream,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        children: [
                          Icon(Icons.keyboard_arrow_up, size: 16, color: q['voted'] == true ? kTeal : kMuted),
                          Text('${q['votes']}', style: TextStyle(color: q['voted'] == true ? kTeal : kCharcoalSoft, fontSize: 12, fontWeight: FontWeight.bold)),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
        ],
        
        // Add Ask Question text field here
        const SizedBox(height: 24),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          decoration: BoxDecoration(
            color: kCard,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: kBorder),
          ),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _questionController,
                  style: const TextStyle(color: kCharcoal, fontSize: 13),
                  decoration: const InputDecoration(
                    hintText: 'Add a question for discussion...',
                    hintStyle: TextStyle(color: kMuted),
                    border: InputBorder.none,
                  ),
                  onSubmitted: (val) => _submitQuestion(),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.send, color: kTeal, size: 20),
                onPressed: _submitQuestion,
              )
            ],
          ),
        ),
        const SizedBox(height: 24),
      ],
    );
  }

  void _submitQuestion() {
    final text = _questionController.text.trim();
    if (text.isEmpty) return;
    
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      final hasAsked = _questions.any((q) => q['uid'] == user.uid || (q['uid'] == null && q['author'] == user.displayName));
      if (hasAsked) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('You can only ask one question per meeting.')));
        return;
      }
    }
    
    FirebaseService().askQuestion(text);
    _questionController.clear();
    FocusScope.of(context).unfocus();
  }

  Widget _buildPast() {
    if (_pastMeetings.isEmpty) {
      return const Center(
        child: Text('No past meetings yet.', style: TextStyle(color: kMuted, fontSize: 16, fontWeight: FontWeight.w500)),
      );
    }

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const Text('PREVIOUS SESSIONS', style: TextStyle(color: kMuted, fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 1.0)),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            color: kCard,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: kBorder),
          ),
          child: Column(
            children: _pastMeetings.asMap().entries.map((entry) {
              final idx = entry.key;
              final m = entry.value;
              return Column(
                children: [
                  _pastMeeting(m['id'] ?? '', m['title'] ?? '', m['date'] ?? '', m['hasNotes'] ?? false),
                  if (idx < _pastMeetings.length - 1)
                    const Divider(height: 1, color: kBorder),
                ],
              );
            }).toList(),
          ),
        )
      ],
    );
  }

  Widget _pastMeeting(String id, String title, String date, bool hasNotes) {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(color: kCharcoal, fontSize: 13, fontWeight: FontWeight.w600)),
                Text(date, style: const TextStyle(color: kMuted, fontSize: 11)),
              ],
            ),
          ),
          if (hasNotes)
            Container(
              margin: const EdgeInsets.only(right: 8),
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(color: kTealLight, borderRadius: BorderRadius.circular(8)),
              child: const Text('Notes', style: TextStyle(color: kTeal, fontSize: 10, fontWeight: FontWeight.w500)),
            ),
          if ((FirebaseAuth.instance.currentUser?.email ?? '').toLowerCase().contains('menasaad'))
            GestureDetector(
              onTap: () => FirebaseService().deletePastMeeting(id),
              child: const Icon(Icons.delete_outline, color: Colors.red, size: 18),
            )
        ],
      ),
    );
  }
}
