import 'package:cloud_firestore/cloud_firestore.dart';

class FirebaseService {
  static final FirebaseService _instance = FirebaseService._internal();
  factory FirebaseService() => _instance;
  FirebaseService._internal();

  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Stream<List<Map<String, dynamic>>> get questionsStream {
    return _db.collection('questions')
        .orderBy('votes', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) => doc.data()).toList());
  }

  Stream<List<Map<String, dynamic>>> get leadersStream {
    return _db.collection('users')
        .orderBy('xp', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) => {'id': doc.id, ...doc.data()}).toList());
  }

  Future<void> askQuestion(String text) async {
    var doc = _db.collection('questions').doc();
    await doc.set({
      'id': doc.id,
      'author': 'You',
      'avatar': 'YO',
      'text': text,
      'votes': 1,
      'voted': true,
    });
  }

  Future<void> vote(String id, int delta) async {
    await _db.collection('questions').doc(id).update({
      'votes': FieldValue.increment(delta),
    });
  }

  Stream<Map<String, dynamic>?> userStream(String userId) {
    return _db.collection('users').doc(userId).snapshots().map((doc) => doc.data());
  }

  Stream<List<Map<String, dynamic>>> exercisesStream(String userId) {
    return _db.collection('users').doc(userId).collection('exercises')
        .orderBy('order')
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) => {'id': doc.id, ...doc.data()}).toList());
  }

  Future<void> toggleExercise(String userId, String exerciseId, bool currentStatus) async {
    await _db.collection('users').doc(userId).collection('exercises').doc(exerciseId).update({
      'done': !currentStatus,
    });
  }

  Future<bool> completeChapterAndQuiz(String userId) async {
    // Determine points based on day of week
    // Saturday = 6 (in Dart DateTime, Monday=1, Sunday=7, Saturday=6)
    int weekday = DateTime.now().weekday;
    int points = 50;
    if (weekday == 6) points = 100; // Saturday
    else if (weekday == 7) points = 80; // Sunday
    else if (weekday == 1) points = 60; // Monday

    // Update user stats
    final docRef = _db.collection('users').doc(userId);
    bool result = await _db.runTransaction((transaction) async {
      final doc = await transaction.get(docRef);
      if (!doc.exists) return false;
      
      int currentBooks = doc.data()?['books'] ?? 0;
      int currentXp = doc.data()?['xp'] ?? 0;
      int currentCards = doc.data()?['cards'] ?? 0;
      
      int nextChapter = currentBooks + 1;
      bool milestoneHit = nextChapter % 3 == 0;
      
      transaction.update(docRef, {
        'books': nextChapter,
        'xp': currentXp + points,
        'cards': milestoneHit ? currentCards + 1 : currentCards,
      });
      return milestoneHit;
    });
    
    // Also reset exercises for the next chapter
    final exercises = await _db.collection('users').doc(userId).collection('exercises').get();
    for (var ex in exercises.docs) {
      await ex.reference.update({'done': false});
    }
    
    return result;
  }

  Stream<List<Map<String, dynamic>>> get milestonesStream {
    return _db.collection('milestones')
        .orderBy('order')
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) => {'id': doc.id, ...doc.data()}).toList());
  }

  Future<void> createUserDocument(String userId, String name) async {
    final docRef = _db.collection('users').doc(userId);
    final doc = await docRef.get();
    if (!doc.exists) {
      await docRef.set({
        'name': name.isEmpty ? 'Reader' : name,
        'xp': 0,
        'books': 0,
        'totalPages': 0,
        'rank': 4,
        'streak': 0,
        'cards': 0,
      });

      // Add default exercises for Chapter 1
      final List<Map<String, dynamic>> defaultExercises = [
        {'label': 'Download IDE Netbeans', 'done': false, 'order': 1},
        {'label': 'Read the chapter', 'done': false, 'order': 2},
        {'label': 'Run the "Sharpen your pencil" code examples', 'done': false, 'order': 3},
        {'label': 'Complete all "Be the compiler" puzzles', 'done': false, 'order': 4},
        {'label': 'Review the crossword puzzle', 'done': false, 'order': 5},
      ];
      for (var ex in defaultExercises) {
        await docRef.collection('exercises').add(ex);
      }
    }
  }

  Future<void> seedDatabase() async {
    // Only seed if empty
    var questions = await _db.collection('questions').limit(1).get();
    if (questions.docs.isEmpty) {
      final List<Map<String, dynamic>> initialQuestions = [
        {'author': 'Layla M.', 'avatar': 'L', 'text': 'How do instance variables differ from local variables in terms of scope and lifetime?', 'votes': 8, 'voted': false},
        {'author': 'Omar K.', 'avatar': 'O', 'text': 'What is the difference between pass-by-value and pass-by-reference in Java?', 'votes': 6, 'voted': false},
        {'author': 'Sara T.', 'avatar': 'S', 'text': 'Can you explain encapsulation with a real-world analogy?', 'votes': 5, 'voted': true},
        {'author': 'Zaid A.', 'avatar': 'Z', 'text': 'Why does Java not support multiple inheritance with classes but allows it with interfaces?', 'votes': 4, 'voted': false},
        {'author': 'Hassan B.', 'avatar': 'H', 'text': 'What happens in memory when you create an object with the new keyword?', 'votes': 4, 'voted': false},
      ];
      for (var q in initialQuestions) {
        var doc = _db.collection('questions').doc();
        q['id'] = doc.id;
        await doc.set(q);
      }
    }

    var leaders = await _db.collection('leaders').limit(1).get();
    if (leaders.docs.isEmpty) {
      final List<Map<String, dynamic>> initialLeaders = [
        {'name': 'Omar', 'av': 'OK', 'xp': 1500, 'cards': 2, 'streak': 7, 'rank': 1},
        {'name': 'Sarah', 'av': 'SM', 'xp': 1200, 'cards': 1, 'streak': 5, 'rank': 2},
        {'name': 'Zaid', 'av': 'ZA', 'xp': 1150, 'cards': 1, 'streak': 4, 'rank': 3},
      ];
      for (var l in initialLeaders) {
        var doc = _db.collection('leaders').doc();
        await doc.set(l);
      }
    }

    var milestones = await _db.collection('milestones').limit(1).get();
    if (milestones.docs.isEmpty) {
      final List<Map<String, dynamic>> ms = [
        {
          'label': 'Java Apprentice', 'range': 'Ch 1–3', 'icon': '☕', 'earned': true, 'num': '001',
          'rarity': 'Common', 'rarityColor': 0xFF1A6B58,
          'bg': [0xFF0B3D2E, 0xFF082C20], 'accent': 0xFF1A6B58, 'accentGlow': 0xFFE6F5F1,
          'pattern': 'circuit', 'xp': 450, 'power': 3, 'order': 1,
        },
        {
          'label': 'OOP Explorer', 'range': 'Ch 4–6', 'icon': '🔭', 'earned': true, 'num': '002',
          'rarity': 'Uncommon', 'rarityColor': 0xFF5B8FD4,
          'bg': [0xFF1A2840, 0xFF0F1C30], 'accent': 0xFF5B8FD4, 'accentGlow': 0xFF4A7EC4,
          'pattern': 'dots', 'xp': 520, 'power': 3, 'order': 2,
        },
        {
          'label': 'Polymorphist', 'range': 'Ch 7–9', 'icon': '🧬', 'earned': true, 'num': '003',
          'rarity': 'Rare', 'rarityColor': 0xFF6E5FAD,
          'bg': [0xFF251A3A, 0xFF180F28], 'accent': 0xFF6E5FAD, 'accentGlow': 0xFF8B7CC8,
          'pattern': 'hex', 'xp': 610, 'power': 4, 'order': 3,
        },
        {
          'label': 'Stream Rider', 'range': 'Ch 10–12', 'icon': '🌊', 'earned': true, 'num': '004',
          'rarity': 'Rare', 'rarityColor': 0xFF3A9BB5,
          'bg': [0xFF0F2D38, 0xFF081C24], 'accent': 0xFF3A9BB5, 'accentGlow': 0xFF2A8BA5,
          'pattern': 'wave', 'xp': 680, 'power': 4, 'order': 4,
        },
        {
          'label': 'Exception Tamer', 'range': 'Ch 13–15', 'icon': '🛡️', 'earned': false, 'num': '005',
          'rarity': 'Epic', 'rarityColor': 0xFFC0673A,
          'bg': [0xFF3A1A0A, 0xFF280F04], 'accent': 0xFFC0673A, 'accentGlow': 0xFFE07840,
          'pattern': 'circuit', 'xp': 750, 'power': 4, 'order': 5,
        },
        {
          'label': 'Java Master', 'range': 'Ch 16–18', 'icon': '🏆', 'earned': false, 'num': '006',
          'rarity': 'Legendary', 'rarityColor': 0xFFC98A0A,
          'bg': [0xFF2A1F00, 0xFF1A1200], 'accent': 0xFFC98A0A, 'accentGlow': 0xFFF5D060,
          'pattern': 'starburst', 'xp': 999, 'power': 5, 'order': 6,
        },
      ];
      for (var m in ms) {
        await _db.collection('milestones').add(m);
      }
    }
  }
}
