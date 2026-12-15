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

/// User choice when attempting to exit while a Clock In/Out session is active.
enum ClockExitAction {
  saveAndExit,
  discardAndExit,
  cancel,
}

/// Shows a cute Inty dialog when the user tries to exit the app while a
/// Clock In / Out timer session is still running.
Future<ClockExitAction> showClockExitDialog({
  required BuildContext context,
  required String formattedElapsed,
  required String formattedHours,
  required int xpEarned,
  required bool isOnBreak,
}) async {
  final result = await showDialog<ClockExitAction>(
    context: context,
    barrierDismissible: true,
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
              'Are you sure you want to exit?',
              textAlign: TextAlign.center,
              style: Theme.of(ctx).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: isOnBreak
                    ? (ctx.isDark
                        ? AppColors.amber.withValues(alpha: 0.18)
                        : AppColors.amberSoft)
                    : (ctx.isDark
                        ? AppColors.primary.withValues(alpha: 0.18)
                        : AppColors.primarySoft),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: isOnBreak ? AppColors.amber : AppColors.primary,
                  width: 1.5,
                ),
              ),
              child: Text(
                isOnBreak
                    ? 'On Break • $formattedElapsed'
                    : 'Timer Running • $formattedElapsed',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w900,
                  color: isOnBreak
                      ? AppColors.orangeShadow
                      : AppColors.primaryShadow,
                ),
              ),
            ),
            const SizedBox(height: 10),
            Text(
              'Your Clock In / Out session is still active. Save it to log $formattedHours (+$xpEarned XP), or discard it before exiting.',
              textAlign: TextAlign.center,
              style: Theme.of(ctx).textTheme.bodyMedium?.copyWith(
                    color: ctx.mutedText,
                    height: 1.4,
                  ),
            ),
            const SizedBox(height: 20),
            ChunkyButton(
              label: 'SAVE SESSION & EXIT',
              icon: Icons.save_rounded,
              variant: ChunkyButtonVariant.primary,
              onPressed: () =>
                  Navigator.of(ctx).pop(ClockExitAction.saveAndExit),
            ),
            const SizedBox(height: 10),
            ChunkyButton(
              label: 'DISCARD & EXIT',
              icon: Icons.delete_outline_rounded,
              variant: ChunkyButtonVariant.danger,
              onPressed: () =>
                  Navigator.of(ctx).pop(ClockExitAction.discardAndExit),
            ),
            const SizedBox(height: 10),
            ChunkyButton(
              label: 'KEEP RUNNING',
              variant: ChunkyButtonVariant.outline,
              onPressed: () => Navigator.of(ctx).pop(ClockExitAction.cancel),
            ),
          ],
        ),
      ),
    ),
  );
  return result ?? ClockExitAction.cancel;
}

/// User choice when reopening the app with an active/unfinished clock session.
enum ClockRecoveryAction {
  resume,
  saveSession,
  discard,
}

/// Shows a cute "Welcome back!" Inty dialog when the user returns to Sprout
/// while a Clock In / Out session was still running in the background or
/// restored after closing the app.
Future<ClockRecoveryAction> showClockRecoveryDialog({
  required BuildContext context,
  required String formattedElapsed,
  required String formattedHours,
  required int xpEarned,
  required bool isOnBreak,
}) async {
  final result = await showDialog<ClockRecoveryAction>(
    context: context,
    barrierDismissible: true,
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
              'Welcome back!',
              textAlign: TextAlign.center,
              style: Theme.of(ctx).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: isOnBreak
                    ? (ctx.isDark
                        ? AppColors.amber.withValues(alpha: 0.18)
                        : AppColors.amberSoft)
                    : (ctx.isDark
                        ? AppColors.primary.withValues(alpha: 0.18)
                        : AppColors.primarySoft),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: isOnBreak ? AppColors.amber : AppColors.primary,
                  width: 1.5,
                ),
              ),
              child: Text(
                isOnBreak
                    ? 'On Break • $formattedElapsed'
                    : 'Still Running • $formattedElapsed',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w900,
                  color: isOnBreak
                      ? AppColors.orangeShadow
                      : AppColors.primaryShadow,
                ),
              ),
            ),
            const SizedBox(height: 10),
            Text(
              'Your OJT shift timer is still active! Would you like to keep going, save $formattedHours (+$xpEarned XP), or discard it?',
              textAlign: TextAlign.center,
              style: Theme.of(ctx).textTheme.bodyMedium?.copyWith(
                    color: ctx.mutedText,
                    height: 1.4,
                  ),
            ),
            const SizedBox(height: 20),
            ChunkyButton(
              label: isOnBreak ? 'KEEP ON BREAK' : 'RESUME TIMER',
              icon: Icons.play_arrow_rounded,
              variant: ChunkyButtonVariant.primary,
              onPressed: () =>
                  Navigator.of(ctx).pop(ClockRecoveryAction.resume),
            ),
            const SizedBox(height: 10),
            ChunkyButton(
              label: 'SAVE SESSION',
              icon: Icons.save_rounded,
              variant: ChunkyButtonVariant.amber,
              onPressed: () =>
                  Navigator.of(ctx).pop(ClockRecoveryAction.saveSession),
            ),
            const SizedBox(height: 10),
            ChunkyButton(
              label: 'DISCARD SESSION',
              icon: Icons.delete_outline_rounded,
              variant: ChunkyButtonVariant.danger,
              onPressed: () =>
                  Navigator.of(ctx).pop(ClockRecoveryAction.discard),
            ),
          ],
        ),
      ),
    ),
  );
  return result ?? ClockRecoveryAction.resume;
}
