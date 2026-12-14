import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sprout/core/app_assets.dart';
import 'package:sprout/core/constants.dart';
import 'package:sprout/core/theme.dart';
import 'package:sprout/core/utils.dart';
import 'package:sprout/data/models/ojt_log.dart';
import 'package:sprout/data/providers/sprout_providers.dart';
import 'package:sprout/features/milestones/milestone_modal.dart';
import 'package:sprout/shared/chunky_button.dart';
import 'package:sprout/shared/chunky_card.dart';
import 'package:sprout/shared/mascot_bubble.dart';
import 'package:uuid/uuid.dart';

/// Daily OJT Journal featuring [AppAssets.intyTakingNotes], a 14-day calendar
/// strip, structured reflection fields, and XP rewards.
class JournalSection extends ConsumerStatefulWidget {
  const JournalSection({super.key});

  @override
  ConsumerState<JournalSection> createState() => _JournalSectionState();
}

class _JournalSectionState extends ConsumerState<JournalSection> {
  DateTime _selectedDate = AppUtils.dateOnly(DateTime.now());
  final _hoursController = TextEditingController(text: '8');
  final _tasksController = TextEditingController();
  final _learnedController = TextEditingController();
  final _challengesController = TextEditingController();

  @override
  void dispose() {
    _hoursController.dispose();
    _tasksController.dispose();
    _learnedController.dispose();
    _challengesController.dispose();
    super.dispose();
  }

  Future<void> _saveJournal() async {
    final tasks = _tasksController.text.trim();
    final learned = _learnedController.text.trim();
    final challenges = _challengesController.text.trim();

    if (tasks.isEmpty && learned.isEmpty) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            behavior: SnackBarBehavior.floating,
            backgroundColor: AppColors.error,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
            content: const Text(
              'Tell Inty at least one task done or something you learned!',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
        );
      return;
    }

    final hours =
        (double.tryParse(_hoursController.text.trim()) ?? 0.0).clamp(0.0, 16.0);
    final xpEarned = AppConstants.xpPerJournalEntry +
        (hours * AppConstants.xpPerHourLogged).round();

    final log = OjtLog(
      id: const Uuid().v4(),
      date: _selectedDate,
      hoursLogged: hours,
      tasksDone: tasks,
      whatILearned: learned,
      challenges: challenges,
      xpEarned: xpEarned,
      isJournalEntry: true,
    );

    await ref.read(logsProvider.notifier).addLog(log);

    _tasksController.clear();
    _learnedController.clear();
    _challengesController.clear();

