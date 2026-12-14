import 'dart:math';

import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:percent_indicator/percent_indicator.dart';
import 'package:sprout/core/app_assets.dart';
import 'package:sprout/core/constants.dart';
import 'package:sprout/core/shop_catalog.dart';
import 'package:sprout/core/theme.dart';
import 'package:sprout/core/utils.dart';
import 'package:sprout/data/models/ojt_log.dart';
import 'package:sprout/data/providers/sprout_providers.dart';
import 'package:sprout/features/milestones/milestone_modal.dart';
import 'package:sprout/features/path/background/path_background.dart';
import 'package:sprout/features/shop/shop_screen.dart';
import 'package:sprout/shared/chunky_button.dart';
import 'package:sprout/shared/chunky_card.dart';
import 'package:sprout/shared/mascot_bubble.dart';
import 'package:sprout/shared/streak_chip.dart';
import 'package:sprout/shared/xp_chip.dart';

/// Duolingo-style Home / Path screen displaying a winding vertical path of
/// weekly OJT nodes, progress ring, streak, XP, and hours logged.
class PathScreen extends ConsumerStatefulWidget {
  const PathScreen({
    super.key,
    required this.onOpenHelpTips,
  });

  final VoidCallback onOpenHelpTips;

  @override
  ConsumerState<PathScreen> createState() => _PathScreenState();
}

class _PathScreenState extends ConsumerState<PathScreen> {
  final _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final profile = ref.watch(profileProvider);
    final logs = ref.watch(logsProvider);
    final totalHours = ref.watch(totalHoursProvider);
    final totalXp = ref.watch(totalXpProvider);
    final streak = ref.watch(streakDaysProvider);

    final progress = profile.requiredHours > 0
        ? (totalHours / profile.requiredHours).clamp(0.0, 1.0)
        : 0.0;
    final rank = AppUtils.rankForXp(totalXp);

    // Build weekly path nodes based on ~40 hours per week.
    final totalWeeks = (profile.requiredHours / 40).ceil().clamp(4, 14);
    final completedWeeks = (totalHours / 40).floor().clamp(0, totalWeeks);
    final currentWeekIndex =
        completedWeeks < totalWeeks ? completedWeeks : totalWeeks - 1;

