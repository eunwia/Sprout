import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sprout/core/app_assets.dart';
import 'package:sprout/core/theme.dart';
import 'package:sprout/data/providers/sprout_providers.dart';

enum _BubbleAnchor {
  /// Bubble sits near the bottom with a tail pointing down at a nav tab.
  bottomNav,

  /// Bubble sits near the top below the Log mode toggle with a tail pointing up.
  topToggle,
}

class _TourStep {
  const _TourStep({
    required this.tabIndex,
    this.logModeIndex,
    required this.anchor,
    required this.tailFraction,
    required this.badgeLabel,
    required this.title,
    required this.description,
    required this.mascotAsset,
    required this.icon,
  });

  final int tabIndex;
  final int? logModeIndex;
  final _BubbleAnchor anchor;

  /// Horizontal position (0.0 = left, 1.0 = right) where the speech tail points.
  final double tailFraction;
  final String badgeLabel;
  final String title;
  final String description;
  final String mascotAsset;
  final IconData icon;
}

/// Interactive post-onboarding Inty speech-bubble wizard that switches tabs
/// live and points directly at each core feature of Sprout.
class IntyTourOverlay extends ConsumerStatefulWidget {
  const IntyTourOverlay({super.key});

  @override
  ConsumerState<IntyTourOverlay> createState() => _IntyTourOverlayState();
}

class _IntyTourOverlayState extends ConsumerState<IntyTourOverlay> {
  static const List<_TourStep> _steps = [
    _TourStep(
      tabIndex: 0,
      anchor: _BubbleAnchor.bottomNav,
      tailFraction: 0.14,
      badgeLabel: 'PATH',
      title: 'Your OJT Journey Path',
      description:
          'Every 40h logged completes a week node! Tap any unlocked node to view your logs for that week.',
      mascotAsset: AppAssets.intyWorkstation,
      icon: Icons.route_rounded,
    ),
    _TourStep(
      tabIndex: 1,
      logModeIndex: 0,
      anchor: _BubbleAnchor.topToggle,
      tailFraction: 0.26,
      badgeLabel: 'CLOCK IN / OUT',
      title: 'Live Shift Timer',
      description:
          'Tap Clock In when your shift starts. Clock Out saves your hours and earns +25 XP per hour!',
      mascotAsset: AppAssets.intyClockIn,
      icon: Icons.timer_rounded,
    ),
    _TourStep(
      tabIndex: 1,
      logModeIndex: 1,
      anchor: _BubbleAnchor.topToggle,
      tailFraction: 0.74,
      badgeLabel: 'DAILY JOURNAL',
      title: 'Daily OJT Journal',
      description:
          'Log hours manually and jot down tasks done, learnings, and challenges for +30 bonus XP!',
      mascotAsset: AppAssets.intyTakingNotes,
      icon: Icons.edit_note_rounded,
    ),
    _TourStep(
      tabIndex: 2,
      anchor: _BubbleAnchor.bottomNav,
      tailFraction: 0.62,
      badgeLabel: 'REQUIREMENTS',
      title: 'Paperwork Checklist',
      description:
          'Track MOA, DTR, and evaluations! Tap any item to move Todo → Submitted → Approved for XP.',
      mascotAsset: AppAssets.intyPaperworks,
      icon: Icons.assignment_turned_in_rounded,
    ),
    _TourStep(
      tabIndex: 3,
      anchor: _BubbleAnchor.bottomNav,
      tailFraction: 0.86,
      badgeLabel: 'PROFILE',
      title: 'Student ID & Badges',
      description:
          'View your Sprout Student ID, badges, saved companies, Dark Theme, and profile settings here.',
      mascotAsset: AppAssets.intyId,
      icon: Icons.badge_rounded,
    ),
    _TourStep(
      tabIndex: 3,
      anchor: _BubbleAnchor.bottomNav,
      tailFraction: 0.86,
      badgeLabel: 'SPROUT SHOP',
      title: 'Spend Leaf Coins!',
      description:
          '5 XP = 1 Leaf Coin (without lowering your Level/Rank!). Open Sprout Shop for Streak Freezes, Themes, ID Lanyards & Mascots.',
      mascotAsset: AppAssets.intyMilestoneAchieved,
      icon: Icons.storefront_rounded,
    ),
  ];