    if (!mounted) return;
    FocusScope.of(context).unfocus();
    await showMilestoneModal(
      context,
      title: 'Journal Saved!',
      subtitle:
          'Reflection builds real career mastery. You earned XP for ${AppUtils.formatWeekdayDate(_selectedDate)}!',
      xpGained: xpEarned,
      badgeLabel: 'Daily Log',
    );
  }

  @override
  Widget build(BuildContext context) {
    final allLogs = ref.watch(logsProvider);
    final today = AppUtils.dateOnly(DateTime.now());
    final recentDays = List.generate(
      14,
      (i) => today.subtract(Duration(days: 13 - i)),
    );
    final loggedDays = allLogs.map((l) => AppUtils.dateOnly(l.date)).toSet();
    final selectedDayLogs = allLogs
        .where((l) => AppUtils.isSameDay(l.date, _selectedDate))
        .toList();

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          MascotBubble(
            assetPath: AppAssets.intyTakingNotes,
            title: 'Daily OJT Journal',
            message:
                'Jot down what you worked on for ${AppUtils.formatWeekdayDate(_selectedDate)} to earn +${AppConstants.xpPerJournalEntry} bonus XP!',
          ),
          const SizedBox(height: 16),

          // Calendar strip of past 14 days
          SizedBox(
            height: 78,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              reverse: true,
              itemCount: recentDays.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                // reverse: true means index 0 is today (rightmost visually)
                final day = recentDays[recentDays.length - 1 - index];
                final isSelected = AppUtils.isSameDay(day, _selectedDate);
                final hasLog = loggedDays.contains(day);
                final isToday = AppUtils.isSameDay(day, today);

                return GestureDetector(
                  onTap: () {
                    HapticFeedback.selectionClick();
                    setState(() => _selectedDate = day);
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 160),
                    width: 56,
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? AppColors.primary
                          : (hasLog
                              ? (context.isDark
                                  ? AppColors.primary.withValues(alpha: 0.16)
                                  : AppColors.primarySoft)
                              : context.cardSurface),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: isSelected
                            ? AppColors.primaryShadow
                            : (hasLog ? AppColors.primary : context.cardBorder),
                        width: 2,
                      ),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          isToday ? 'TODAY' : DateFormat('EEE').format(day).toUpperCase(),
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w900,
                            color: isSelected
                                ? Colors.white
                                : context.mutedText,
                          ),
                        ),
                        Text(
                          '${day.day}',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w900,
                            color: isSelected
                                ? Colors.white
                                : Theme.of(context).colorScheme.onSurface,
                          ),
                        ),
                        Container(
                          width: 7,
                          height: 7,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: hasLog
                                ? (isSelected
                                    ? AppColors.amber
                                    : AppColors.primary)
                                : Colors.transparent,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),

          const SizedBox(height: 18),

          // New journal entry card
          ChunkyCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.edit_note_rounded,
                        color: AppColors.primary, size: 24),
                    const SizedBox(width: 8),
                    Text(
                      'New Entry • ${DateFormat('MMM d').format(_selectedDate)}',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Text('Hours Worked (optional)',
                    style: Theme.of(context).textTheme.titleSmall),
                const SizedBox(height: 6),
                TextField(
                  controller: _hoursController,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(
                    hintText: 'e.g. 8 or 0 if already clocked out',
                    prefixIcon: Icon(Icons.schedule_rounded),
                    suffixText: 'hrs',
                  ),
                ),
                const SizedBox(height: 14),
                Text('Tasks Done',
                    style: Theme.of(context).textTheme.titleSmall),
                const SizedBox(height: 6),
                TextField(
                  controller: _tasksController,
                  maxLines: 3,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: const InputDecoration(
                    hintText: 'What did you build, assist with, or finish today?',
                  ),
                ),
                const SizedBox(height: 14),
                Text('What I Learned',
                    style: Theme.of(context).textTheme.titleSmall),
                const SizedBox(height: 6),
                TextField(
                  controller: _learnedController,
                  maxLines: 2,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: const InputDecoration(
                    hintText: 'New tool, workflow, or insight from your mentor...',
                  ),
                ),
                const SizedBox(height: 14),
                Text('Challenges',
                    style: Theme.of(context).textTheme.titleSmall),
                const SizedBox(height: 6),
                TextField(
                  controller: _challengesController,
                  maxLines: 2,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: const InputDecoration(
                    hintText: 'Any blockers or things to improve tomorrow?',
                  ),
                ),
                const SizedBox(height: 18),
                ChunkyButton(
                  label: 'SAVE JOURNAL ENTRY',
                  icon: Icons.check_circle_rounded,
                  onPressed: _saveJournal,
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // Logs for the selected date
          Text(
            'Entries on ${AppUtils.formatWeekdayDate(_selectedDate)}',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 10),
          if (selectedDayLogs.isEmpty)
            ChunkyCard(
              child: Row(
                children: [
                  Image.asset(
                    AppAssets.intyCoffeeBreak,
                    width: 72,
                    height: 72,
                    fit: BoxFit.contain,
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Rest day or not logged yet!',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'No logs for this date. Use the form above if you want to record a retroactive entry.',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            )
          else
            ...selectedDayLogs.map(
              (log) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: ChunkyCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.primarySoft,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              AppUtils.formatHours(log.hoursLogged),
                              style: const TextStyle(
                                color: AppColors.primaryShadow,
                                fontWeight: FontWeight.w900,
                                fontSize: 12,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            '+${log.xpEarned} XP',
                            style: const TextStyle(
                              color: AppColors.amberShadow,
                              fontWeight: FontWeight.w900,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                      if (log.tasksDone.isNotEmpty) ...[
                        const SizedBox(height: 10),
                        Text(
                          'Tasks Done',
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                fontWeight: FontWeight.w800,
                              ),
                        ),
                        const SizedBox(height: 2),
                        Text(log.tasksDone),
                      ],
                      if (log.whatILearned.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        Text(
                          'What I Learned',
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                fontWeight: FontWeight.w800,
                              ),
                        ),
                        const SizedBox(height: 2),
                        Text(log.whatILearned),
                      ],
                      if (log.challenges.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        Text(
                          'Challenges',
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                fontWeight: FontWeight.w800,
                              ),
                        ),
                        const SizedBox(height: 2),
                        Text(log.challenges),
                      ],
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
