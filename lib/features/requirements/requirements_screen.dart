import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:percent_indicator/percent_indicator.dart';
import 'package:sprout/core/app_assets.dart';
import 'package:sprout/core/theme.dart';
import 'package:sprout/core/utils.dart';
import 'package:sprout/data/models/requirement_item.dart';
import 'package:sprout/data/providers/sprout_providers.dart';
import 'package:sprout/features/milestones/milestone_modal.dart';
import 'package:sprout/shared/chunky_button.dart';
import 'package:sprout/shared/chunky_card.dart';
import 'package:sprout/shared/mascot_bubble.dart';
import 'package:uuid/uuid.dart';

/// Requirements & documents checklist featuring [AppAssets.intyPaperworks],
/// status chips (Todo, Submitted, Approved), due dates, and a progress bar.
class RequirementsScreen extends ConsumerStatefulWidget {
  const RequirementsScreen({super.key});

  @override
  ConsumerState<RequirementsScreen> createState() => _RequirementsScreenState();
}

class _RequirementsScreenState extends ConsumerState<RequirementsScreen> {
  RequirementStatus? _filterStatus;

  Future<void> _updateStatus(
    RequirementItem item,
    RequirementStatus nextStatus,
  ) async {
    HapticFeedback.mediumImpact();
    final xpGained = await ref
        .read(requirementsProvider.notifier)
        .setStatus(item.id, nextStatus);

    if (!mounted) return;
    if (xpGained > 0 && nextStatus == RequirementStatus.approved) {
      final approvedCount = ref
          .read(requirementsProvider)
          .where((r) => r.status == RequirementStatus.approved)
          .length;
      final isPro = approvedCount == 4;
      await showMilestoneModal(
        context,
        title: isPro ? 'Paperwork Pro!' : 'Document Approved!',
        subtitle: isPro
            ? 'You got 4 OJT documents approved—Inty is super proud of your organization!'
            : '"${item.title}" is officially approved. One step closer to graduation!',
        xpGained: xpGained,
        badgeLabel: isPro ? 'Badge Unlocked: Paperwork Pro' : 'Requirement Done',
      );
    } else if (xpGained > 0) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            behavior: SnackBarBehavior.floating,
            backgroundColor: AppColors.primary,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
            content: Text(
              'Nice! "${item.title}" marked ${nextStatus.label} (+$xpGained XP)',
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        );
    }
  }

  Future<void> _showAddRequirementDialog() async {
    final titleCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    DateTime dueDate = DateTime.now().add(const Duration(days: 14));

    final added = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => Dialog(
          backgroundColor: ctx.cardSurface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
            side: BorderSide(color: ctx.cardBorder, width: 2),
          ),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Add OJT Document',
                  style: Theme.of(ctx).textTheme.headlineSmall,
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: titleCtrl,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(
                    labelText: 'Document Title',
                    hintText: 'e.g. Certificate of Completion',
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: descCtrl,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: const InputDecoration(
                    labelText: 'Short Note',
                    hintText: 'Who needs to sign or receive it?',
                  ),
                ),
                const SizedBox(height: 12),
                ChunkyCard(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  onTap: () async {
                    final picked = await showDatePicker(
                      context: ctx,
                      initialDate: dueDate,
                      firstDate: DateTime(2020),
                      lastDate: DateTime(2032),
                    );
                    if (picked != null) {
                      setDialogState(() => dueDate = picked);
                    }
                  },
                  child: Row(
                    children: [
                      const Icon(Icons.event_rounded, color: AppColors.primary),
                      const SizedBox(width: 10),
                      Text(
                        'Due: ${AppUtils.formatShortDate(dueDate)}',
                        style: Theme.of(ctx).textTheme.titleSmall,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                ChunkyButton(
                  label: 'ADD REQUIREMENT',
                  onPressed: () {
                    if (titleCtrl.text.trim().isEmpty) return;
                    Navigator.of(ctx).pop(true);
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );

    if (added == true && titleCtrl.text.trim().isNotEmpty) {
      await ref.read(requirementsProvider.notifier).addRequirement(
            RequirementItem(
              id: const Uuid().v4(),
              title: titleCtrl.text.trim(),
              description: descCtrl.text.trim().isEmpty
                  ? 'Custom OJT requirement'
                  : descCtrl.text.trim(),
              status: RequirementStatus.todo,
              dueDate: dueDate,
              category: 'Custom',
            ),
          );
    }

    titleCtrl.dispose();
    descCtrl.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final items = ref.watch(requirementsProvider);
    final approvedCount =
        items.where((r) => r.status == RequirementStatus.approved).length;
    final submittedCount =
        items.where((r) => r.status == RequirementStatus.submitted).length;
    final progress = items.isEmpty ? 0.0 : approvedCount / items.length;

    final visibleItems = _filterStatus == null
        ? items
        : items.where((r) => r.status == _filterStatus).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Requirements'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: IconButton.filled(
              style: IconButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
              ),
              onPressed: _showAddRequirementDialog,
              icon: const Icon(Icons.add_rounded),
              tooltip: 'Add document',
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
        children: [
          MascotBubble(
            assetPath: AppAssets.intyPaperworks,
            title: 'Paperwork Quest',
            message: approvedCount == items.length && items.isNotEmpty
                ? 'All documents approved! You\'re officially a Paperwork Pro!'
                : '$approvedCount of ${items.length} approved ($submittedCount submitted). Tap any status chip to update progress!',
          ),
          const SizedBox(height: 16),

          // Progress card
          ChunkyCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      'Approval Progress',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const Spacer(),
                    Text(
                      '${(progress * 100).round()}%',
                      style: const TextStyle(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w900,
                        fontSize: 16,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                LinearPercentIndicator(
                  padding: EdgeInsets.zero,
                  lineHeight: 16,
                  animation: true,
                  animateFromLastPercent: true,
                  percent: progress.clamp(0.0, 1.0),
                  barRadius: const Radius.circular(10),
                  backgroundColor: context.cardBorder,
                  progressColor: AppColors.primary,
                ),
              ],
            ),
          ),

          const SizedBox(height: 14),

          // Status filter chips
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _FilterPill(
                  label: 'All (${items.length})',
                  selected: _filterStatus == null,
                  onTap: () => setState(() => _filterStatus = null),
                ),
                const SizedBox(width: 8),
                ...RequirementStatus.values.map((st) {
                  final count = items.where((r) => r.status == st).length;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: _FilterPill(
                      label: '${st.label} ($count)',
                      selected: _filterStatus == st,
                      onTap: () => setState(() => _filterStatus = st),
                    ),
                  );
                }),
              ],
            ),
          ),

          const SizedBox(height: 14),

          if (visibleItems.isEmpty)
            ChunkyCard(
              child: Column(
                children: [
                  Image.asset(
                    AppAssets.intyCoffeeBreak,
                    width: 110,
                    height: 110,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Nothing in this filter!',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ],
              ),
            )
          else
            ...visibleItems.map(
              (item) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _RequirementCard(
                  item: item,
                  onStatusChanged: (st) => _updateStatus(item, st),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _RequirementCard extends StatelessWidget {
  const _RequirementCard({
    required this.item,
    required this.onStatusChanged,
  });

  final RequirementItem item;
  final ValueChanged<RequirementStatus> onStatusChanged;

  @override
  Widget build(BuildContext context) {
    final isOverdue = item.status != RequirementStatus.approved &&
        item.dueDate.isBefore(AppUtils.dateOnly(DateTime.now()));

    final accentColor = switch (item.status) {
      RequirementStatus.todo => context.mutedText,
      RequirementStatus.submitted => AppColors.amberShadow,
      RequirementStatus.approved => AppColors.primary,
    };

    return ChunkyCard(
      borderColor: item.status == RequirementStatus.approved
          ? AppColors.primary
          : context.cardBorder,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: accentColor.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  switch (item.status) {
                    RequirementStatus.todo => Icons.description_outlined,
                    RequirementStatus.submitted => Icons.hourglass_top_rounded,
                    RequirementStatus.approved => Icons.check_circle_rounded,
                  },
                  color: accentColor,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.title,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            decoration: item.status ==
                                    RequirementStatus.approved
                                ? TextDecoration.lineThrough
                                : null,
                          ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      item.description,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Icon(
                Icons.event_rounded,
                size: 16,
                color: isOverdue ? AppColors.error : context.mutedText,
              ),
              const SizedBox(width: 4),
              Text(
                'Due ${AppUtils.formatShortDate(item.dueDate)}',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: isOverdue ? AppColors.error : context.mutedText,
                      fontWeight: FontWeight.w800,
                    ),
              ),
              const Spacer(),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: context.cardBorder.withValues(alpha: 0.5),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  item.category,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                      ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: RequirementStatus.values.map((status) {
              final selected = item.status == status;
              final chipColor = switch (status) {
                RequirementStatus.todo => context.mutedText,
                RequirementStatus.submitted => AppColors.amberShadow,
                RequirementStatus.approved => AppColors.primary,
              };

              return Expanded(
                child: Padding(
                  padding: EdgeInsets.only(
                    right: status == RequirementStatus.approved ? 0 : 6,
                  ),
                  child: GestureDetector(
                    onTap: () => onStatusChanged(status),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 160),
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      decoration: BoxDecoration(
                        color: selected
                            ? chipColor.withValues(alpha: 0.16)
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: selected ? chipColor : context.cardBorder,
                          width: 2,
                        ),
                      ),
                      child: Text(
                        status.label,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: selected ? chipColor : context.mutedText,
                          fontWeight: FontWeight.w800,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}

class _FilterPill extends StatelessWidget {
  const _FilterPill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        HapticFeedback.selectionClick();
        onTap();
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : context.cardSurface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected ? AppColors.primaryShadow : context.cardBorder,
            width: 2,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected ? Colors.white : context.mutedText,
            fontWeight: FontWeight.w800,
            fontSize: 13,
          ),
        ),
      ),
    );
  }
}
