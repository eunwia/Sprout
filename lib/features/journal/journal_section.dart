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
import 'package:sprout/features/journal/cute_journal_calendar.dart';
import 'package:sprout/features/milestones/milestone_modal.dart';
import 'package:sprout/shared/chunky_button.dart';
import 'package:sprout/shared/chunky_card.dart';
import 'package:sprout/shared/mascot_bubble.dart';
import 'package:uuid/uuid.dart';

/// Daily OJT Journal featuring [AppAssets.intyTakingNotes], an expandable
/// calendar, entries for the selected date, and an Add Entry button that opens
/// the structured reflection sheet.
class JournalSection extends ConsumerStatefulWidget {
  const JournalSection({super.key});

  @override
  ConsumerState<JournalSection> createState() => _JournalSectionState();
}

class _JournalSectionState extends ConsumerState<JournalSection> {
  DateTime _selectedDate = AppUtils.dateOnly(DateTime.now());

  Future<void> _openNewEntrySheet() async {
    HapticFeedback.selectionClick();
    final savedXp = await showModalBottomSheet<int>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) => _NewJournalEntrySheet(
        selectedDate: _selectedDate,
        onSave: (hours, tasks, learned, challenges) async {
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
          return xpEarned;
        },
      ),
    );

    if (savedXp == null || !mounted) return;
    await showMilestoneModal(
      context,
      title: 'Journal Saved!',
      subtitle:
          'Reflection builds real career mastery. You earned XP for ${AppUtils.formatWeekdayDate(_selectedDate)}!',
      xpGained: savedXp,
      badgeLabel: 'Daily Log',
    );
  }

  @override
  Widget build(BuildContext context) {
    final allLogs = ref.watch(logsProvider);
    final loggedDays = allLogs.map((l) => AppUtils.dateOnly(l.date)).toSet();
    final selectedDayLogs = allLogs
        .where((l) => AppUtils.isSameDay(l.date, _selectedDate))
        .toList();

    return Stack(
      children: [
        SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. Inty mascot bubble
              MascotBubble(
                assetPath: AppAssets.intyTakingNotes,
                title: 'Daily OJT Journal',
                message:
                    'Jot down what you worked on for ${AppUtils.formatWeekdayDate(_selectedDate)} to earn +${AppConstants.xpPerJournalEntry} bonus XP!',
              ),
              const SizedBox(height: 16),

              // 2. Expandable cute calendar container
              CuteJournalCalendar(
                selectedDate: _selectedDate,
                loggedDays: loggedDays,
                onDateSelected: (day) => setState(() => _selectedDate = day),
              ),
              const SizedBox(height: 20),

              // 3. Entries on the selected date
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
                              'No logs for this date. Tap the + Add Entry button below to record an entry.',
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
                              style: Theme.of(context)
                                  .textTheme
                                  .bodySmall
                                  ?.copyWith(fontWeight: FontWeight.w800),
                            ),
                            const SizedBox(height: 2),
                            Text(log.tasksDone),
                          ],
                          if (log.whatILearned.isNotEmpty) ...[
                            const SizedBox(height: 8),
                            Text(
                              'What I Learned',
                              style: Theme.of(context)
                                  .textTheme
                                  .bodySmall
                                  ?.copyWith(fontWeight: FontWeight.w800),
                            ),
                            const SizedBox(height: 2),
                            Text(log.whatILearned),
                          ],
                          if (log.challenges.isNotEmpty) ...[
                            const SizedBox(height: 8),
                            Text(
                              'Challenges',
                              style: Theme.of(context)
                                  .textTheme
                                  .bodySmall
                                  ?.copyWith(fontWeight: FontWeight.w800),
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
        ),

        // Floating chunky Add Entry button
        Positioned(
          right: 16,
          bottom: 16,
          child: GestureDetector(
            onTap: _openNewEntrySheet,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: AppColors.primaryShadow, width: 2),
                boxShadow: const [
                  BoxShadow(
                    color: AppColors.primaryShadow,
                    offset: Offset(0, 4),
                    blurRadius: 0,
                  ),
                ],
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.add_rounded, color: Colors.white, size: 22),
                  SizedBox(width: 6),
                  Text(
                    'Add Entry',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w900,
                      fontSize: 15,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _NewJournalEntrySheet extends StatefulWidget {
  const _NewJournalEntrySheet({
    required this.selectedDate,
    required this.onSave,
  });

  final DateTime selectedDate;
  final Future<int> Function(
    double hours,
    String tasks,
    String learned,
    String challenges,
  ) onSave;

  @override
  State<_NewJournalEntrySheet> createState() => _NewJournalEntrySheetState();
}

class _NewJournalEntrySheetState extends State<_NewJournalEntrySheet> {
  final _hoursController = TextEditingController(text: '8');
  final _tasksController = TextEditingController();
  final _learnedController = TextEditingController();
  final _challengesController = TextEditingController();
  String? _errorMessage;
  bool _isSaving = false;

  @override
  void dispose() {
    _hoursController.dispose();
    _tasksController.dispose();
    _learnedController.dispose();
    _challengesController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_isSaving) return;

    final tasks = _tasksController.text.trim();
    final learned = _learnedController.text.trim();
    final challenges = _challengesController.text.trim();

    if (tasks.isEmpty && learned.isEmpty) {
      setState(() {
        _errorMessage =
            'Tell Inty at least one task done or something you learned!';
      });
      return;
    }

    setState(() {
      _errorMessage = null;
      _isSaving = true;
    });

    final hours =
        (double.tryParse(_hoursController.text.trim()) ?? 0.0).clamp(0.0, 16.0);
    final xpEarned = await widget.onSave(hours, tasks, learned, challenges);

    if (!mounted) return;
    Navigator.of(context).pop(xpEarned);
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Container(
      margin: EdgeInsets.only(top: MediaQuery.of(context).padding.top + 24),
      decoration: BoxDecoration(
        color: context.cardSurface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(26)),
        border: Border(
          top: BorderSide(color: context.cardBorder, width: 2),
          left: BorderSide(color: context.cardBorder, width: 2),
          right: BorderSide(color: context.cardBorder, width: 2),
        ),
      ),
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(18, 12, 18, bottomInset + 22),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Drag handle
            Center(
              child: Container(
                width: 42,
                height: 5,
                decoration: BoxDecoration(
                  color: context.cardBorder,
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
            const SizedBox(height: 14),

            // Sheet header
            Row(
              children: [
                const Icon(
                  Icons.edit_note_rounded,
                  color: AppColors.primary,
                  size: 24,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'New Entry • ${DateFormat('MMM d').format(widget.selectedDate)}',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w900,
                        ),
                  ),
                ),
                GestureDetector(
                  onTap: () => Navigator.of(context).pop(),
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: context.isDark
                          ? Colors.white.withValues(alpha: 0.06)
                          : AppColors.cream,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: context.cardBorder, width: 1.5),
                    ),
                    child: Icon(
                      Icons.close_rounded,
                      size: 18,
                      color: context.mutedText,
                    ),
                  ),
                ),
              ],
            ),

            if (_errorMessage != null) ...[
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                decoration: BoxDecoration(
                  color: context.isDark
                      ? AppColors.error.withValues(alpha: 0.16)
                      : AppColors.errorSoft,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.error, width: 1.5),
                ),
                child: Text(
                  _errorMessage!,
                  style: const TextStyle(
                    color: AppColors.error,
                    fontWeight: FontWeight.w800,
                    fontSize: 13,
                  ),
                ),
              ),
            ],

            const SizedBox(height: 14),
            Text(
              'Hours Worked (optional)',
              style: Theme.of(context).textTheme.titleSmall,
            ),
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
            Text(
              'Tasks Done',
              style: Theme.of(context).textTheme.titleSmall,
            ),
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
            Text(
              'What I Learned',
              style: Theme.of(context).textTheme.titleSmall,
            ),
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
            Text(
              'Challenges',
              style: Theme.of(context).textTheme.titleSmall,
            ),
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
              label: _isSaving ? 'SAVING...' : 'SAVE JOURNAL ENTRY',
              icon: Icons.check_circle_rounded,
              onPressed: _submit,
            ),
          ],
        ),
      ),
    );
  }
}
