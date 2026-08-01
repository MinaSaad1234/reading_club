import 'package:flutter/material.dart';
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
  }

  void _vote(String id) {
    setState(() {
      for (var q in _questions) {
        if (q['id'] == id) {
          if (q['voted'] == true) {
            FirebaseService().vote(id, -1);
            q['voted'] = false;
          } else {
            FirebaseService().vote(id, 1);
            q['voted'] = true;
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
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        // Meeting Card
        Container(
          decoration: BoxDecoration(
            color: kCard,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: kBorder),
          ),
          child: Column(
            children: [
              Container(
                height: 4,
                decoration: const BoxDecoration(
                  borderRadius: BorderRadius.only(topLeft: Radius.circular(16), topRight: Radius.circular(16)),
                  gradient: LinearGradient(colors: [kPurple, kTeal]),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: const [
                            Text('Chapters 4–6 Deep Dive', style: TextStyle(color: kCharcoal, fontSize: 13, fontWeight: FontWeight.bold)),
                            SizedBox(height: 2),
                            Text('Saturday, Apr 12 · 4:00 PM', style: TextStyle(color: kMuted, fontSize: 11)),
                          ],
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(color: kPurpleLight, borderRadius: BorderRadius.circular(8)),
                          child: const Text('Upcoming', style: TextStyle(color: kPurple, fontSize: 10, fontWeight: FontWeight.bold)),
                        )
                      ],
                    ),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(color: kCream, borderRadius: BorderRadius.circular(12)),
                      child: Row(
                        children: const [
                          Icon(Icons.location_on_outlined, color: kMuted, size: 14),
                          SizedBox(width: 8),
                          Text('Online', style: TextStyle(color: kCharcoalSoft, fontSize: 11)),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          flex: 2,
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 10),
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(colors: [kTeal, Color(0xFF135042)]),
                              borderRadius: BorderRadius.circular(12),
                              boxShadow: [BoxShadow(color: kTeal.withOpacity(0.3), blurRadius: 12, offset: const Offset(0, 4))],
                            ),
                            alignment: Alignment.center,
                            child: const Text('Join & Record Attendance', style: TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w900)),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          flex: 1,
                          child: GestureDetector(
                            onTap: () => setState(() => _rsvp = !_rsvp),
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 10),
                              decoration: BoxDecoration(
                                color: _rsvp ? kTealLight : kCream,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: _rsvp ? kTeal : kBorder, width: 1.5),
                              ),
                              alignment: Alignment.center,
                              child: Text(_rsvp ? '✓ RSVP' : 'RSVP', style: TextStyle(color: _rsvp ? kTeal : kMuted, fontSize: 12, fontWeight: FontWeight.bold)),
                            ),
                          ),
                        ),
                      ],
                    )
                  ],
                ),
              ),
            ],
          ),
        ),
        
        const SizedBox(height: 24),
        
        // Questions
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Discussion Questions', style: TextStyle(color: kCharcoal, fontSize: 12, fontWeight: FontWeight.bold)),
                Text('Vote to surface the best ones · ${_questions.length} / 10 submitted', style: const TextStyle(color: kMuted, fontSize: 10)),
              ],
            ),
            if (!_isAsking)
              GestureDetector(
                onTap: () => setState(() => _isAsking = true),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: kTealLight,
                    border: Border.all(color: kTeal, width: 1.5),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.add, color: kTeal, size: 14),
                      SizedBox(width: 4),
                      Text('Ask', style: TextStyle(color: kTeal, fontSize: 11, fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),
              )
          ],
        ),
        
        if (_isAsking) ...[
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: kCream, borderRadius: BorderRadius.circular(12), border: Border.all(color: kBorder)),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _qController,
                    style: const TextStyle(fontSize: 12),
                    decoration: const InputDecoration(
                      hintText: 'What would you like to ask?',
                      hintStyle: TextStyle(color: kMuted, fontSize: 12),
                      border: InputBorder.none,
                      isDense: true,
                    ),
                  ),
                ),
                GestureDetector(
                  onTap: () {
                    if (_qController.text.trim().isEmpty) return;
                    FirebaseService().askQuestion(_qController.text.trim());
                    setState(() {
                      _isAsking = false;
                      _qController.clear();
                    });
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(color: kTeal, borderRadius: BorderRadius.circular(8)),
                    child: const Text('Post', style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold)),
                  ),
                )
              ],
            ),
          )
        ],
        
        const SizedBox(height: 12),
        
        ..._questions.asMap().entries.map((entry) {
          int idx = entry.key;
          var q = entry.value;
          return Container(
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: kCard,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: idx == 0 ? kTeal.withOpacity(0.3) : kBorder),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                GestureDetector(
                  onTap: () => _vote(q['id']),
                  child: Column(
                    children: [
                      Container(
                        width: 24, height: 24,
                        decoration: BoxDecoration(
                          color: q['voted'] ? kTeal : kCream,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: q['voted'] ? kTeal : kBorder, width: 1.5),
                        ),
                        child: Icon(Icons.keyboard_arrow_up, color: q['voted'] ? Colors.white : kMuted, size: 16),
                      ),
                      const SizedBox(height: 4),
                      Text('${q['votes']}', style: TextStyle(color: q['voted'] ? kTeal : kMuted, fontSize: 10, fontWeight: FontWeight.w900)),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(q['text'], style: const TextStyle(color: kCharcoal, fontSize: 12, height: 1.3)),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Container(
                            width: 16, height: 16,
                            decoration: const BoxDecoration(color: kTealLight, shape: BoxShape.circle),
                            alignment: Alignment.center,
                            child: Text(q['avatar'], style: const TextStyle(color: kTeal, fontSize: 8, fontWeight: FontWeight.w900)),
                          ),
                          const SizedBox(width: 6),
                          Text(q['author'], style: const TextStyle(color: kMuted, fontSize: 10)),
                          if (idx == 0) ...[
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(color: kTeal.withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
                              child: const Text('Top', style: TextStyle(color: kTeal, fontSize: 9, fontWeight: FontWeight.bold)),
                            )
                          ]
                        ],
                      )
                    ],
                  ),
                )
              ],
            ),
          );
        }).toList(),
      ],
    );
  }

  Widget _buildPast() {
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
            children: [
              _pastMeeting('Ch 1–3', 'Mar 15, 2025', true),
              const Divider(height: 1, color: kBorder),
              _pastMeeting('Ch 4–6 preview', 'Feb 28, 2025', true),
              const Divider(height: 1, color: kBorder),
              _pastMeeting('Intro session', 'Feb 14, 2025', false),
            ],
          ),
        )
      ],
    );
  }

  Widget _pastMeeting(String title, String date, bool hasNotes) {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(color: kCharcoal, fontSize: 13, fontWeight: FontWeight.w600)),
              Text(date, style: const TextStyle(color: kMuted, fontSize: 11)),
            ],
          ),
          if (hasNotes)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(color: kTealLight, borderRadius: BorderRadius.circular(8)),
              child: const Text('Notes', style: TextStyle(color: kTeal, fontSize: 10, fontWeight: FontWeight.w500)),
            )
        ],
      ),
    );
  }
}