    // Group logs by week index relative to startDate.
    final logsByWeek = <int, List<OjtLog>>{};
    for (final log in logs) {
      final daysDiff =
          AppUtils.dateOnly(log.date).difference(AppUtils.dateOnly(profile.startDate)).inDays;
      final weekIdx = (daysDiff ~/ 7).clamp(0, totalWeeks - 1);
      logsByWeek.putIfAbsent(weekIdx, () => []).add(log);
    }

    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          controller: _scrollController,
          slivers: [
            // Sticky gamified top stats bar
            SliverAppBar(
              pinned: true,
              toolbarHeight: 64,
              backgroundColor: Theme.of(context).scaffoldBackgroundColor,
              titleSpacing: 16,
              title: Row(
                children: [
                  StreakChip(days: streak, compact: true),
                  const SizedBox(width: 8),
                  GestureDetector(
                    onTap: () {
                      HapticFeedback.selectionClick();
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => const ShopScreen(),
                        ),
                      );
                    },
                    child: XpChip(xp: totalXp, compact: true),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: context.isDark
                          ? context.accent.withValues(alpha: 0.2)
                          : context.accentSoft,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: context.accent, width: 2),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.schedule_rounded,
                          color: context.accentShadow,
                          size: 17,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '${AppUtils.formatHours(totalHours)}/${profile.requiredHours.toInt()}h',
                          style: TextStyle(
                            color: context.isDark
                                ? context.accentLight
                                : context.accentShadow,
                            fontWeight: FontWeight.w900,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    onPressed: widget.onOpenHelpTips,
                    tooltip: 'Inty\'s Tips & Help',
                    icon: const Icon(
                      Icons.lightbulb_rounded,
                      color: AppColors.amberShadow,
                      size: 26,
                    ),
                  ),
                ],
              ),
              bottom: PreferredSize(
                preferredSize: const Size.fromHeight(2),
                child: Container(height: 2, color: context.cardBorder),
              ),
            ),

            // Inty greeting, progress ring card, and winding path of weekly
            // nodes—all sharing the 2D illustrated OJT landscape behind them.
            SliverToBoxAdapter(
              child: Stack(
                alignment: Alignment.topCenter,
                children: [
                  Positioned.fill(
                    child: PathBackground(
                      scrollController: _scrollController,
                      totalWeeks: totalWeeks,
                      completedWeeks: completedWeeks,
                      headerOffsetEstimate: 0.0,
                    ),
                  ),
                  SizedBox(
                    width: double.infinity,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 36),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          _OjtHeroBanner(
                            rank: rank,
                            level: AppUtils.levelForXp(totalXp),
                            levelProgress: AppUtils.levelProgress(totalXp),
                            xpToNextLevel: 150 - (totalXp % 150),
                            company: profile.company.isEmpty
                                ? 'My OJT Journey'
                                : profile.company,
                            progress: progress,
                            remainingHours: (profile.requiredHours - totalHours)
                                .clamp(0, profile.requiredHours),
                            currentWeek: currentWeekIndex + 1,
                            totalWeeks: totalWeeks,
                          ),
                          const SizedBox(height: 14),
                          MascotBubble(
                            assetPath: AppAssets.intyStandStill,
                            title: 'Week ${currentWeekIndex + 1} in progress!',
                            message: streak > 0
                                ? 'You\'re on a $streak-day streak, ${profile.name.split(' ').first}! Tap any green node below to inspect your logs.'
                                : 'Ready to grow today, ${profile.name.split(' ').first}? Clock in or write a quick journal to start a streak!',
                          ),
                          const SizedBox(height: 20),
                          ...List.generate(
                            totalWeeks + 1, // +1 for final graduation trophy
                            (index) {
                              final isFinalTrophy = index == totalWeeks;
                              final status = isFinalTrophy
                                  ? (progress >= 1.0
                                      ? _NodeStatus.completed
                                      : _NodeStatus.locked)
                                  : (index < completedWeeks
                                      ? _NodeStatus.completed
                                      : (index == currentWeekIndex
                                          ? _NodeStatus.current
                                          : _NodeStatus.locked));

                              // Gentle winding horizontal offset centered on screen
                              final wave = sin(index * 1.05);
                              final horizontalOffset = wave * 64.0;
                              final weekLogs = isFinalTrophy
                                  ? const <OjtLog>[]
                                  : (logsByWeek[index] ?? const <OjtLog>[]);
                              final weekHours = weekLogs.fold<double>(
                                0.0,
                                (sum, l) => sum + l.hoursLogged,
                              );

                              return _WindingPathNode(
                                index: index,
                                isFinalTrophy: isFinalTrophy,
                                status: status,
                                horizontalOffset: horizontalOffset,
                                weekHours: weekHours,
                                showConnectorBelow: index < totalWeeks,
                                mascotAsset: ShopCatalog.mascotAssetFor(
                                  profile.equippedMascotId,
                                ),
                                onTap: () {
                                  HapticFeedback.mediumImpact();
                                  if (isFinalTrophy) {
                                    if (progress >= 1.0) {
                                      showMilestoneModal(
                                        context,
                                        title: 'OJT Completed!',
                                        subtitle:
                                            'You finished all ${profile.requiredHours.toInt()} hours at ${profile.company}!',
                                        xpGained: 250,
                                        badgeLabel: 'Completed OJT',
                                      );
                                    } else {
                                      _showLockedSnack(
                                        context,
                                        'Finish all ${profile.requiredHours.toInt()}h to unlock the Graduation Trophy!',
                                      );
                                    }
                                    return;
                                  }

                                  if (status == _NodeStatus.locked) {
                                    _showLockedSnack(
                                      context,
                                      'Keep logging hours to unlock Week ${index + 1}!',
                                    );
                                    return;
                                  }

                                  _showWeekLogsSheet(
                                    context,
                                    ref,
                                    weekNumber: index + 1,
                                    logs: weekLogs,
                                    weekHours: weekHours,
                                  );
                                },
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showLockedSnack(BuildContext context, String text) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: AppColors.textPrimary,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          content: Text(
            text,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      );
  }

  void _showWeekLogsSheet(
    BuildContext context,
    WidgetRef ref, {
    required int weekNumber,
    required List<OjtLog> logs,
    required double weekHours,
  }) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: context.cardSurface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return DraggableScrollableSheet(
          initialChildSize: 0.62,
          minChildSize: 0.4,
          maxChildSize: 0.88,
          expand: false,
          builder: (_, scrollController) {
            return Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 44,
                      height: 5,
                      decoration: BoxDecoration(
                        color: ctx.cardBorder,
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Week $weekNumber Logs',
                              style: Theme.of(ctx).textTheme.headlineSmall,
                            ),
                            Text(
                              '${AppUtils.formatHours(weekHours)} logged • ${logs.length} ${logs.length == 1 ? 'entry' : 'entries'}',
                              style: Theme.of(ctx).textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                      XpChip(
                        xp: logs.fold<int>(0, (s, l) => s + l.xpEarned),
                        compact: true,
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Expanded(
                    child: logs.isEmpty
                        ? Center(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Image.asset(
                                  AppAssets.intyCoffeeBreak,
                                  width: 120,
                                  height: 120,
                                ),
                                const SizedBox(height: 12),
                                Text(
                                  'No logs recorded for Week $weekNumber yet.',
                                  style: Theme.of(ctx).textTheme.titleMedium,
                                  textAlign: TextAlign.center,
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  'Head over to the Log tab to clock in or write a daily journal!',
                                  style: Theme.of(ctx).textTheme.bodySmall,
                                  textAlign: TextAlign.center,
                                ),
                              ],
                            ),
                          )
                        : ListView.separated(
                            controller: scrollController,
                            itemCount: logs.length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(height: 10),
                            itemBuilder: (_, i) {
                              final log = logs[i];
                              return ChunkyCard(
                                padding: const EdgeInsets.all(14),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Text(
                                          AppUtils.formatWeekdayDate(log.date),
                                          style: Theme.of(ctx)
                                              .textTheme
                                              .titleSmall
                                              ?.copyWith(
                                                color: AppColors.primary,
                                                fontWeight: FontWeight.w800,
                                              ),
                                        ),
                                        const Spacer(),
                                        Text(
                                          AppUtils.formatHours(log.hoursLogged),
                                          style: Theme.of(ctx)
                                              .textTheme
                                              .titleSmall,
                                        ),
                                        const SizedBox(width: 8),
                                        Text(
                                          '+${log.xpEarned} XP',
                                          style: const TextStyle(
                                            color: AppColors.amberShadow,
                                            fontWeight: FontWeight.w900,
                                            fontSize: 12,
                                          ),
                                        ),
                                      ],
                                    ),
                                    if (log.tasksDone.isNotEmpty) ...[
                                      const SizedBox(height: 6),
                                      Text(
                                        log.tasksDone,
                                        style: Theme.of(ctx)
                                            .textTheme
                                            .bodyMedium,
                                      ),
                                    ],
                                    if (log.whatILearned.isNotEmpty) ...[
                                      const SizedBox(height: 6),
                                      Text(
                                        'Learned: ${log.whatILearned}',
                                        style: Theme.of(ctx)
                                            .textTheme
                                            .bodySmall,
                                      ),
                                    ],
                                  ],
                                ),
                              );
                            },
                          ),
                  ),
                  const SizedBox(height: 12),
                  ChunkyButton(
                    label: 'LOG HOURS / JOURNAL',
                    icon: Icons.edit_note_rounded,
                    onPressed: () {
                      Navigator.of(ctx).pop();
                      ref.read(navIndexProvider.notifier).setIndex(1);
                    },
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}

enum _NodeStatus { completed, current, locked }

class _WindingPathNode extends StatelessWidget {
  const _WindingPathNode({
    required this.index,
    required this.isFinalTrophy,
    required this.status,
    required this.horizontalOffset,
    required this.weekHours,
    required this.showConnectorBelow,
    required this.mascotAsset,
    required this.onTap,
  });

  final int index;
  final bool isFinalTrophy;
  final _NodeStatus status;
  final double horizontalOffset;
  final double weekHours;
  final bool showConnectorBelow;
  final String mascotAsset;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final bgColor = switch (status) {
      _NodeStatus.completed => context.accent,
      _NodeStatus.current => context.accent,
      _NodeStatus.locked =>
        context.isDark ? AppColors.darkBorder : AppColors.locked,
    };
    final shadowColor = switch (status) {
      _NodeStatus.completed => context.accentShadow,
      _NodeStatus.current => context.accentShadow,
      _NodeStatus.locked =>
        context.isDark ? const Color(0xFF1F303A) : AppColors.lockedShadow,
    };

    final iconData = isFinalTrophy
        ? Icons.emoji_events_rounded
        : switch (status) {
            _NodeStatus.completed => Icons.check_rounded,
            _NodeStatus.current => Icons.star_rounded,
            _NodeStatus.locked => Icons.lock_rounded,
          };

    final iconColor = status == _NodeStatus.locked
        ? context.mutedText
        : (isFinalTrophy ? AppColors.amber : Colors.white);

    final nodeButton = GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          if (status == _NodeStatus.current)
            Container(
              margin: const EdgeInsets.only(bottom: 6),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: context.cardSurface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: context.accent, width: 2),
              ),
              child: Text(
                'CURRENT',
                style: TextStyle(
                  color: context.accent,
                  fontWeight: FontWeight.w900,
                  fontSize: 11,
                  letterSpacing: 0.8,
                ),
              ),
            )
                .animate(onPlay: (c) => c.repeat(reverse: true))
                .moveY(begin: 0, end: -4, duration: 900.ms),
          Stack(
            alignment: Alignment.center,
            clipBehavior: Clip.none,
            children: [
              if (status == _NodeStatus.current)
                Container(
                  width: 96,
                  height: 96,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: context.accentLight,
                      width: 4,
                    ),
                  ),
                )
                    .animate(onPlay: (c) => c.repeat(reverse: true))
                    .scale(
                      begin: const Offset(0.95, 0.95),
                      end: const Offset(1.06, 1.06),
                      duration: 1000.ms,
                    ),
              Container(
                width: isFinalTrophy ? 84 : 76,
                height: isFinalTrophy ? 84 : 76,
                decoration: BoxDecoration(
                  color: bgColor,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: shadowColor,
                      offset: const Offset(0, 6),
                      blurRadius: 0,
                    ),
                  ],
                ),
                child: Icon(
                  iconData,
                  size: isFinalTrophy ? 40 : 36,
                  color: iconColor,
                ),
              ),
              if (status == _NodeStatus.current)
                Positioned(
                  right: horizontalOffset > 0 ? 96 : null,
                  left: horizontalOffset <= 0 ? 96 : null,
                  child: Image.asset(
                    mascotAsset,
                    width: 96,
                    height: 96,
                    fit: BoxFit.contain,
                  )
                      .animate(onPlay: (c) => c.repeat(reverse: true))
                      .moveY(begin: 0, end: -6, duration: 1100.ms),
                ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            isFinalTrophy ? 'OJT Graduation' : 'Week ${index + 1}',
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  color: status == _NodeStatus.locked
                      ? context.mutedText
                      : Theme.of(context).colorScheme.onSurface,
                  fontWeight: FontWeight.w800,
                ),
          ),
          if (!isFinalTrophy && weekHours > 0)
            Text(
              '${AppUtils.formatHours(weekHours)} done',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: context.accent,
                    fontWeight: FontWeight.w800,
                  ),
            ),
        ],
      ),
    );

    return Column(
      children: [
        Transform.translate(
          offset: Offset(horizontalOffset, 0),
          child: nodeButton,
        ),
        if (showConnectorBelow)
          Container(
            width: 6,
            height: 28,
            margin: const EdgeInsets.symmetric(vertical: 4),
            decoration: BoxDecoration(
              color: status == _NodeStatus.completed
                  ? context.accentLight
                  : context.cardBorder,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
      ],
    );
  }
}

