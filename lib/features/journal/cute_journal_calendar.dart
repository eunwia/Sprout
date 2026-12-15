import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sprout/core/theme.dart';
import 'package:sprout/core/utils.dart';

/// Cute Duolingo/Sprout-styled calendar switcher for the Daily Journal.
///
/// Defaults to the compact horizontal 14-day strip and expands smoothly into a
/// full-month chunky calendar card when the user taps the calendar icon.
class CuteJournalCalendar extends StatefulWidget {
  const CuteJournalCalendar({
    super.key,
    required this.selectedDate,
    required this.loggedDays,
    required this.onDateSelected,
    this.onAddEntry,
  });

  final DateTime selectedDate;
  final Set<DateTime> loggedDays;
  final ValueChanged<DateTime> onDateSelected;
  final VoidCallback? onAddEntry;

  @override
  State<CuteJournalCalendar> createState() => _CuteJournalCalendarState();
}

class _CuteJournalCalendarState extends State<CuteJournalCalendar> {
  bool _isExpanded = false;
  late DateTime _focusedMonth;

  @override
  void initState() {
    super.initState();
    _focusedMonth = DateTime(widget.selectedDate.year, widget.selectedDate.month);
  }

  @override
  void didUpdateWidget(covariant CuteJournalCalendar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!AppUtils.isSameDay(oldWidget.selectedDate, widget.selectedDate)) {
      _focusedMonth =
          DateTime(widget.selectedDate.year, widget.selectedDate.month);
    }
  }

  void _toggleExpanded() {
    HapticFeedback.selectionClick();
    setState(() {
      _isExpanded = !_isExpanded;
      if (_isExpanded) {
        _focusedMonth =
            DateTime(widget.selectedDate.year, widget.selectedDate.month);
      }
    });
  }

  void _changeMonth(int delta) {
    HapticFeedback.selectionClick();
    setState(() {
      _focusedMonth = DateTime(_focusedMonth.year, _focusedMonth.month + delta);
    });
  }

  void _jumpToToday() {
    HapticFeedback.selectionClick();
    final today = AppUtils.dateOnly(DateTime.now());
    setState(() {
      _focusedMonth = DateTime(today.year, today.month);
    });
    widget.onDateSelected(today);
  }

  @override
  Widget build(BuildContext context) {
    final today = AppUtils.dateOnly(DateTime.now());
    final isTodaySelected = AppUtils.isSameDay(widget.selectedDate, today);
    final isCurrentMonth = _focusedMonth.year == today.year &&
        _focusedMonth.month == today.month;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Header row: Month label + Today jump pill + cute calendar toggle icon
        Row(
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: context.isDark
                    ? AppColors.primary.withValues(alpha: 0.18)
                    : AppColors.primarySoft,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(
                Icons.eco_rounded,
                size: 16,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                DateFormat('MMMM yyyy')
                    .format(_isExpanded ? _focusedMonth : widget.selectedDate),
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w900,
                    ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            if (!isTodaySelected || (_isExpanded && !isCurrentMonth)) ...[
              GestureDetector(
                onTap: _jumpToToday,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: context.isDark
                        ? AppColors.amber.withValues(alpha: 0.18)
                        : AppColors.amberSoft,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: AppColors.amber,
                      width: 2,
                    ),
                  ),
                  child: const Text(
                    'Today',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w900,
                      color: AppColors.orangeShadow,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
            ],
            // Cute chunky calendar icon button (expand / minimize)
            Tooltip(
              message: _isExpanded ? 'Minimize calendar' : 'Expand calendar',
              child: GestureDetector(
                onTap: _toggleExpanded,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                  decoration: BoxDecoration(
                    color: _isExpanded ? AppColors.primary : context.cardSurface,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: _isExpanded
                          ? AppColors.primaryShadow
                          : context.cardBorder,
                      width: 2,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: _isExpanded
                            ? AppColors.primaryShadow
                            : (context.isDark
                                ? Colors.black.withValues(alpha: 0.25)
                                : AppColors.borderDark),
                        offset: const Offset(0, 2.5),
                        blurRadius: 0,
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.calendar_month_rounded,
                        size: 18,
                        color: _isExpanded ? Colors.white : AppColors.primary,
                      ),
                      const SizedBox(width: 4),
                      AnimatedRotation(
                        turns: _isExpanded ? 0.5 : 0.0,
                        duration: const Duration(milliseconds: 200),
                        child: Icon(
                          Icons.keyboard_arrow_down_rounded,
                          size: 18,
                          color:
                              _isExpanded ? Colors.white : context.mutedText,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            if (widget.onAddEntry != null) ...[
              const SizedBox(width: 8),
              // Chunky Add Entry button right next to the calendar icon
              Tooltip(
                message: 'Add Entry',
                child: GestureDetector(
                  onTap: widget.onAddEntry,
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: AppColors.primaryShadow,
                        width: 2,
                      ),
                      boxShadow: const [
                        BoxShadow(
                          color: AppColors.primaryShadow,
                          offset: Offset(0, 2.5),
                          blurRadius: 0,
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.add_rounded,
                      size: 18,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: 12),

        // Smooth transition between compact 14-day strip and full cute month view
        AnimatedCrossFade(
          duration: const Duration(milliseconds: 240),
          sizeCurve: Curves.easeOutCubic,
          firstCurve: Curves.easeOut,
          secondCurve: Curves.easeOut,
          crossFadeState: _isExpanded
              ? CrossFadeState.showSecond
              : CrossFadeState.showFirst,
          firstChild: _HorizontalDayStrip(
            today: today,
            selectedDate: widget.selectedDate,
            loggedDays: widget.loggedDays,
            onDateSelected: widget.onDateSelected,
          ),
          secondChild: _CuteMonthCalendarCard(
            today: today,
            focusedMonth: _focusedMonth,
            selectedDate: widget.selectedDate,
            loggedDays: widget.loggedDays,
            canGoNextMonth: !isCurrentMonth,
            onPreviousMonth: () => _changeMonth(-1),
            onNextMonth: () => _changeMonth(1),
            onDateSelected: (day) {
              HapticFeedback.selectionClick();
              widget.onDateSelected(day);
            },
            onMinimize: _toggleExpanded,
          ),
        ),
      ],
    );
  }
}

class _HorizontalDayStrip extends StatelessWidget {
  const _HorizontalDayStrip({
    required this.today,
    required this.selectedDate,
    required this.loggedDays,
    required this.onDateSelected,
  });

  final DateTime today;
  final DateTime selectedDate;
  final Set<DateTime> loggedDays;
  final ValueChanged<DateTime> onDateSelected;

  @override
  Widget build(BuildContext context) {
    final recentDays = List.generate(
      14,
      (i) => today.subtract(Duration(days: 13 - i)),
    );

    return SizedBox(
      height: 78,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        reverse: true,
        itemCount: recentDays.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          // reverse: true means index 0 is today (rightmost visually)
          final day = recentDays[recentDays.length - 1 - index];
          final isSelected = AppUtils.isSameDay(day, selectedDate);
          final hasLog = loggedDays.contains(day);
          final isToday = AppUtils.isSameDay(day, today);

          return GestureDetector(
            onTap: () {
              HapticFeedback.selectionClick();
              onDateSelected(day);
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
                    isToday
                        ? 'TODAY'
                        : DateFormat('EEE').format(day).toUpperCase(),
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w900,
                      color: isSelected ? Colors.white : context.mutedText,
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
                          ? (isSelected ? AppColors.amber : AppColors.primary)
                          : Colors.transparent,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _CuteMonthCalendarCard extends StatelessWidget {
  const _CuteMonthCalendarCard({
    required this.today,
    required this.focusedMonth,
    required this.selectedDate,
    required this.loggedDays,
    required this.canGoNextMonth,
    required this.onPreviousMonth,
    required this.onNextMonth,
    required this.onDateSelected,
    required this.onMinimize,
  });

  final DateTime today;
  final DateTime focusedMonth;
  final DateTime selectedDate;
  final Set<DateTime> loggedDays;
  final bool canGoNextMonth;
  final VoidCallback onPreviousMonth;
  final VoidCallback onNextMonth;
  final ValueChanged<DateTime> onDateSelected;
  final VoidCallback onMinimize;

  static const _weekdays = ['SUN', 'MON', 'TUE', 'WED', 'THU', 'FRI', 'SAT'];

  @override
  Widget build(BuildContext context) {
    final firstOfMonth = DateTime(focusedMonth.year, focusedMonth.month, 1);
    final daysInMonth =
        DateTime(focusedMonth.year, focusedMonth.month + 1, 0).day;
    // Sunday = 0, Monday = 1, ..., Saturday = 6
    final leadingEmpty = firstOfMonth.weekday % 7;
    final totalCells = ((leadingEmpty + daysInMonth + 6) ~/ 7) * 7;

    final loggedCountThisMonth = loggedDays
        .where((d) =>
            d.year == focusedMonth.year && d.month == focusedMonth.month)
        .length;

    return Container(
      decoration: BoxDecoration(
        color: context.cardSurface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: context.cardBorder, width: 2),
        boxShadow: [
          BoxShadow(
            color: context.isDark
                ? Colors.black.withValues(alpha: 0.25)
                : AppColors.borderDark,
            offset: const Offset(0, 3),
            blurRadius: 0,
          ),
        ],
      ),
      child: Column(
        children: [
          // Cute pastel calendar header bar with month navigation
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: context.isDark
                  ? AppColors.primary.withValues(alpha: 0.14)
                  : AppColors.primarySoft,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(20),
              ),
              border: Border(
                bottom: BorderSide(color: context.cardBorder, width: 2),
              ),
            ),
            child: Row(
              children: [
                _NavIconButton(
                  icon: Icons.chevron_left_rounded,
                  enabled: true,
                  onTap: onPreviousMonth,
                ),
                Expanded(
                  child: Column(
                    children: [
                      Text(
                        DateFormat('MMMM yyyy').format(focusedMonth),
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w900,
                          color: Theme.of(context).colorScheme.onSurface,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        loggedCountThisMonth == 1
                            ? '1 day logged this month'
                            : '$loggedCountThisMonth days logged this month',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          color: AppColors.primaryShadow,
                        ),
                      ),
                    ],
                  ),
                ),
                _NavIconButton(
                  icon: Icons.chevron_right_rounded,
                  enabled: canGoNextMonth,
                  onTap: canGoNextMonth ? onNextMonth : null,
                ),
              ],
            ),
          ),

          Padding(
            padding: const EdgeInsets.fromLTRB(10, 12, 10, 10),
            child: Column(
              children: [
                // Weekday labels
                Row(
                  children: List.generate(7, (i) {
                    final isWeekend = i == 0 || i == 6;
                    return Expanded(
                      child: Center(
                        child: Text(
                          _weekdays[i],
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w900,
                            color: isWeekend
                                ? AppColors.orange.withValues(alpha: 0.85)
                                : context.mutedText,
                          ),
                        ),
                      ),
                    );
                  }),
                ),
                const SizedBox(height: 8),

                // Day grid
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: totalCells,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 7,
                    mainAxisSpacing: 6,
                    crossAxisSpacing: 6,
                    childAspectRatio: 0.92,
                  ),
                  itemBuilder: (context, index) {
                    final dayNumber = index - leadingEmpty + 1;
                    if (dayNumber < 1 || dayNumber > daysInMonth) {
                      return const SizedBox.shrink();
                    }

                    final day = DateTime(
                      focusedMonth.year,
                      focusedMonth.month,
                      dayNumber,
                    );
                    final isFuture = day.isAfter(today);
                    final isSelected = AppUtils.isSameDay(day, selectedDate);
                    final isToday = AppUtils.isSameDay(day, today);
                    final hasLog = loggedDays.contains(day);

                    Color bgColor;
                    Color borderColor;
                    Color textColor;

                    if (isSelected) {
                      bgColor = AppColors.primary;
                      borderColor = AppColors.primaryShadow;
                      textColor = Colors.white;
                    } else if (hasLog) {
                      bgColor = context.isDark
                          ? AppColors.primary.withValues(alpha: 0.18)
                          : AppColors.primarySoft;
                      borderColor =
                          isToday ? AppColors.amber : AppColors.primary;
                      textColor = Theme.of(context).colorScheme.onSurface;
                    } else if (isToday) {
                      bgColor = context.isDark
                          ? AppColors.amber.withValues(alpha: 0.14)
                          : AppColors.amberSoft;
                      borderColor = AppColors.amber;
                      textColor = Theme.of(context).colorScheme.onSurface;
                    } else {
                      bgColor = Colors.transparent;
                      borderColor = Colors.transparent;
                      textColor = isFuture
                          ? context.mutedText.withValues(alpha: 0.4)
                          : Theme.of(context).colorScheme.onSurface;
                    }

                    return GestureDetector(
                      onTap: isFuture ? null : () => onDateSelected(day),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 140),
                        decoration: BoxDecoration(
                          color: bgColor,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: borderColor, width: 2),
                          boxShadow: isSelected
                              ? const [
                                  BoxShadow(
                                    color: AppColors.primaryShadow,
                                    offset: Offset(0, 2),
                                    blurRadius: 0,
                                  ),
                                ]
                              : null,
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              '$dayNumber',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: isSelected || isToday || hasLog
                                    ? FontWeight.w900
                                    : FontWeight.w700,
                                color: textColor,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Container(
                              width: 6,
                              height: 6,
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

                const SizedBox(height: 10),
                Divider(height: 1, color: context.cardBorder),
                const SizedBox(height: 8),

                // Legend + cute Minimize button
                Row(
                  children: [
                    const _LegendDot(
                      color: AppColors.primary,
                      label: 'Logged',
                    ),
                    const SizedBox(width: 12),
                    const _LegendDot(
                      color: AppColors.amber,
                      label: 'Today',
                    ),
                    const Spacer(),
                    GestureDetector(
                      onTap: onMinimize,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: context.isDark
                              ? Colors.white.withValues(alpha: 0.06)
                              : AppColors.cream,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: context.cardBorder,
                            width: 1.5,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.unfold_less_rounded,
                              size: 15,
                              color: context.mutedText,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              'Minimize',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                                color: context.mutedText,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _NavIconButton extends StatelessWidget {
  const _NavIconButton({
    required this.icon,
    required this.enabled,
    required this.onTap,
  });

  final IconData icon;
  final bool enabled;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: enabled ? onTap : null,
      child: Opacity(
        opacity: enabled ? 1.0 : 0.35,
        child: Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            color: context.cardSurface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: context.cardBorder, width: 2),
          ),
          child: Icon(
            icon,
            size: 20,
            color: Theme.of(context).colorScheme.onSurface,
          ),
        ),
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  const _LegendDot({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 5),
        Text(
          label,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w800,
            color: context.mutedText,
          ),
        ),
      ],
    );
  }
}
