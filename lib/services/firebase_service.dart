import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class FirebaseService {
  static final FirebaseService _instance = FirebaseService._internal();
  factory FirebaseService() => _instance;
  FirebaseService._internal();

  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Stream<List<Map<String, dynamic>>> get questionsStream {
    final String currentUserId = FirebaseAuth.instance.currentUser?.uid ?? '';
    return _db.collection('questions')
        .orderBy('votes', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) {
              var data = doc.data();
              List upvoters = data['upvoters'] ?? [];
              data['voted'] = upvoters.contains(currentUserId);
              data['id'] = doc.id;
              return data;
            }).toList());
  }

  Stream<List<Map<String, dynamic>>> get leadersStream {
    // No orderBy here so every member appears even if some docs lack 'xp';
    // sorting by xp is done client-side in the ranking UI.
    return _db.collection('users')
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) => {'id': doc.id, ...doc.data()}).toList());
  }

  Stream<Map<String, dynamic>> get meetingConfigStream {
    return _db.collection('config').doc('meeting').snapshots().map((doc) {
      if (!doc.exists) return {'title': '', 'schedule': '', 'active': false};
      return doc.data() as Map<String, dynamic>;
    });
  }

  Stream<List<Map<String, dynamic>>> get pastMeetingsStream {
    return _db.collection('past_meetings')
        .orderBy('order', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) => {'id': doc.id, ...doc.data()}).toList());
  }

  Future<void> updateMeetingConfig(String title, String schedule, bool active, {int? timestamp, String? meetingId}) async {
    final Map<String, dynamic> data = {
      'title': title,
      'schedule': schedule,
      'active': active,
    };
    if (timestamp != null) {
      data['timestamp'] = timestamp;
    }
    if (meetingId != null && meetingId.isNotEmpty) {
      data['meetingId'] = meetingId;
    }
    await _db.collection('config').doc('meeting').set(data, SetOptions(merge: true));
  }

  Future<void> archiveMeeting(String title, String date, List<Map<String, dynamic>> questions) async {
    // Prevent duplicate archiving
    var existing = await _db.collection('past_meetings').where('title', isEqualTo: title).get();
    if (existing.docs.isNotEmpty) {
      // Already archived. Just clear the active meeting.
      await updateMeetingConfig('', '', false);
      return;
    }

    // Determine max order
    var past = await _db.collection('past_meetings').orderBy('order', descending: true).limit(1).get();
    int order = 1;
    if (past.docs.isNotEmpty) {
      order = (past.docs.first.data()['order'] ?? 0) + 1;
    }
    
    // Add to past meetings
    await _db.collection('past_meetings').add({
      'title': title,
      'date': date,
      'hasNotes': true, // or dynamically based on questions
      'order': order,
      'questions': questions,
    });

    // Clear active meeting config
    await updateMeetingConfig('', '', false);

    // Delete all current questions
    var qs = await _db.collection('questions').get();
    for (var doc in qs.docs) {
      await doc.reference.delete();
    }
  }

  Future<void> askQuestion(String text) async {
    final user = FirebaseAuth.instance.currentUser;
    var doc = _db.collection('questions').doc();
    await doc.set({
      'id': doc.id,
      'uid': user?.uid,
      'author': user?.displayName ?? 'Anonymous',
      'avatar': (user?.displayName ?? '?').substring(0, 1).toUpperCase(),
      'text': text,
      'votes': 1,
      'upvoters': [user?.uid ?? ''],
    });
  }

  Future<void> toggleVote(String id, bool isUpvoting) async {
    final String currentUserId = FirebaseAuth.instance.currentUser?.uid ?? '';
    if (currentUserId.isEmpty) return;
    
    await _db.collection('questions').doc(id).update({
      'votes': FieldValue.increment(isUpvoting ? 1 : -1),
      'upvoters': isUpvoting ? FieldValue.arrayUnion([currentUserId]) : FieldValue.arrayRemove([currentUserId]),
    });
  }

  Future<void> deleteQuestion(String id) async {
    await _db.collection('questions').doc(id).delete();
  }

  Future<void> deletePastMeeting(String id) async {
    await _db.collection('past_meetings').doc(id).delete();
  }

  Stream<Map<String, dynamic>?> userStream(String userId) {
    return _db.collection('users').doc(userId).snapshots().map((doc) => doc.exists ? doc.data() : <String, dynamic>{});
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

  Future<void> _setExercisesForChapter(String userId, int chapter) async {
    final exercisesRef = _db.collection('users').doc(userId).collection('exercises');
    final existing = await exercisesRef.get();
    for (var doc in existing.docs) {
      await doc.reference.delete();
    }
    
    List<Map<String, dynamic>> exercises = [];
    if (chapter == 1) {
      exercises = [
        {'label': 'Download IntelliJ IDEA', 'done': false, 'order': 1},
        {'label': 'Read the chapter', 'done': false, 'order': 2},
        {'label': 'Run the "Sharpen your pencil" code examples', 'done': false, 'order': 3},
        {'label': 'Complete all "Be the compiler" puzzles', 'done': false, 'order': 4},
        {'label': 'Review the crossword puzzle', 'done': false, 'order': 5},
      ];
    } else {
      exercises = [
        {'label': 'Read Chapter $chapter', 'done': false, 'order': 1},
        {'label': 'Run the "Sharpen your pencil" code examples', 'done': false, 'order': 2},
        {'label': 'Complete all "Be the compiler" puzzles', 'done': false, 'order': 3},
      ];
    }
    
    for (var ex in exercises) {
      await exercisesRef.add(ex);
    }
  }

  Future<bool> completeChapterAndQuiz(String userId, int chapterNum, {int xpPoints = 50}) async {
    final int points = xpPoints;

    // Update user stats
    final docRef = _db.collection('users').doc(userId);
    int nextChapterToSet = 1;
    bool result = await _db.runTransaction((transaction) async {
      final doc = await transaction.get(docRef);
      if (!doc.exists) return false;
      
      int currentBooks = doc.data()?['books'] ?? 0;
      
      // Prevent duplicate rewards if they already completed this chapter
      if (currentBooks >= chapterNum) {
        return false;
      }
      
      int currentXp = doc.data()?['xp'] ?? 0;
      int currentCards = doc.data()?['cards'] ?? 0;
      int currentStreak = doc.data()?['streak'] ?? 0;
      
      nextChapterToSet = currentBooks + 1;
      bool milestoneHit = nextChapterToSet % 3 == 0;
      
      transaction.update(docRef, {
        'books': nextChapterToSet,
        'xp': currentXp + points,
        'cards': milestoneHit ? currentCards + 1 : currentCards,
        'streak': currentStreak + 1,
      });
      return milestoneHit;
    });
    
    // Reset exercises for the upcoming new chapter
    int newActiveChapter = nextChapterToSet + 1;
    if (newActiveChapter > 1) {
      await _setExercisesForChapter(userId, newActiveChapter);
    }
    
    return result;
  }

  Future<bool> attendMeeting(String userId, String meetingId, bool onTime) async {
    if (!onTime) return false; // 0 points if not on time
    
    final docRef = _db.collection('users').doc(userId);
    return await _db.runTransaction((transaction) async {
      final doc = await transaction.get(docRef);
      if (!doc.exists) return false;
      
      List attended = doc.data()?['attendedMeetings'] ?? [];
      if (attended.contains(meetingId)) return false;

      int currentXp = doc.data()?['xp'] ?? 0;
      int currentStreak = doc.data()?['streak'] ?? 0;
      transaction.update(docRef, {
        'xp': currentXp + 20,
        'streak': currentStreak + 1,
        'attendedMeetings': FieldValue.arrayUnion([meetingId])
      });
      return true;
    });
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
      await _setExercisesForChapter(userId, 1);
    }
  }

  Future<void> seedDatabase() async {
    try {
      // Cleanup: remove "Discuss the chapter in the club meeting" from all existing users
      var users = await _db.collection('users').get();
    for (var u in users.docs) {
      int completedBooks = u.data()['books'] ?? 0;
      int expectedChapter = completedBooks + 1;
      
      var currentExercises = await u.reference.collection('exercises').orderBy('order').get();
      if (currentExercises.docs.isNotEmpty) {
        String firstLabel = currentExercises.docs.first.data()['label'] ?? '';
        bool mismatch = false;
        if (expectedChapter == 1 && firstLabel != 'Download IntelliJ IDEA') mismatch = true;
        if (expectedChapter > 1 && !firstLabel.contains(expectedChapter.toString())) mismatch = true;
        
        if (mismatch) {
          await _setExercisesForChapter(u.id, expectedChapter);
        }
      } else {
        await _setExercisesForChapter(u.id, expectedChapter);
      }
      var exercises = await u.reference.collection('exercises').where('label', isEqualTo: 'Discuss the chapter in the club meeting').get();
      for (var e in exercises.docs) {
        await e.reference.delete();
      }

      var netbeans = await u.reference.collection('exercises').where('label', isEqualTo: 'Download IDE Netbeans').get();
      for (var e in netbeans.docs) {
        await e.reference.update({'label': 'Download IntelliJ IDEA'});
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

    // Removed dummy past meetings seed
    } catch (e) {
      print('seedDatabase error: $e');
    }
  }

  Future<void> clearMilestonesForTesting() async {
    final users = await _db.collection('users').get();
    for (var doc in users.docs) {
      await doc.reference.update({
        'books': 0,
        'cards': 0,
        'xp': 0,
        'attendedMeetings': [],
      });

      // Delete all current exercises and reset to chapter 1
      final exercises = await doc.reference.collection('exercises').get();
      for (var ex in exercises.docs) {
        await ex.reference.delete();
      }
      await _setExercisesForChapter(doc.id, 1);
    }

    // Clear all discussion questions
    final questions = await _db.collection('questions').get();
    for (var doc in questions.docs) {
      await doc.reference.delete();
    }

    // Clear past meetings
    final past = await _db.collection('past_meetings').get();
    for (var doc in past.docs) {
      await doc.reference.delete();
    }

    // Clear active meeting config
    await updateMeetingConfig('', '', false);
  }
}