class _OjtHeroBanner extends StatelessWidget {
  const _OjtHeroBanner({
    required this.rank,
    required this.level,
    required this.levelProgress,
    required this.xpToNextLevel,
    required this.company,
    required this.progress,
    required this.remainingHours,
    required this.currentWeek,
    required this.totalWeeks,
  });

  final RankInfo rank;
  final int level;
  final double levelProgress;
  final int xpToNextLevel;
  final String company;
  final double progress;
  final double remainingHours;
  final int currentWeek;
  final int totalWeeks;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: context.accentShadow,
            offset: const Offset(0, 5),
            blurRadius: 0,
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                context.accentLight,
                context.accent,
                context.accentShadow,
              ],
            ),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: context.accentShadow,
              width: 2.5,
            ),
          ),
          child: Stack(
            children: [
              // Playful translucent background circles & rank watermark
              Positioned(
                top: -26,
                right: -18,
                child: Container(
                  width: 112,
                  height: 112,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withValues(alpha: 0.12),
                  ),
                ),
              ),
              Positioned(
                bottom: -30,
                left: -20,
                child: Container(
                  width: 96,
                  height: 96,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.leafAccent.withValues(alpha: 0.22),
                  ),
                ),
              ),
              Positioned(
                top: 10,
                right: 12,
                child: Transform.rotate(
                  angle: 0.22,
                  child: Icon(
                    rank.icon,
                    size: 62,
                    color: Colors.white.withValues(alpha: 0.13),
                  ),
                ),
              ),
              Positioned(
                top: 14,
                right: 20,
                child: Icon(
                  Icons.auto_awesome_rounded,
                  size: 18,
                  color: AppColors.amber.withValues(alpha: 0.9),
                )
                    .animate(onPlay: (c) => c.repeat(reverse: true))
                    .scale(
                      begin: const Offset(0.85, 0.85),
                      end: const Offset(1.18, 1.18),
                      duration: 1400.ms,
                    ),
              ),

              // Main content
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
                child: Column(
                  children: [
                    Row(
                      children: [
                        // Chunky glowing OJT progress ring
                        Container(
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.white.withValues(alpha: 0.16),
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.28),
                              width: 2,
                            ),
                          ),
                          child: CircularPercentIndicator(
                            radius: 40,
                            lineWidth: 9,
                            animation: true,
                            animationDuration: 700,
                            percent: progress,
                            circularStrokeCap: CircularStrokeCap.round,
                            backgroundColor:
                                Colors.white.withValues(alpha: 0.24),
                            progressColor: AppColors.amber,
                            center: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  '${(progress * 100).round()}%',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w900,
                                    fontSize: 18,
                                    height: 1.0,
                                  ),
                                ),
                                const SizedBox(height: 1),
                                const Text(
                                  'OJT',
                                  style: TextStyle(
                                    color: AppColors.primarySoft,
                                    fontWeight: FontWeight.w900,
                                    fontSize: 10,
                                    letterSpacing: 0.8,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Golden chunky Rank & Level pill
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.amber,
                                  borderRadius: BorderRadius.circular(12),
                                  boxShadow: const [
                                    BoxShadow(
                                      color: AppColors.amberShadow,
                                      offset: Offset(0, 2.5),
                                      blurRadius: 0,
                                    ),
                                  ],
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      rank.icon,
                                      size: 14,
                                      color: AppColors.textPrimary,
                                    ),
                                    const SizedBox(width: 5),
                                    Text(
                                      '${rank.name.toUpperCase()} • LVL $level',
                                      style: const TextStyle(
                                        color: AppColors.textPrimary,
                                        fontWeight: FontWeight.w900,
                                        fontSize: 11,
                                        letterSpacing: 0.6,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                company,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w900,
                                  fontSize: 19,
                                  height: 1.15,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Wrap(
                                spacing: 6,
                                runSpacing: 4,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: [
                                  _MiniHeroPill(
                                    icon: Icons.hourglass_bottom_rounded,
                                    label:
                                        '${AppUtils.formatHours(remainingHours)} left',
                                  ),
                                  _MiniHeroPill(
                                    icon: Icons.flag_rounded,
                                    label: 'Wk $currentWeek/$totalWeeks',
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    // Mini XP level-up bar
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.bolt_rounded,
                            color: AppColors.amber,
                            size: 16,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            'LVL $level',
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w900,
                              fontSize: 11,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: LinearPercentIndicator(
                              padding: EdgeInsets.zero,
                              lineHeight: 9,
                              percent: levelProgress.clamp(0.0, 1.0),
                              barRadius: const Radius.circular(8),
                              backgroundColor:
                                  Colors.white.withValues(alpha: 0.22),
                              progressColor: AppColors.amber,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            '${xpToNextLevel}XP to LVL ${level + 1}',
                            style: const TextStyle(
                              color: AppColors.primarySoft,
                              fontWeight: FontWeight.w800,
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MiniHeroPill extends StatelessWidget {
  const _MiniHeroPill({
    required this.icon,
    required this.label,
  });

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: AppColors.primarySoft),
          const SizedBox(width: 4),
          Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w800,
              fontSize: 11.5,
            ),
          ),
        ],
      ),
    );
  }
}
