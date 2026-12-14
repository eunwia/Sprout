import 'package:material_ui/material_ui.dart';
import 'package:sprout/core/theme.dart';

/// Amber XP pill showing the student's earned experience points.
class XpChip extends StatelessWidget {
  const XpChip({
    super.key,
    required this.xp,
    this.prefix = '',
    this.compact = false,
  });

  final int xp;
  final String prefix;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 10 : 12,
        vertical: compact ? 5 : 6,
      ),
      decoration: BoxDecoration(
        color: context.isDark
            ? AppColors.amber.withValues(alpha: 0.18)
            : AppColors.amberSoft,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.amber, width: 2),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.bolt_rounded,
            color: AppColors.amberShadow,
            size: compact ? 18 : 20,
          ),
          const SizedBox(width: 4),
          Text(
            '$prefix$xp XP',
            style: TextStyle(
              color: context.isDark ? AppColors.amber : AppColors.textPrimary,
              fontWeight: FontWeight.w900,
              fontSize: compact ? 13 : 14,
            ),
          ),
        ],
      ),
    );
  }
}