  int _stepIndex = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _syncTabForStep(0);
    });
  }

  void _syncTabForStep(int index) {
    final step = _steps[index];
    ref.read(navIndexProvider.notifier).setIndex(step.tabIndex);
    if (step.logModeIndex != null) {
      ref.read(logModeIndexProvider.notifier).setIndex(step.logModeIndex!);
    }
  }

  void _goToStep(int index) {
    HapticFeedback.selectionClick();
    setState(() => _stepIndex = index);
    _syncTabForStep(index);
  }

  Future<void> _finishTour() async {
    HapticFeedback.mediumImpact();
    ref.read(navIndexProvider.notifier).setIndex(0);
    ref.read(logModeIndexProvider.notifier).setIndex(0);
    await ref.read(profileProvider.notifier).completeTour();
  }

  @override
  Widget build(BuildContext context) {
    final step = _steps[_stepIndex];
    final isFirst = _stepIndex == 0;
    final isLast = _stepIndex == _steps.length - 1;
    final pointUp = step.anchor == _BubbleAnchor.topToggle;
    final disableAnimations = MediaQuery.disableAnimationsOf(context);

    Widget mascotWidget = AnimatedSwitcher(
      duration: const Duration(milliseconds: 220),
      child: Image.asset(
        step.mascotAsset,
        key: ValueKey(step.mascotAsset),
        width: 72,
        height: 72,
        fit: BoxFit.contain,
      ),
    );

    if (!disableAnimations) {
      mascotWidget = mascotWidget
          .animate(onPlay: (c) => c.repeat(reverse: true))
          .moveY(begin: 0, end: -6, duration: 1200.ms, curve: Curves.easeInOut);
    }

    final bubbleContent = _SpeechBubbleContainer(
      fillColor: context.cardSurface,
      borderColor: context.accent,
      shadowColor: context.accentShadow,
      pointUp: pointUp,
      tailFraction: step.tailFraction,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header: feature pill + step count + skip
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: context.isDark
                      ? context.accent.withValues(alpha: 0.22)
                      : context.accentSoft,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(step.icon, size: 13, color: context.accent),
                    const SizedBox(width: 4),
                    Text(
                      step.badgeLabel,
                      style: TextStyle(
                        color: context.isDark
                            ? context.accentLight
                            : context.accentShadow,
                        fontWeight: FontWeight.w900,
                        fontSize: 10.5,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '${_stepIndex + 1}/${_steps.length}',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      fontWeight: FontWeight.w800,
                      fontSize: 11.5,
                    ),
              ),
              const Spacer(),
              GestureDetector(
                onTap: _finishTour,
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                  child: Text(
                    'Skip',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: context.mutedText,
                          fontWeight: FontWeight.w800,
                        ),
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 10),

          // Inty + speech text
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              mascotWidget,
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      step.title,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w900,
                            fontSize: 16,
                          ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      step.description,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: context.mutedText,
                            height: 1.35,
                            fontSize: 13,
                          ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          // Dots + compact Back / Next buttons
          Row(
            children: [
              Row(
                children: List.generate(_steps.length, (i) {
                  final active = i == _stepIndex;
                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    margin: const EdgeInsets.only(right: 4),
                    width: active ? 16 : 6,
                    height: 6,
                    decoration: BoxDecoration(
                      color: active ? context.accent : context.cardBorder,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  );
                }),
              ),
              const Spacer(),
              if (!isFirst) ...[
                _BubbleActionButton(
                  label: 'Back',
                  outlined: true,
                  onTap: () => _goToStep(_stepIndex - 1),
                ),
                const SizedBox(width: 8),
              ],
              _BubbleActionButton(
                label: isLast ? 'Let\'s Go!' : 'Next',
                outlined: false,
                onTap: isLast ? _finishTour : () => _goToStep(_stepIndex + 1),
              ),
            ],
          ),
        ],
      ),
    );

    return Positioned.fill(
      child: Material(
        // Subtle scrim keeps the live screen bright and readable behind the bubble
        color: Colors.black.withValues(alpha: 0.18),
        child: SafeArea(
          child: AnimatedAlign(
            duration: const Duration(milliseconds: 280),
            curve: Curves.easeOutCubic,
            alignment:
                pointUp ? Alignment.topCenter : Alignment.bottomCenter,
            child: Padding(
              padding: pointUp
                  ? const EdgeInsets.fromLTRB(14, 118, 14, 16)
                  : const EdgeInsets.fromLTRB(14, 16, 14, 76),
              child: bubbleContent,
            ),
          ),
        ),
      ),
    );
  }
}

class _BubbleActionButton extends StatelessWidget {
  const _BubbleActionButton({
    required this.label,
    required this.outlined,
    required this.onTap,
  });

  final String label;
  final bool outlined;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: outlined ? context.cardSurface : context.accent,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: outlined ? context.cardBorder : context.accentShadow,
            width: 2,
          ),
          boxShadow: [
            BoxShadow(
              color: outlined ? context.cardBorder : context.accentShadow,
              offset: const Offset(0, 2.5),
              blurRadius: 0,
            ),
          ],
        ),
        child: Text(
          label,
          style: TextStyle(
            color: outlined
                ? Theme.of(context).colorScheme.onSurface
                : Colors.white,
            fontWeight: FontWeight.w900,
            fontSize: 12.5,
          ),
        ),
      ),
    );
  }
}

