import 'package:material_ui/material_ui.dart';

/// Gamification rules, rank definitions, badge metadata, and Inty's daily tips.
abstract final class AppConstants {
  // XP awards
  static const int xpPerHourLogged = 25;
  static const int xpPerJournalEntry = 30;
  static const int xpPerDocumentSubmitted = 20;
  static const int xpPerDocumentApproved = 50;
  static const int xpMinimumClockOut = 10;
  static const int xpPerLeafCoin = 5;

  // Hive box names
  static const String settingsBox = 'sprout_settings';
  static const String logsBox = 'sprout_logs';
  static const String requirementsBox = 'sprout_requirements';
  static const String companiesBox = 'sprout_companies';

  // Named OJT ranks based on total XP
  static const List<RankInfo> ranks = [
    RankInfo(
      name: 'Seedling',
      minXp: 0,
      maxXp: 300,
      tagline: 'Just planted and ready to grow!',
      icon: Icons.eco_rounded,
    ),
    RankInfo(
      name: 'Sprout',
      minXp: 300,
      maxXp: 900,
      tagline: 'Building strong daily OJT habits.',
      icon: Icons.spa_rounded,
    ),
    RankInfo(
      name: 'Sapling',
      minXp: 900,
      maxXp: 1800,
      tagline: 'Growing tall with real-world skills!',
      icon: Icons.park_rounded,
    ),
    RankInfo(
      name: 'Tree',
      minXp: 1800,
      maxXp: 3000,
      tagline: 'Full-grown OJT pro. Unstoppable!',
      icon: Icons.forest_rounded,
    ),
  ];

  // All earnable badges
  static const List<BadgeDefinition> badges = [
    BadgeDefinition(
      id: 'first_day',
      title: 'First Day',
      description: 'Logged your very first OJT session or journal entry.',
      icon: Icons.wb_sunny_rounded,
      color: Color(0xFF58CC02),
    ),
    BadgeDefinition(
      id: 'week_streak',
      title: '1 Week Streak',
      description: 'Maintained a 7-day OJT logging streak.',
      icon: Icons.local_fire_department_rounded,
      color: Color(0xFFFF9600),
    ),
    BadgeDefinition(
      id: 'fifty_hours',
      title: '50 Hours',
      description: 'Accumulated 50 or more OJT hours.',
      icon: Icons.timer_rounded,
      color: Color(0xFF1CB0F6),
    ),
    BadgeDefinition(
      id: 'halfway',
      title: 'Halfway',
      description: 'Reached 50% of your total required OJT hours.',
      icon: Icons.flag_rounded,
      color: Color(0xFFCE82FF),
    ),
    BadgeDefinition(
      id: 'paperwork_pro',
      title: 'Paperwork Pro',
      description: 'Got at least 4 OJT documents approved.',
      icon: Icons.verified_rounded,
      color: Color(0xFFFFC800),
    ),
    BadgeDefinition(
      id: 'completed_ojt',
      title: 'Completed OJT',
      description: 'Completed 100% of your required OJT hours!',
      icon: Icons.emoji_events_rounded,
      color: Color(0xFFFF4B4B),
    ),
  ];

  // Encouraging daily tips from Inty
  static const List<String> dailyTips = [
    'Write 2-3 bullet points right before clocking out so your weekly report practically writes itself!',
    'Don\'t be shy to ask your supervisor for feedback—it\'s the fastest way to level up.',
    'Keep digital scans of every signed DTR and MOA in one safe folder.',
    'Take short 5-minute stretch breaks every hour to keep your focus sharp.',
    'Treat every small task like a real portfolio piece. Details matter!',
    'Say good morning to your teammates—friendly habits open future career doors.',
    'Review your pending requirements every Friday so no deadline sneaks up on you.',
  ];
}

/// Describes a named OJT rank tier.
class RankInfo {
  const RankInfo({
    required this.name,
    required this.minXp,
    required this.maxXp,
    required this.tagline,
    required this.icon,
  });

  final String name;
  final int minXp;
  final int maxXp;
  final String tagline;
  final IconData icon;
}

/// Static metadata for an OJT achievement badge.
class BadgeDefinition {
  const BadgeDefinition({
    required this.id,
    required this.title,
    required this.description,
    required this.icon,
    required this.color,
  });

  final String id;
  final String title;
  final String description;
  final IconData icon;
  final Color color;
}
