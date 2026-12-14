import 'package:intl/intl.dart';
import 'package:sprout/core/constants.dart';

/// Formatting and gamification helper utilities.
abstract final class AppUtils {
  /// Formats a [Duration] as HH:MM:SS for the live OJT timer.
  static String formatTimer(Duration d) {
    final hours = d.inHours.toString().padLeft(2, '0');
    final minutes = (d.inMinutes % 60).toString().padLeft(2, '0');
    final seconds = (d.inSeconds % 60).toString().padLeft(2, '0');
    return '$hours:$minutes:$seconds';
  }

  /// Formats decimal hours cleanly (e.g., 42h or 42.5h).
  static String formatHours(double hours) {
    if (hours == hours.roundToDouble()) {
      return '${hours.toInt()}h';
    }
    return '${hours.toStringAsFixed(1)}h';
  }

  /// Formats a date as "Dec 14, 2026".
  static String formatShortDate(DateTime date) =>
      DateFormat('MMM d, y').format(date);

  /// Formats a date as "Mon, Dec 14".
  static String formatWeekdayDate(DateTime date) =>
      DateFormat('EEE, MMM d').format(date);

  /// Strips time components so two dates can be compared by calendar day.
  static DateTime dateOnly(DateTime date) =>
      DateTime(date.year, date.month, date.day);

  /// Returns true if two dates fall on the same calendar day.
  static bool isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  /// Resolves the student's current rank based on total XP.
  static RankInfo rankForXp(int xp) {
    RankInfo current = AppConstants.ranks.first;
    for (final rank in AppConstants.ranks) {
      if (xp >= rank.minXp) {
        current = rank;
      }
    }
    return current;
  }

  /// Numeric level (1+) calculated every 150 XP.
  static int levelForXp(int xp) => (xp ~/ 150) + 1;

  /// Progress (0.0 to 1.0) toward the next level.
  static double levelProgress(int xp) => (xp % 150) / 150.0;

  /// Picks a consistent tip of the day based on the calendar date.
  static String tipOfTheDay([DateTime? now]) {
    final d = now ?? DateTime.now();
    final daySeed = d.year * 366 + d.month * 31 + d.day;
    return AppConstants.dailyTips[daySeed % AppConstants.dailyTips.length];
  }
}
