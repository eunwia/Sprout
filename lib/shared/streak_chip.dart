import 'package:material_ui/material_ui.dart';
import 'package:sprout/core/theme.dart';

/// Amber/orange streak counter with a flame icon.
class StreakChip extends StatelessWidget {
  const StreakChip({
    super.key,
    required this.days,
    this.compact = false,
  });

  final int days;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final active = days > 0;
    final accentColor = active ? AppColors.orange : context.mutedText;

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 10 : 12,
        vertical: compact ? 5 : 6,
      ),
      decoration: BoxDecoration(
        color: active
            ? (context.isDark
                ? AppColors.orange.withValues(alpha: 0.18)
                : const Color(0xFFFFF0D9))
            : context.cardSurface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: active ? AppColors.orange : context.cardBorder,
          width: 2,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.local_fire_department_rounded,
            color: accentColor,
            size: compact ? 18 : 20,
          ),
          const SizedBox(width: 4),
          Text(
            '$days',
            style: TextStyle(
              color: active
                  ? (context.isDark
                      ? AppColors.amber
                      : AppColors.orangeShadow)
                  : context.mutedText,
              fontWeight: FontWeight.w900,
              fontSize: compact ? 13 : 14,
            ),
          ),
        ],
      ),
    );
  }
}
