/// Chapter schedule logic.
///
/// The club runs on a real calendar. Chapter 1 opened on Saturday
/// Aug 1, 2026; each subsequent chapter opens exactly 7 days later
/// (the following Saturday).
///
/// A late member can catch up: every chapter whose opening Saturday
/// has already arrived is reachable, but only sequentially — chapter N+1
/// opens for them only after chapter N is finished.
///
/// XP rules for completing a chapter (relative to that chapter's opening Saturday):
///   Day 0 (Saturday) → 100 XP
///   Day 1 (Sunday)   →  80 XP
///   Day 2 (Monday)   →  60 XP
///   Any other day    →  50 XP

class ChapterSchedule {
  /// Fixed real-calendar anchor: the Saturday Chapter 1 opens on.
  static final DateTime clubStart = DateTime(2026, 8, 1);

  static DateTime _day(DateTime now) => DateTime(now.year, now.month, now.day);

  /// Returns the real-calendar date on which [chapterNum] (1-based) opens.
  static DateTime openDate(int chapterNum, {DateTime? now}) {
    return DateTime(clubStart.year, clubStart.month, clubStart.day)
        .add(Duration(days: (chapterNum - 1) * 7));
  }

  /// Whether [chapterNum] is currently open (its Saturday has arrived).
  static bool isOpen(int chapterNum, {DateTime? now}) {
    final d = _day(now ?? DateTime.now());
    return !openDate(chapterNum).isAfter(d);
  }

  /// XP earned for completing [chapterNum] right now.
  /// Returns 100 on the chapter's opening Saturday, 80 on Sunday, 60 on Monday,
  /// and 50 on any later day — even if this is a different chapter's window.
  static int earnedXP(int chapterNum, {DateTime? now}) {
    final d = _day(now ?? DateTime.now());
    final daysDiff = d.difference(openDate(chapterNum)).inDays;
    if (daysDiff < 0) return 50;  // shouldn't happen, but safe default
    if (daysDiff == 0) return 100; // Saturday (opening day)
    if (daysDiff == 1) return 80;  // Sunday
    if (daysDiff == 2) return 60;  // Monday
    return 50;                      // any other day (late joiner or lazy)
  }

  static const List<String> _months = ['', 'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
  static const List<String> _weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

  /// Human-readable open date string, e.g. "Opens Sat 8 Aug 2026".
  static String openDateLabel(int chapterNum, {DateTime? now}) {
    final d = openDate(chapterNum);
    return 'Opens ${_weekdays[d.weekday - 1]} ${d.day} ${_months[d.month]} ${d.year}';
  }
}