/// Speech bubble container with a crisp triangular pointer tail pointing
/// either upward (toward the Log mode toggle) or downward (toward a nav tab).
class _SpeechBubbleContainer extends StatelessWidget {
  const _SpeechBubbleContainer({
    required this.fillColor,
    required this.borderColor,
    required this.shadowColor,
    required this.pointUp,
    required this.tailFraction,
    required this.child,
  });

  final Color fillColor;
  final Color borderColor;
  final Color shadowColor;
  final bool pointUp;
  final double tailFraction;
  final Widget child;

  static const double _tailHeight = 12;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _SpeechBubblePainter(
        fillColor: fillColor,
        borderColor: borderColor,
        shadowColor: shadowColor,
        pointUp: pointUp,
        tailFraction: tailFraction,
        tailHeight: _tailHeight,
      ),
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          14,
          pointUp ? 14 + _tailHeight : 14,
          14,
          pointUp ? 14 : 14 + _tailHeight,
        ),
        child: child,
      ),
    );
  }
}

class _SpeechBubblePainter extends CustomPainter {
  const _SpeechBubblePainter({
    required this.fillColor,
    required this.borderColor,
    required this.shadowColor,
    required this.pointUp,
    required this.tailFraction,
    required this.tailHeight,
  });

  final Color fillColor;
  final Color borderColor;
  final Color shadowColor;
  final bool pointUp;
  final double tailFraction;
  final double tailHeight;

  Path _buildBubblePath(Size size) {
    const radius = 22.0;
    const tailHalfWidth = 11.0;

    final top = pointUp ? tailHeight : 0.0;
    final bottom = pointUp ? size.height : size.height - tailHeight;
    final tailX = (size.width * tailFraction).clamp(
      radius + tailHalfWidth + 4,
      size.width - radius - tailHalfWidth - 4,
    );

    final path = Path();
    if (pointUp) {
      path.moveTo(radius, top);
      path.lineTo(tailX - tailHalfWidth, top);
      path.lineTo(tailX, 0);
      path.lineTo(tailX + tailHalfWidth, top);
      path.lineTo(size.width - radius, top);
      path.arcToPoint(
        Offset(size.width, top + radius),
        radius: const Radius.circular(radius),
      );
      path.lineTo(size.width, bottom - radius);
      path.arcToPoint(
        Offset(size.width - radius, bottom),
        radius: const Radius.circular(radius),
      );
      path.lineTo(radius, bottom);
      path.arcToPoint(
        Offset(0, bottom - radius),
        radius: const Radius.circular(radius),
      );
      path.lineTo(0, top + radius);
      path.arcToPoint(
        Offset(radius, top),
        radius: const Radius.circular(radius),
      );
    } else {
      path.moveTo(radius, top);
      path.lineTo(size.width - radius, top);
      path.arcToPoint(
        Offset(size.width, top + radius),
        radius: const Radius.circular(radius),
      );
      path.lineTo(size.width, bottom - radius);
      path.arcToPoint(
        Offset(size.width - radius, bottom),
        radius: const Radius.circular(radius),
      );
      path.lineTo(tailX + tailHalfWidth, bottom);
      path.lineTo(tailX, size.height);
      path.lineTo(tailX - tailHalfWidth, bottom);
      path.lineTo(radius, bottom);
      path.arcToPoint(
        Offset(0, bottom - radius),
        radius: const Radius.circular(radius),
      );
      path.lineTo(0, top + radius);
      path.arcToPoint(
        Offset(radius, top),
        radius: const Radius.circular(radius),
      );
    }
    path.close();
    return path;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final bubblePath = _buildBubblePath(size);

    // Subtle chunky 3D shadow offset
    canvas.save();
    canvas.translate(0, 4);
    canvas.drawPath(
      bubblePath,
      Paint()..color = shadowColor.withValues(alpha: 0.45),
    );
    canvas.restore();

    // Fill
    canvas.drawPath(bubblePath, Paint()..color = fillColor);

    // Crisp accent border
    canvas.drawPath(
      bubblePath,
      Paint()
        ..color = borderColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(covariant _SpeechBubblePainter oldDelegate) =>
      oldDelegate.fillColor != fillColor ||
      oldDelegate.borderColor != borderColor ||
      oldDelegate.shadowColor != shadowColor ||
      oldDelegate.pointUp != pointUp ||
      oldDelegate.tailFraction != tailFraction;
}
