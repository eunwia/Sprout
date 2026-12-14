import 'dart:math';

import 'package:confetti/confetti.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sprout/core/app_assets.dart';
import 'package:sprout/core/theme.dart';
import 'package:sprout/shared/chunky_button.dart';
import 'package:sprout/shared/xp_chip.dart';

/// Launches the full-screen Duolingo-style milestone celebration modal with
/// confetti, [AppAssets.intyMilestoneAchieved], XP gained, and a chunky
/// CONTINUE button.
Future<void> showMilestoneModal(
  BuildContext context, {
  required String title,
  required String subtitle,
  required int xpGained,
  String? badgeLabel,
}) async {
  HapticFeedback.heavyImpact();
  await showGeneralDialog<void>(
    context: context,
    barrierDismissible: false,
    barrierColor: Colors.black.withValues(alpha: 0.55),
    transitionDuration: const Duration(milliseconds: 280),
    pageBuilder: (ctx, animation, secondaryAnimation) {
      return _MilestoneModalScreen(
        title: title,
        subtitle: subtitle,
        xpGained: xpGained,
        badgeLabel: badgeLabel,
      );
    },
    transitionBuilder: (ctx, animation, secondaryAnimation, child) {
      return FadeTransition(
        opacity: animation,
        child: ScaleTransition(
          scale: Tween<double>(begin: 0.92, end: 1.0).animate(
            CurvedAnimation(parent: animation, curve: Curves.easeOutBack),
          ),
          child: child,
        ),
      );
    },
  );
}

class _MilestoneModalScreen extends StatefulWidget {
  const _MilestoneModalScreen({
    required this.title,
    required this.subtitle,
    required this.xpGained,
    this.badgeLabel,
  });

  final String title;
  final String subtitle;
  final int xpGained;
  final String? badgeLabel;

  @override
  State<_MilestoneModalScreen> createState() => _MilestoneModalScreenState();
}

class _MilestoneModalScreenState extends State<_MilestoneModalScreen> {
  late final ConfettiController _confettiController;

  @override
  void initState() {
    super.initState();
    _confettiController =
        ConfettiController(duration: const Duration(seconds: 3));
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _confettiController.play();
    });
  }

  @override
  void dispose() {
    _confettiController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Stack(
        alignment: Alignment.topCenter,
        children: [
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
              child: Column(
                children: [
                  const Spacer(),
                  if (widget.badgeLabel != null)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.primarySoft,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: AppColors.primary,
                          width: 2,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.emoji_events_rounded,
                            color: AppColors.primaryShadow,
                            size: 20,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            widget.badgeLabel!.toUpperCase(),
                            style: const TextStyle(
                              color: AppColors.primaryShadow,
                              fontWeight: FontWeight.w900,
                              fontSize: 13,
                              letterSpacing: 0.8,
                            ),
                          ),
                        ],
                      ),
                    )
                        .animate()
                        .scale(duration: 400.ms, curve: Curves.elasticOut),
                  const SizedBox(height: 18),
                  Image.asset(
                    AppAssets.intyMilestoneAchieved,
                    width: 210,
                    height: 210,
                    fit: BoxFit.contain,
                  )
                      .animate()
                      .scale(
                        begin: const Offset(0.7, 0.7),
                        end: const Offset(1.0, 1.0),
                        duration: 550.ms,
                        curve: Curves.elasticOut,
                      )
                      .shake(hz: 2, offset: const Offset(0, 4), duration: 600.ms),
                  const SizedBox(height: 20),
                  Text(
                    widget.title,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.displaySmall?.copyWith(
                          fontSize: 30,
                          color: AppColors.primary,
                        ),
                  ).animate().fadeIn(delay: 120.ms).slideY(begin: 0.2, end: 0),
                  const SizedBox(height: 10),
                  Text(
                    widget.subtitle,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          color: context.mutedText,
                          height: 1.45,
                        ),
                  ).animate().fadeIn(delay: 200.ms),
                  const SizedBox(height: 24),
                  if (widget.xpGained > 0)
                    XpChip(xp: widget.xpGained, prefix: '+')
                        .animate()
                        .scale(
                          delay: 260.ms,
                          duration: 450.ms,
                          curve: Curves.elasticOut,
                        ),
                  const Spacer(),
                  ChunkyButton(
                    label: 'CONTINUE',
                    icon: Icons.arrow_forward_rounded,
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
            ),
          ),
          ConfettiWidget(
            confettiController: _confettiController,
            blastDirection: pi / 2,
            blastDirectionality: BlastDirectionality.explosive,
            emissionFrequency: 0.06,
            numberOfParticles: 24,
            maxBlastForce: 22,
            minBlastForce: 8,
            gravity: 0.25,
            colors: const [
              AppColors.primary,
              AppColors.leafAccent,
              AppColors.amber,
              AppColors.sky,
              AppColors.purple,
              AppColors.error,
            ],
          ),
        ],
      ),
    );
  }
}
