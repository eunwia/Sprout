import 'package:material_ui/material_ui.dart';
import 'package:sprout/core/app_assets.dart';
import 'package:sprout/core/theme.dart';
import 'package:sprout/shared/chunky_button.dart';

/// Shows a playful "Are you sure?" confirmation dialog featuring Inty thinking.
Future<bool> showSproutConfirmDialog({
  required BuildContext context,
  required String title,
  required String message,
  String confirmLabel = 'YES, DO IT',
  String cancelLabel = 'CANCEL',
  ChunkyButtonVariant confirmVariant = ChunkyButtonVariant.primary,
}) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (ctx) => Dialog(
      backgroundColor: ctx.cardSurface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: BorderSide(color: ctx.cardBorder, width: 2),
      ),
      child: Padding(
        padding: const EdgeInsets.all(22),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset(
              AppAssets.intyThinking,
              width: 112,
              height: 112,
              fit: BoxFit.contain,
            ),
            const SizedBox(height: 12),
            Text(
              title,
              textAlign: TextAlign.center,
              style: Theme.of(ctx).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: Theme.of(ctx).textTheme.bodyMedium?.copyWith(
                    color: ctx.mutedText,
                    height: 1.4,
                  ),
            ),
            const SizedBox(height: 22),
            ChunkyButton(
              label: confirmLabel,
              variant: confirmVariant,
              onPressed: () => Navigator.of(ctx).pop(true),
            ),
            const SizedBox(height: 10),
            ChunkyButton(
              label: cancelLabel,
              variant: ChunkyButtonVariant.outline,
              onPressed: () => Navigator.of(ctx).pop(false),
            ),
          ],
        ),
      ),
    ),
  );
  return result ?? false;
}
