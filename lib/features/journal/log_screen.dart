import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sprout/core/theme.dart';
import 'package:sprout/features/clock/clock_section.dart';
import 'package:sprout/features/journal/journal_section.dart';

/// Combined Log tab hosting Clock In/Out and Daily Journal behind a chunky
/// Duolingo-style toggle switch.
class LogScreen extends StatefulWidget {
  const LogScreen({super.key});

  @override
  State<LogScreen> createState() => _LogScreenState();
}

class _LogScreenState extends State<LogScreen> {
  int _modeIndex = 0; // 0 = Clock In/Out, 1 = Daily Journal

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Log Activity'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: context.cardSurface,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: context.cardBorder, width: 2),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: _ModeTab(
                      label: 'Clock In / Out',
                      icon: Icons.timer_rounded,
                      selected: _modeIndex == 0,
                      onTap: () {
                        HapticFeedback.selectionClick();
                        setState(() => _modeIndex = 0);
                      },
                    ),
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: _ModeTab(
                      label: 'Daily Journal',
                      icon: Icons.edit_note_rounded,
                      selected: _modeIndex == 1,
                      onTap: () {
                        HapticFeedback.selectionClick();
                        setState(() => _modeIndex = 1);
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            child: IndexedStack(
              index: _modeIndex,
              children: const [
                ClockSection(),
                JournalSection(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ModeTab extends StatelessWidget {
  const _ModeTab({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : Colors.transparent,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 20,
              color: selected ? Colors.white : context.mutedText,
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                color: selected ? Colors.white : context.mutedText,
                fontWeight: FontWeight.w800,
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
