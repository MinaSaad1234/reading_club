/// Chapter schedule logic.
///
/// Chapter 1 opens on the most recent Saturday at or before today.
/// Each subsequent chapter opens 7 days later (the next Saturday).
///
/// XP rules for completing a chapter (relative to that chapter's opening Saturday):
///   Day 0 (Saturday) → 100 XP
///   Day 1 (Sunday)   →  80 XP
///   Day 2 (Monday)   →  60 XP
///   Any other day    →  50 XP

class ChapterSchedule {
  /// Returns midnight (start) of the most recent Saturday on or before [now].
  static DateTime previousSaturday({DateTime? now}) {
    final today = now ?? DateTime.now();
    final d = DateTime(today.year, today.month, today.day); // strip time
    // Dart weekday: Mon=1 … Sat=6, Sun=7
    // Days to go back to reach Saturday:
    // Sat(6)=0, Sun(7)=1, Mon(1)=2, Tue(2)=3, Wed(3)=4, Thu(4)=5, Fri(5)=6
    final daysBack = d.weekday == 6 ? 0 : (d.weekday == 7 ? 1 : d.weekday + 1);
    return d.subtract(Duration(days: daysBack));
  }

  /// Returns the Saturday on which [chapterNum] (1-based) opens.
  static DateTime openDate(int chapterNum, {DateTime? now}) {
    final base = previousSaturday(now: now);
    return base.add(Duration(days: (chapterNum - 1) * 7));
  }

  /// Whether [chapterNum] is currently open (its Saturday has arrived).
  static bool isOpen(int chapterNum, {DateTime? now}) {
    final today = DateTime.now();
    final d = DateTime(today.year, today.month, today.day);
    return !openDate(chapterNum, now: now).isAfter(d);
  }

  /// XP earned for completing [chapterNum] right now.
  static int earnedXP(int chapterNum, {DateTime? now}) {
    final today = DateTime.now();
    final open = openDate(chapterNum, now: now);
    final d = DateTime(today.year, today.month, today.day);
    final daysDiff = d.difference(open).inDays;
    if (daysDiff == 0) return 100; // Saturday (opening day)
    if (daysDiff == 1) return 80;  // Sunday
    if (daysDiff == 2) return 60;  // Monday
    return 50;                      // any other day
  }

  /// Human-readable open date string, e.g. "Sat 9 Aug"
  static String openDateLabel(int chapterNum, {DateTime? now}) {
    final d = openDate(chapterNum, now: now);
    const months = ['', 'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return 'Opens Sat ${d.day} ${months[d.month]}';
  }
}
